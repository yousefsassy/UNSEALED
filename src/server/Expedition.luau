--!strict
-- Pure round rules for RoundService (no Instances, no clock). Spec: tests/Expedition.spec.luau.
--   Phases and the only allowed transitions; the roster of one expedition (who was admitted and what became of
--   them); the tick's decision; the admission window; extraction eligibility; the immutable results snapshot;
--   per-subsystem seeds.
-- Roster statuses: Pending (admitted, not spawned) -> Alive (spawned) | Failed (spawn failed) | Left;
-- Alive -> Dead | Left | Extracted. Dead, Failed, Left and Extracted are final: nothing revives an agent.
-- `connected` turns false when the player leaves, whatever the status. A user is admitted at most once per roster,
-- so a rejoin waits for the next expedition; only a departure while admission is still open (Withdraw) frees the slot.
local Expedition = {}

export type Phase = "Idle" | "Resetting" | "Preparing" | "Expedition" | "Results"
export type Step = "Admit" | "Spawn"
export type Status = "Pending" | "Alive" | "Dead" | "Failed" | "Left" | "Extracted"
export type Outcome = "Success" | "Failed" | "Abandoned"
export type Action = "Reset" | "Admit" | "Spawn" | "Timeout" | "Start" | "Results" | "Cancel" | "Extract"
-- player, character and attempted are RoundService bookkeeping; the rules here never read them.
export type Entry = {
	userId: number,
	name: string,
	status: Status,
	connected: boolean,
	player: any?,
	character: any?,
	attempted: boolean?,
}
export type Roster = { order: { number }, entries: { [number]: Entry } }
-- departure: when the lift leaves (0: no countdown); extractable: Eligibility holds now (read only while departing).
export type View = {
	phase: Phase,
	step: Step?,
	now: number,
	deadline: number,
	players: number,
	cap: number,
	departure: number?,
	extractable: boolean?,
}
-- What extraction needs to know about the world: the vault is Open, who carries the artifact, who is in the cage.
export type Lift = { vaultOpen: boolean, carrier: number?, aboard: { [number]: boolean } }
export type Refusal = "sealed" | "cargo" | "aboard"
export type Cargo = { id: string, name: string, rarity: string, carrier: number }
export type Snapshot = {
	epoch: number,
	outcome: Outcome,
	duration: number,
	cargo: Cargo?,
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
	Pending = { Alive = true, Failed = true, Left = true },
	Alive = { Dead = true, Left = true, Extracted = true },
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

-- The user disconnected: Pending and Alive become Left; Dead and Failed keep their status.
function Expedition.Leave(roster: Roster, userId: number)
	local entry = roster.entries[userId]
	if not entry then
		return
	end
	entry.connected = false
	if entry.status == "Pending" or entry.status == "Alive" then
		entry.status = "Left"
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

-- nil while any agent is alive. Otherwise Failed (a wipe) if a fallen agent is still connected to see the results,
-- else Abandoned (every deployed agent left): no results.
function Expedition.Outcome(roster: Roster): Outcome?
	local present = 0
	for _, entry in roster.entries do
		if entry.status == "Alive" then
			return nil
		elseif entry.status == "Dead" and entry.connected then
			present += 1
		end
	end
	return if present > 0 then "Failed" else "Abandoned"
end

-- Whether the lift may leave now: nil, or why not. Every agent still Alive must be aboard, and one of them carries
-- the artifact out of the Open vault. The dead, the failed and the departed never block it.
function Expedition.Eligibility(roster: Roster, lift: Lift): Refusal?
	if not lift.vaultOpen then
		return "sealed"
	end
	local carrier = lift.carrier and roster.entries[lift.carrier]
	if not carrier or carrier.status ~= "Alive" then
		return "cargo"
	end
	for _, entry in roster.entries do
		if entry.status == "Alive" and not lift.aboard[entry.userId] then
			return "aboard"
		end
	end
	return nil
end

-- The lifecycle tick's decision. `players` counts connected players that are not leaving.
--   Reset   go through Resetting (to Preparing, or Idle when nobody is connected)
--   Admit   leave Idle: open admission on the expedition Idle already prepared (no second reset)
--   Spawn   close admission, start spawning      Timeout  spawns past the deadline fail
--   Start   enter Expedition                     Results  enter Results (Failed)
--   Cancel  the departure countdown lost eligibility   Extract  the lift leaves: Results (Success)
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
		local outcome = Expedition.Outcome(roster)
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

-- The expedition's final record, frozen: later roster changes cannot alter it. cargo: the extracted artifact.
function Expedition.Snapshot(roster: Roster, outcome: Outcome, epoch: number, duration: number, cargo: Cargo?): Snapshot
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
