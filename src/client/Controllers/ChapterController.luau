--!strict
-- Turns replicated chapter state into notices (client/Notice):
--   a new fact or checkpoint (Workspace Chapter)           -> everybody sees what the team just did
--   a line somebody has read for the first time (Workspace Clues)  -> everybody reads it once; the journal keeps it
--   the local Player's Refusal and RefusalAt (server Tell) -> why the server refused this player's request
--   State and Holder of the evidence case, and on the ordinary night of the photograph -> who has it, or where it went
-- The objective line and the journal are JournalController's.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ChapterState = require(script.Parent.Parent:WaitForChild("ChapterState"))
local Notice = require(script.Parent.Parent:WaitForChild("Notice"))
local Chapter = require(ReplicatedStorage.Shared.Config.Chapter)
local Flashlight = require(ReplicatedStorage.Shared.Config.Flashlight)

local player = Players.LocalPlayer

local REASONS: { [string]: string } = {
	nocall = "NOBODY IS WAITING FOR AN ANSWER: THE HUT HAS TO SEND HIS CALL",
	piano = "A TEAMMATE IS AT THE PIANO",
	overload = `OVERLOAD: {Chapter.Circuits.Max} CIRCUITS AT MOST`,
	override = "OVERRIDE ACTIVE: ALL POWERED DOORS RELEASED",
	case = "THE EVIDENCE MUST BE IN YOUR HANDS",
	nospace = "NO ROOM TO SET IT DOWN HERE",
	nobody = "NO TEAMMATE CLOSE ENOUGH",
	full = `YOU CAN CARRY {Flashlight.Battery.MaxSpares} SPARE BATTERIES AT MOST`,
	taken = "NOTHING LEFT HERE FOR YOU",
	occupied = "SOMEBODY IS ALREADY IN THERE",
	inway = "SOMETHING IS IN THE WAY",
	photograph = "A TEAMMATE HAS THE PHOTOGRAPH",
}

local ChapterController = {}

local function reason(code: string): string
	local fact = string.match(code, "^needs (%w+)$")
	if fact and Chapter.Facts[fact] then
		return `REQUIRES {Chapter.Facts[fact].Label}`
	end
	return REASONS[code] or "NOT POSSIBLE NOW"
end

-- The two attributes of something carried change together; the line is worked out once both have arrived.
local function watch(case: Instance, name: string, lines: { [string]: string })
	local last = `{case:GetAttribute("State")}{case:GetAttribute("Holder")}`
	local function update()
		local state, holder = case:GetAttribute("State"), case:GetAttribute("Holder")
		if `{state}{holder}` == last then
			return
		end
		last = `{state}{holder}`
		if state == "Held" then
			local carrier = Players:GetPlayerByUserId(holder)
			Notice(`{name} CARRIED BY {string.upper(if carrier then carrier.DisplayName else "UNKNOWN")}`)
		elseif state == "Dropped" then
			Notice(`{name} ON THE GROUND`, true)
		elseif lines[state] then
			Notice(lines[state])
		end
	end
	for _, attribute in { "State", "Holder" } do
		case:GetAttributeChangedSignal(attribute):Connect(function()
			task.defer(update)
		end)
	end
end

function ChapterController.Start()
	local known = ChapterState() -- a late joiner is not told what happened before
	workspace:GetAttributeChangedSignal("Chapter"):Connect(function()
		local state = ChapterState()
		local new = {}
		for fact in state.facts do
			if not known.facts[fact] and Chapter.Facts[fact] then
				table.insert(new, Chapter.Facts[fact].Label)
			end
		end
		if #new > 0 then
			table.sort(new)
			Notice(`+ {table.concat(new, ", ")}`)
		end
		local checkpoint = state.checkpoint
		if checkpoint and checkpoint ~= known.checkpoint and checkpoint ~= Chapter.Checkpoints[1].Id then
			Notice(`CHECKPOINT SECURED: {string.upper(checkpoint)}`)
		end
		known = state
	end)
	local read = ChapterState().clues
	workspace:GetAttributeChangedSignal("Clues"):Connect(function()
		local clues = ChapterState().clues
		for fact, line in clues do
			if not read[fact] then
				Notice(string.upper(line))
			end
		end
		read = clues
	end)
	player:GetAttributeChangedSignal("RefusalAt"):Connect(function()
		local code = player:GetAttribute("Refusal")
		if type(code) == "string" then
			Notice(reason(code), true)
		end
	end)
	local case = workspace:WaitForChild("M8Chapter"):WaitForChild("Evidence"):WaitForChild("Case")
	watch(case, "EVIDENCE", { Safe = "EVIDENCE SAFE: AT THE CHECKPOINT OR THE TRANSMITTER" })
	local night = workspace:WaitForChild("M8Night", 10) -- only while the Mourner is on
	if night then
		local photograph = night:WaitForChild("Things"):WaitForChild("Photograph")
		watch(photograph, "PHOTOGRAPH", { Cabinet = "PHOTOGRAPH BACK ON HIS CABINET" })
	end
end

return ChapterController
