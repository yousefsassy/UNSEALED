--!strict
-- Pure wire-routing puzzle logic (no Instances), used by TaskService and tests/ElectricalPuzzle.spec.
-- n feeds are patched onto n terminals. The solution is a random permutation feed -> terminal, so every
-- generated puzzle is solvable. `known` lists the feeds whose pair is printed on the load schedule.
-- A patch is { [feed]: terminal }, 0 = loose wire; a terminal holds at most one feed.
-- The caller passes the Random, so tests inject a seed and the server keeps its seed private.
local ElectricalPuzzle = {}

export type Puzzle = { solution: { number }, known: { number } }

local function shuffled(rng: Random, n: number): { number }
	local list = table.create(n, 0)
	for i = 1, n do
		list[i] = i
	end
	for i = n, 2, -1 do
		local j = rng:NextInteger(1, i)
		list[i], list[j] = list[j], list[i]
	end
	return list
end

function ElectricalPuzzle.Generate(rng: Random, n: number, knownCount: number): Puzzle
	assert(n >= 1 and knownCount >= 0 and knownCount < n, "ElectricalPuzzle: need 1 <= n and 0 <= known < n")
	local solution = shuffled(rng, n)
	local known = table.move(shuffled(rng, n), 1, knownCount, 1, {})
	table.sort(known)
	return { solution = solution, known = known }
end

function ElectricalPuzzle.NewPatch(n: number): { number }
	return table.create(n, 0)
end

-- Applies one move in place: terminal 0 pulls the feed's wire; a terminal held by another feed drops that wire.
-- Returns nil, or a reason ("range", "nochange") and leaves the patch untouched.
function ElectricalPuzzle.Patch(patch: { number }, feed: number, terminal: number): string?
	local n = #patch
	if not (feed >= 1 and feed <= n and feed % 1 == 0 and terminal >= 0 and terminal <= n and terminal % 1 == 0) then
		return "range"
	end
	if patch[feed] == terminal then
		return "nochange"
	end
	if terminal ~= 0 then
		for other, held in patch do
			if held == terminal then
				patch[other] = 0
			end
		end
	end
	patch[feed] = terminal
	return nil
end

-- Number of wires seated on their correct terminal (the ammeter reading).
function ElectricalPuzzle.Reading(patch: { number }, solution: { number }): number
	local count = 0
	for feed, terminal in patch do
		if terminal ~= 0 and terminal == solution[feed] then
			count += 1
		end
	end
	return count
end

function ElectricalPuzzle.Solved(patch: { number }, solution: { number }): boolean
	return #patch == #solution and ElectricalPuzzle.Reading(patch, solution) == #solution
end

-- "3,0,1,5,2": the patch as replicated in the Snapshot attribute.
function ElectricalPuzzle.Encode(patch: { number }): string
	return table.concat(patch, ",")
end

-- "3:1,1:4": known feeds with their terminal, as replicated in the Known attribute.
function ElectricalPuzzle.EncodeKnown(puzzle: Puzzle): string
	local parts = table.create(#puzzle.known, "")
	for i, feed in puzzle.known do
		parts[i] = `{feed}:{puzzle.solution[feed]}`
	end
	return table.concat(parts, ",")
end

return ElectricalPuzzle
