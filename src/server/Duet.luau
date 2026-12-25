--!strict
-- The rules of the duet (pure): which of her notes are missing and where they are found, what she hums and plays of them,
-- whether an answer is right. Spec: tests/Duet.spec. The tune: Config/Melody. Contract: docs/m8_c1a/STEP2_BRIEF_094.md 3.
--   The last note is missing in every run, and one of the others. She has lost it: nobody hears it from her before the
--   answer is right.
--   What she hums keeps its time. A missing note stays empty for as long as it would last, so it always fits the score.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Clues = require(ReplicatedStorage.Shared.Config.Clues)
local Melody = require(ReplicatedStorage.Shared.Config.Melody)

-- other: the missing note beside the last. clues: which of her notes each place holds. The third place confirms one that
-- the score shows.
export type Layout = { other: number, clues: { [string]: number } }
export type Notes = { number | false } -- false: a place left empty

local LAST = #Melody.Answer

local Duet = {}

-- All twelve, always in the same order.
function Duet.Layouts(): { Layout }
	local all = {}
	for other = 1, LAST - 1 do
		for _, inside in Clues.Inside do
			for _, last in Clues.Places do
				if last ~= inside then
					local clues = {}
					for _, place in Clues.Places do
						clues[place] = if place == inside
							then other
							elseif place == last then LAST
							elseif other == 1 then 2
							else 1
					end
					table.insert(all, { other = other, clues = clues })
				end
			end
		end
	end
	return all
end

function Duet.Deal(seed: number): Layout
	local all = Duet.Layouts()
	return all[Random.new(seed):NextInteger(1, #all)]
end

-- What can still be read on the score, place by place.
function Duet.Score(layout: Layout): Notes
	local notes: Notes = {}
	for place, key in Melody.Answer do
		notes[place] = if place == layout.other or place == LAST then false else key
	end
	return notes
end

-- What she makes of it: 2 what she remembers, 3 what she finds at the piano, 4 the answer. The first two break off.
function Duet.Performance(layout: Layout, count: number): Notes
	local notes: Notes = {}
	for place = 1, if count == 4 then LAST else LAST - 1 do
		notes[place] = if count == 2 and place == layout.other then false else Melody.Answer[place]
	end
	return notes
end

function Duet.Right(keys: { number }): boolean
	for place, key in Melody.Answer do
		if keys[place] ~= key then
			return false
		end
	end
	return #keys == LAST
end

return Duet
