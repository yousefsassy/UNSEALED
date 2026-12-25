--!strict
-- Turns replicated chapter state into notices (client/Notice):
--   a new fact or checkpoint (Workspace Chapter)           -> everybody sees what the team just did
--   the local Player's Refusal and RefusalAt (server Tell) -> why the server refused this player's request
--   the evidence case's State and Holder                   -> who has it, or where it went
-- The objective line and the journal are JournalController's.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ChapterState = require(script.Parent.Parent:WaitForChild("ChapterState"))
local Notice = require(script.Parent.Parent:WaitForChild("Notice"))
local Chapter = require(ReplicatedStorage.Shared.Config.Chapter)
local Flashlight = require(ReplicatedStorage.Shared.Config.Flashlight)

local player = Players.LocalPlayer

local REASONS: { [string]: string } = {
	clues = "THE MELODY IS INCOMPLETE: REPAIR TICKET AND TWO CLUES NEEDED",
	overload = `OVERLOAD: {Chapter.Circuits.Max} CIRCUITS AT MOST`,
	override = "OVERRIDE ACTIVE: ALL POWERED DOORS RELEASED",
	case = "THE EVIDENCE MUST BE IN YOUR HANDS",
	nospace = "NO ROOM TO SET IT DOWN HERE",
	nobody = "NO TEAMMATE CLOSE ENOUGH",
	full = `YOU CAN CARRY {Flashlight.Battery.MaxSpares} SPARE BATTERIES AT MOST`,
	taken = "NOTHING LEFT HERE FOR YOU",
	occupied = "SOMEBODY IS ALREADY IN THERE",
	inway = "SOMETHING IS IN THE WAY",
}

local ChapterController = {}

local function reason(code: string): string
	local fact = string.match(code, "^needs (%w+)$")
	if fact and Chapter.Facts[fact] then
		return `REQUIRES {Chapter.Facts[fact].Label}`
	end
	return REASONS[code] or "NOT POSSIBLE NOW"
end

-- The case's two attributes change together; the line is worked out once both have arrived.
local function watchCase()
	local case = workspace:WaitForChild("M8Chapter"):WaitForChild("Evidence"):WaitForChild("Case")
	local last = `{case:GetAttribute("State")}{case:GetAttribute("Holder")}`
	local function update()
		local state, holder = case:GetAttribute("State"), case:GetAttribute("Holder")
		if `{state}{holder}` == last then
			return
		end
		last = `{state}{holder}`
		if state == "Held" then
			local carrier = Players:GetPlayerByUserId(holder)
			Notice(`EVIDENCE CARRIED BY {string.upper(if carrier then carrier.DisplayName else "UNKNOWN")}`)
		elseif state == "Dropped" then
			Notice("EVIDENCE ON THE GROUND", true)
		elseif state == "Safe" then
			Notice("EVIDENCE SAFE: AT THE CHECKPOINT OR THE TRANSMITTER")
		end
	end
	for _, name in { "State", "Holder" } do
		case:GetAttributeChangedSignal(name):Connect(function()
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
	player:GetAttributeChangedSignal("RefusalAt"):Connect(function()
		local code = player:GetAttribute("Refusal")
		if type(code) == "string" then
			Notice(reason(code), true)
		end
	end)
	watchCase()
end

return ChapterController
