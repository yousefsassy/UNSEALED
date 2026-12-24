--!strict
-- Pure return rules (no Instances, no clock): the shared reserve, the wait, who comes back and what it costs.
-- Spec: tests/Returns.spec.luau. Values: Config/Round. Design: docs/M8_DESIGN.md section 8.
--   One charge brings back everyone who is waiting. A wipe is the same rule with everyone in it, so it costs the same.
--   Take is the only place a charge is spent. A player it promised a body who got none is owed: their next one is free.
local Returns = {}

export type Config = {
	Reserve: number,
	ReturnDelay: { Solo: number, Group: number },
	TriggersPerPlayer: number,
}
export type State = {
	reserve: number,
	used: number,
	since: number?, -- when the running wait began
	triggered: { [number]: number }, -- returns each player's death has started (in a group)
	owed: { [number]: boolean },
}
-- waiting: dead and connected, first to die first. living: alive, or with a body on its way. team: connected
-- participants, dead or alive.
export type View = { waiting: { number }, living: number, team: number, now: number }

function Returns.New(config: Config): State
	return { reserve = config.Reserve, used = 0, since = nil, triggered = {}, owed = {} }
end

-- Whose death starts a paid return: the first to die who has not used up their share. Alone there is no share.
local function starter(state: State, view: View, config: Config): number?
	for _, userId in view.waiting do
		if not state.owed[userId] and (view.team <= 1 or (state.triggered[userId] or 0) < config.TriggersPerPlayer) then
			return userId
		end
	end
	return nil
end

local function anyOwed(state: State, waiting: { number }): boolean
	for _, userId in waiting do
		if state.owed[userId] then
			return true
		end
	end
	return false
end

-- Whether anybody who waits can still come back. False with nobody alive: the expedition has failed.
function Returns.Possible(state: State, waiting: { number }): boolean
	return #waiting > 0 and (state.reserve > 0 or anyOwed(state, waiting))
end

-- When the next return is due; nil: none is coming. Call every tick: it starts and stops the wait.
-- With nobody alive the wait always runs, so used-up shares can never strand a team that still has a charge.
function Returns.Due(state: State, view: View, config: Config): number?
	local coming = anyOwed(state, view.waiting)
		or (state.reserve > 0 and #view.waiting > 0 and (view.living == 0 or starter(state, view, config) ~= nil))
	if not coming then
		state.since = nil
		return nil
	end
	local since = state.since or view.now
	state.since = since
	return since + (if view.team <= 1 then config.ReturnDelay.Solo else config.ReturnDelay.Group)
end

-- Spends at most one charge and returns who comes back. The caller has checked Due.
function Returns.Take(state: State, view: View, config: Config): { number }
	local batch = {}
	local pay = false
	for _, userId in view.waiting do
		if state.owed[userId] then
			table.insert(batch, userId)
		elseif state.reserve > 0 then
			table.insert(batch, userId)
			pay = true
		end
	end
	if pay then
		local first = starter(state, view, config)
		if first and view.team > 1 then
			state.triggered[first] = (state.triggered[first] or 0) + 1
		end
		state.reserve -= 1
		state.used += 1
	end
	for _, userId in batch do
		state.owed[userId] = nil
	end
	state.since = nil
	return batch
end

return Returns
