--!strict
-- Pure Chapter 1 rules (no Instances, no clock, no players). Data: Config/Chapter. Spec: tests/Chapter.spec.luau.
-- The state is the one truth of an expedition's progress: which facts are set, which circuits are on, the escape state
-- and the secured checkpoint. Doors are computed from it, never stored. Every change returns nil, or why it was refused.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config.Chapter)

local Chapter = {}

export type State = {
	facts: { [string]: boolean },
	circuits: { [string]: boolean },
	escape: string?, -- set together with the evidence, never changed
	checkpoint: string,
}
-- bolt and inside: shut, but it opens from one side. lift: depends on where the car is.
export type Door = "open" | "shut" | "inside" | "bolt" | "lift"

function Chapter.New(): State
	local circuits = {}
	for _, name in Config.Circuits.AtStart do
		circuits[name] = true
	end
	return { facts = {}, circuits = circuits, escape = nil, checkpoint = Config.Checkpoints[1].Id }
end

-- Why the fact may not be set now; nil: it may.
function Chapter.Refusal(state: State, fact: string): string?
	local rule = Config.Facts[fact]
	if not rule then
		return "unknown"
	elseif state.facts[fact] then
		return "done"
	end
	for _, need in rule.Needs do
		if not state.facts[need] then
			return `needs {need}`
		end
	end
	return nil
end

-- Sets a fact. The evidence also fixes the escape state, which it must be given; a level change also secures its checkpoint.
function Chapter.Complete(state: State, fact: string, escape: string?): string?
	local refusal = Chapter.Refusal(state, fact)
	if refusal then
		return refusal
	end
	if fact == "evidence" then
		if not escape or not table.find(Config.Escape.States, escape) then
			return "escape"
		end
		state.escape = escape
	end
	state.facts[fact] = true
	for _, checkpoint in Config.Checkpoints do
		if checkpoint.With == fact then
			state.checkpoint = checkpoint.Id
		end
	end
	return nil
end

-- "Set on" and "set off", never toggle: two players asking for the same thing get the same thing.
function Chapter.SetCircuit(state: State, name: string, on: boolean): string?
	if not table.find(Config.Circuits.Names, name) then
		return "unknown"
	elseif not state.facts.facilityPower then
		return "needs facilityPower"
	elseif state.escape then
		return "override" -- the final act: every powered door has failed open
	elseif (state.circuits[name] == true) == on then
		return "done"
	end
	if on then
		local count = 0
		for _ in state.circuits do
			count += 1
		end
		if count >= Config.Circuits.Max then
			return "overload"
		end
	end
	state.circuits[name] = if on then true else nil
	return nil
end

-- The column of the door table that applies now ("Broadcast" lies on top of the escape column).
function Chapter.Column(state: State): string
	if state.facts.broadcastDone then
		return "Broadcast"
	elseif state.escape then
		return state.escape
	elseif state.facts.descended then
		return "Underground"
	end
	return if state.facts.duet then "Recognition" else "Exploration"
end

function Chapter.Door(state: State, door: string): Door
	local row = Config.Doors[door]
	local rule = row[table.find(Config.DoorColumns, Chapter.Column(state)) :: number]
	if rule == "same" then
		rule = row[table.find(Config.DoorColumns, state.escape :: string) :: number]
	end
	if rule == "bolt" then
		return if state.facts[Config.Bolts[door]] then "open" else "bolt"
	elseif rule == "circuit" then
		return if state.circuits[Config.DoorCircuits[door]] then "open" else "inside"
	end
	return rule :: Door
end

-- The corridor lights: their circuit, until Blackout takes them.
function Chapter.Lit(state: State): boolean
	return state.circuits.lights == true and state.escape ~= "Blackout"
end

local function checkpointIndex(id: string): number?
	for i, checkpoint in Config.Checkpoints do
		if checkpoint.Id == id then
			return i
		end
	end
	return nil
end

-- Moves the secured checkpoint forward. Whether every living player is there is the caller's question.
function Chapter.Secure(state: State, id: string): string?
	local index = checkpointIndex(id)
	if not index then
		return "unknown"
	elseif index <= checkpointIndex(state.checkpoint) :: number then
		return "done"
	end
	local needs = Config.Checkpoints[index].With or Config.Checkpoints[index].Needs
	if needs and not state.facts[needs] then
		return `needs {needs}`
	end
	state.checkpoint = id
	return nil
end

-- Where a return appears: the pad of the secured checkpoint. blocked: pads with a monster close by. Those fall back to
-- an earlier checkpoint on the same level only, so a return can never land behind the seal; nil: wait.
function Chapter.ReturnPad(state: State, blocked: { [string]: boolean }?): string?
	local current = checkpointIndex(state.checkpoint) :: number
	local level = Config.Checkpoints[current].Level
	for i = current, 1, -1 do
		local checkpoint = Config.Checkpoints[i]
		if checkpoint.Level ~= level then
			break
		end
		local pad = if state.escape == "Venting" and checkpoint.VentingPad
			then checkpoint.VentingPad
			else checkpoint.Pad
		if not (blocked and blocked[pad]) then
			return pad
		end
	end
	return nil
end

return Chapter
