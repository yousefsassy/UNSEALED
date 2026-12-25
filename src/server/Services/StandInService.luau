--!strict
-- M8-B2's temporary prompts for the steps that later phases build properly (Workspace.M8Chapter.StandIns, one part per
-- fact). C1 replaces the lockers, the hammers, the clue places and the workroom; C2 the archive and the gallery. A
-- replacement calls ChapterService.Complete itself, and its stand-in part is deleted (his call and the duet: PianoService).
-- Holds no state.
local Step = require(script.Parent.Parent.Step)

local StandInService = {}

function StandInService.Init()
	for _, part in workspace:WaitForChild("M8Chapter"):WaitForChild("StandIns"):GetChildren() do
		Step(part)
	end
end

return StandInService
