--!strict
-- "Another way out", the rules (pure). One way is good, two are blocked; one look at any of a way's places settles that
-- way. Horror test only, see Config/NightTest. Spec: tests/NightTest.spec.
local Config = require(game:GetService("ReplicatedStorage").Shared.Config.NightTest)

export type State = { good: number, seen: { [string]: boolean }, notes: { string } }

local NightTest = {}

function NightTest.New(seed: number): State
	return { good = Random.new(seed):NextInteger(1, #Config.Ways), seen = {}, notes = {} }
end

-- Writes down what is seen there. nil: the notes have it already.
function NightTest.Look(state: State, way: number, place: number): string?
	local key = `{way}.{place}`
	if state.seen[key] then
		return nil
	end
	state.seen[key] = true
	local thing = Config.Ways[way].Places[place]
	local line = `{thing.Name}: {if way == state.good then thing.Good else thing.Bad}`
	table.insert(state.notes, line)
	return line
end

-- How the choice came about. settled: ways with at least one look. known: the notes prove this answer, by a look at the
-- good way or at both blocked ones. Without any look it was a guess, whatever came of it.
function NightTest.Report(
	state: State,
	way: number
): { right: boolean, settled: number, known: boolean, guess: boolean }
	local looked, settled = {}, 0
	for i, entry in Config.Ways do
		for j in entry.Places do
			if state.seen[`{i}.{j}`] and not looked[i] then
				looked[i] = true
				settled += 1
			end
		end
	end
	local others = looked[state.good] == nil and settled == #Config.Ways - 1
	return {
		right = way == state.good,
		settled = settled,
		known = looked[state.good] == true or others,
		guess = settled == 0,
	}
end

return NightTest
