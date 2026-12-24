--!strict
-- Pure round rules for RoundService (no Instances, no clock). Spec: tests/Expedition.spec.luau.
--   Phases and the only allowed transitions; the roster of one expedition (who was admitted and what became of
--   them); the tick's decision; the admission window; who may leave (lift and gate); the immutable results snapshot;
--   per-subsystem seeds.
-- Roster statuses: Pending (admitted, not spawned) -> Alive (spawned) | Left | Returning (first body failed, one retry);
-- Alive -> Dead | Left | Extracted. Failed and Extracted are final. Mark never revives anyone: a way back starts only
-- with Return (Dead -> Returning; paid for by src/server/Returns) or Rejoin (Left -> Returning; Dead stays Dead), and a
-- Returning agent becomes Alive when the body is ready; when it is not, NoBody decides (Dead again, or Failed).
-- `connected` turns false when the player leaves, whatever the status. A user is admitted at most once per roster:
-- only a departure while admission is still open (Withdraw) frees the slot.
local Expedition = {}

export type Phase = "Idle" | "Resetting" | "Preparing" | "Expedition" | "Results"
export type Step = "Admit" | "Spawn"
export type Status = "Pending" | "Alive" | "Dead" | "Failed" | "Left" | "Extracted" | "Returning"
export type Outcome = "Success" | "Failed" | "Abandoned"
export type Action = "Reset" | "Admit" | "Spawn" | "Timeout" | "Start" | "Results" | "Cancel" | "Extract"
-- player and everything after it is RoundService bookkeeping; the rules here never read it.
export type Entry = {
	userId: number,
	name: string,
	status: Status,
	connected: boolean,
	retry: boolean?, -- no body yet in this expedition and the first load failed: the next failure is final
	player: any?,
	character: any?,
	load: any?, -- the token of the body being loaded; nil: none
	loadAt: number?, -- a Returning agent's body may be loaded from here on
	loadBy: number?, -- and is given up here
	diedAt: number?,
	hunted: boolean?, -- as of the last tick
}
export type Roster = { order: { number }, entries: { [number]: Entry } }
-- departure: when the team leaves through the gate (0: no countdown); extractable: Eligibility holds now (read only
-- while departing).
-- returnable: a dead, connected agent can still come back (Returns.Possible).
export type View = {
	phase: Phase,
	step: Step?,
	now: number,
	deadline: number,
	players: number,
	cap: number,
	departure: number?,
	extractable: boolean?,
	returnable: boolean?,
}
-- What leaving together needs to know about the world, for a lift ride and for the gate alike. locked: why this way out
-- is not usable at all. cargo: the evidence must come along. aboard: who stands in the car, or on the road.
export type Exit = { locked: string?, cargo: boolean, carrier: number?, aboard: { [number]: boolean } }
export type Cargo = { id: string, name: string, rarity: string, carrier: number }
-- What a run leaves behind: a unique id, the facts it set, its escape state, the returns it used and who carried the
-- evidence out (nil: nobody).
export type Run = { id: string, facts: { string }, escape: string?, returns: number, carrier: number? }
export type Snapshot = {
	epoch: number,
	outcome: Outcome,
	duration: number,
	cargo: Cargo?,
	run: Run?,
	agents: { { userId: number, name: string, status: Status, connected: boolean } },
}

local TRANSITIONS: { [Phase]: { [Phase]: boolean } } = {
	Idle = { Preparing = true, Resetting = true }, -- Idle already holds a freshly reset expedition
	Resetting = { Preparing = true, Idle = true, Resetting = true }, -- Resetting again: retry after a failed reset
	Preparing = { Expedition = true, Resetting = true },
	Expedition = { Results = true, Resetting = true },
	Results = { Resetting = true },
}

local NEXT: { [Status]: { [Status]: boolean } } = {
	Pending = { Alive = true, Left = true },
	Alive = { Dead = true, Left = true, Extracted = true },
	Returning = { Alive = true, Dead = true },
}

function Expedition.CanTransition(from: Phase, to: Phase): boolean
	local allowed = TRANSITIONS[from]
	return allowed ~= nil and allowed[to] == true
end

function Expedition.NewRoster(): Roster
	return { order = {}, entries = {} }
end

-- Admits a user as Pending. False when the user is already in this roster (any status) or the roster is full.
function Expedition.Admit(roster: Roster, userId: number, name: string, cap: number): boolean
	if roster.entries[userId] or #roster.order >= cap then
		return false
	end
	roster.entries[userId] = { userId = userId, name = name, status = "Pending", connected = true }
	table.insert(roster.order, userId)
	return true
end

-- The user left while admission was still open: the entry and its slot are freed, as if never admitted.
-- Only a Pending entry is withdrawn (nobody is Alive before spawning); false otherwise.
function Expedition.Withdraw(roster: Roster, userId: number): boolean
	local entry = roster.entries[userId]
	if not entry or entry.status ~= "Pending" then
		return false
	end
	roster.entries[userId] = nil
	table.remove(roster.order, table.find(roster.order, userId) :: number)
	return true
end

-- Moves an entry along the allowed status graph. False (no change) for unknown users and disallowed moves.
function Expedition.Mark(roster: Roster, userId: number, status: Status): boolean
	local entry = roster.entries[userId]
	local allowed = entry and NEXT[entry.status]
	if not entry or not allowed or not allowed[status] then
		return false
	end
	entry.status = status
	return true
end

-- A load gave no usable body. Returns the new status, or nil if none was expected. The first body of an expedition gets
-- exactly one more try; a body that comes back is Dead again.
function Expedition.NoBody(roster: Roster, userId: number): Status?
	local entry = roster.entries[userId]
	if not entry or (entry.status ~= "Pending" and entry.status ~= "Returning") then
		return nil
	end
	if entry.status == "Pending" then
		entry.status, entry.retry = "Returning", true
	else
		entry.status = if entry.retry then "Failed" else "Dead"
	end
	return entry.status
end

-- A dead, connected agent gets a new body.
function Expedition.Return(roster: Roster, userId: number): boolean
	local entry = roster.entries[userId]
	if not entry or entry.status ~= "Dead" or not entry.connected then
		return false
	end
	entry.status, entry.retry = "Returning", nil
	return true
end

-- The user came back. Whoever left alive is Returning; whoever was dead still is. False for anyone else.
function Expedition.Rejoin(roster: Roster, userId: number): boolean
	local entry = roster.entries[userId]
	if not entry or entry.connected or (entry.status ~= "Left" and entry.status ~= "Dead") then
		return false
	end
	entry.connected = true
	if entry.status == "Left" then
		entry.status = "Returning"
	end
	return true
end

-- The user disconnected: Pending and Alive become Left, Returning becomes Dead; the others keep their status.
function Expedition.Leave(roster: Roster, userId: number)
	local entry = roster.entries[userId]
	if not entry then
		return
	end
	entry.connected = false
	if entry.status == "Pending" or entry.status == "Alive" then
		entry.status = "Left"
	elseif entry.status == "Returning" then
		entry.status = "Dead"
	end
end

function Expedition.Count(roster: Roster, status: Status): number
	local n = 0
	for _, entry in roster.entries do
		if entry.status == status then
			n += 1
		end
	end
	return n
end

-- nil while any agent is alive or has a body on its way, and while somebody can still come back (returnable). Otherwise
-- Failed (a wipe) if a fallen agent is still connected to see the results, else Abandoned (everyone left): no results.
function Expedition.Outcome(roster: Roster, returnable: boolean?): Outcome?
	local present = 0
	for _, entry in roster.entries do
		if entry.status == "Alive" or entry.status == "Returning" then
			return nil
		elseif entry.status == "Dead" and entry.connected then
			present += 1
		end
	end
	if present > 0 and returnable then
		return nil
	end
	return if present > 0 then "Failed" else "Abandoned"
end

-- Whether the team may leave now: nil, or why not. Every agent still Alive must be aboard, and one of them carries the
-- evidence if it must come along. A body on its way counts as somebody not aboard. The dead, the failed and the departed never do.
function Expedition.Eligibility(roster: Roster, exit: Exit): string?
	if exit.locked then
		return exit.locked
	end
	local carrier = exit.carrier and roster.entries[exit.carrier]
	if exit.cargo and (not carrier or carrier.status ~= "Alive") then
		return "cargo"
	end
	return if Expedition.Count(roster, "Alive") == 0 or #Expedition.Missing(roster, exit.aboard) > 0
		then "aboard"
		else nil
end

-- The names of everyone the team has to wait for, in roster order: alive and not aboard, or on the way back.
function Expedition.Missing(roster: Roster, aboard: { [number]: boolean }): { string }
	local names = {}
	for _, userId in roster.order do
		local entry = roster.entries[userId]
		if entry.status == "Returning" or (entry.status == "Alive" and not aboard[userId]) then
			table.insert(names, entry.name)
		end
	end
	return names
end

-- The lifecycle tick's decision. `players` counts connected players that are not leaving.
--   Reset   go through Resetting (to Preparing, or Idle when nobody is connected)
--   Admit   leave Idle: open admission on the expedition Idle already prepared (no second reset)
--   Spawn   close admission, start spawning      Timeout  spawns past the deadline fail
--   Start   enter Expedition                     Results  enter Results (Failed)
--   Cancel  the departure countdown lost eligibility   Extract  the team leaves: Results (Success)
function Expedition.Decide(roster: Roster, v: View): Action?
	if v.phase == "Idle" then
		return if v.players > 0 then "Admit" else nil
	elseif v.phase == "Resetting" then
		return "Reset" -- only reachable when a reset failed part-way
	elseif v.phase == "Preparing" and v.step == "Admit" then
		if v.players == 0 then
			return "Reset"
		end
		return if #roster.order >= v.cap or v.now >= v.deadline then "Spawn" else nil
	elseif v.phase == "Preparing" then
		if Expedition.Count(roster, "Pending") > 0 then
			return if v.now >= v.deadline then "Timeout" else nil
		end
		return if Expedition.Count(roster, "Alive") > 0 then "Start" else "Reset"
	elseif v.phase == "Expedition" then
		local outcome = Expedition.Outcome(roster, v.returnable)
		if outcome == "Failed" then
			return "Results"
		elseif outcome == "Abandoned" then
			return "Reset"
		elseif v.departure and v.departure > 0 then
			if not v.extractable then
				return "Cancel"
			end
			return if v.now >= v.departure then "Extract" else nil
		end
		return nil
	elseif v.phase == "Results" then
		return if v.now >= v.deadline or v.players == 0 then "Reset" else nil
	end
	return nil
end

-- Seconds the admission window stays open.
function Expedition.AdmitTime(fromIdle: boolean, failedStarts: number, config: any): number
	if fromIdle then
		return config.AdmitFirst
	end
	return config.AdmitNext + math.min(failedStarts * config.FailedStartBackoff, config.FailedStartBackoffMax)
end

-- The expedition's final record, frozen: later roster changes cannot alter it. cargo: the artifact, if it came along.
function Expedition.Snapshot(
	roster: Roster,
	outcome: Outcome,
	epoch: number,
	duration: number,
	cargo: Cargo?,
	run: Run?
): Snapshot
	local agents = {}
	for _, userId in roster.order do
		local entry = roster.entries[userId]
		table.insert(
			agents,
			table.freeze({
				userId = entry.userId,
				name = entry.name,
				status = entry.status,
				connected = entry.connected,
			})
		)
	end
	return table.freeze({
		epoch = epoch,
		outcome = outcome,
		duration = duration,
		cargo = if cargo then table.freeze(table.clone(cargo)) else nil,
		run = if run
			then table.freeze({
				id = run.id,
				facts = table.freeze(table.clone(run.facts)),
				escape = run.escape,
				returns = run.returns,
				carrier = run.carrier,
			})
			else nil,
		agents = table.freeze(agents),
	})
end

-- A subsystem's seed from the expedition seed and a fixed name (FNV-1a, 32-bit). Deterministic; 1..2^31-1.
function Expedition.Derive(seed: number, name: string): number
	local h = 2166136261
	local function mix(byte: number)
		h = bit32.bxor(h, byte)
		-- h * 16777619 mod 2^32 without losing precision: 16777619 = 2^24 + 403.
		h = (bit32.lshift(h, 24) + h * 403) % 2 ^ 32
	end
	local s = seed % 2 ^ 32
	for shift = 0, 24, 8 do
		mix(bit32.band(bit32.rshift(s, shift), 0xFF))
	end
	for i = 1, #name do
		mix(string.byte(name, i))
	end
	return h % (2 ^ 31 - 1) + 1
end

return Expedition
