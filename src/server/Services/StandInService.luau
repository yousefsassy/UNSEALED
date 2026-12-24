--!strict
-- M8-B2's temporary prompts for the steps that later phases build properly (Workspace.M8Chapter.StandIns, one part per
-- fact). C1 replaces the lockers, his call, the hammers, the clue places, the duet and the workroom; C2 the archive and
-- the gallery. A replacement calls ChapterService.Complete itself, and its stand-in part is deleted. Holds no state.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Objective = require(ReplicatedStorage.Shared.Objective)
local Step = require(script.Parent.Parent.Step)
local ChapterService = require(script.Parent.ChapterService)

-- What a stand-in asks for beyond the fact's own requirements. The real duet never refuses over an unread clue (owner,
-- #083), so this goes away with its stand-in in C1.
local ASKS: { [string]: () -> string? } = {
	duet = function()
		return if Objective.Melody(ChapterService.Facts()) then nil else "clues"
	end,
}

local StandInService = {}

function StandInService.Init()
	for _, part in workspace:WaitForChild("M8Chapter"):WaitForChild("StandIns"):GetChildren() do
		Step(part, ASKS[part.Name])
	end
end

return StandInService
