--!strict
-- One line of chapter text at a time, from replicated state only:
--   a new fact (Workspace Chapter)                         -> everybody sees what the team just did
--   the local Player's Refusal and RefusalAt (server Tell) -> why the server refused this player's request
--   the evidence case's State and Holder                   -> who has it, or where it went
-- The journal and the objective line come in B2.5.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ChapterState = require(script.Parent.Parent:WaitForChild("ChapterState"))
local Chapter = require(ReplicatedStorage.Shared.Config.Chapter)

local player = Players.LocalPlayer

-- VISUAL_DIRECTION palette: shadow plate, stencil grey, sodium amber.
local SHADOW = Color3.fromHex("07090B")
local STENCIL = Color3.fromHex("B8C0C6")
local AMBER = Color3.fromHex("E8A64A")
local MONO_BOLD = Font.new("rbxasset://fonts/families/RobotoMono.json", Enum.FontWeight.Bold)
local SHOW_TIME = 4

local REASONS: { [string]: string } = {
	clues = "THE MELODY IS INCOMPLETE: REPAIR TICKET AND TWO CLUES NEEDED",
	overload = `OVERLOAD: {Chapter.Circuits.Max} CIRCUITS AT MOST`,
	override = "OVERRIDE ACTIVE: ALL POWERED DOORS RELEASED",
	case = "THE EVIDENCE MUST BE IN YOUR HANDS",
	nospace = "NO ROOM TO SET IT DOWN HERE",
	nobody = "NO TEAMMATE CLOSE ENOUGH",
}

local ChapterController = {}

local notice: TextLabel
local shown = 0

local function show(text: string, color: Color3)
	shown += 1
	local token = shown
	notice.Text = text
	notice.TextColor3 = color
	notice.Visible = true
	task.delay(SHOW_TIME, function()
		if token == shown then
			notice.Visible = false
		end
	end)
end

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
			show(`EVIDENCE CARRIED BY {string.upper(if carrier then carrier.DisplayName else "UNKNOWN")}`, STENCIL)
		elseif state == "Dropped" then
			show("EVIDENCE ON THE GROUND", AMBER)
		elseif state == "Safe" then
			show("EVIDENCE SAFE: AT THE CHECKPOINT OR THE TRANSMITTER", STENCIL)
		end
	end
	for _, name in { "State", "Holder" } do
		case:GetAttributeChangedSignal(name):Connect(function()
			task.defer(update)
		end)
	end
end

local function build()
	local gui = Instance.new("ScreenGui")
	gui.Name = "ChapterUI"
	gui.ResetOnSpawn = false
	notice = Instance.new("TextLabel")
	notice.Name = "Notice"
	notice.AnchorPoint = Vector2.new(0.5, 1)
	notice.Position = UDim2.new(0.5, 0, 1, -176) -- above the artifact and power captions
	notice.Size = UDim2.new(1, -32, 0, 32)
	notice.AutomaticSize = Enum.AutomaticSize.Y
	notice.BackgroundColor3 = SHADOW
	notice.BackgroundTransparency = 0.3
	notice.FontFace = MONO_BOLD
	notice.TextSize = 18
	notice.TextWrapped = true
	notice.Visible = false
	notice.Parent = gui
	local limit = Instance.new("UISizeConstraint")
	limit.MaxSize = Vector2.new(560, math.huge)
	limit.Parent = notice
	gui.Parent = player:WaitForChild("PlayerGui")
end

function ChapterController.Start()
	build()
	local known = ChapterState().facts -- a late joiner is not told what happened before
	workspace:GetAttributeChangedSignal("Chapter"):Connect(function()
		local facts = ChapterState().facts
		local new = {}
		for fact in facts do
			if not known[fact] and Chapter.Facts[fact] then
				table.insert(new, Chapter.Facts[fact].Label)
			end
		end
		known = facts
		if #new > 0 then
			table.sort(new)
			show(`+ {table.concat(new, ", ")}`, STENCIL)
		end
	end)
	player:GetAttributeChangedSignal("RefusalAt"):Connect(function()
		local code = player:GetAttribute("Refusal")
		if type(code) == "string" then
			show(reason(code), AMBER)
		end
	end)
	watchCase()
end

return ChapterController
