--!strict
-- The local player's gear on screen (server: EquipmentService, Player attributes Light, Charge, Spares, GearTaken):
--   one line with the battery and the spares, once the player owns something
--   notices when gear is found, loaded, running low, empty or left behind by a death
--   supply spots this player has already used disappear for them alone
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Notice = require(script.Parent.Parent:WaitForChild("Notice"))
local Flashlight = require(ReplicatedStorage.Shared.Config.Flashlight)

local player = Players.LocalPlayer
local BATTERY = Flashlight.Battery

-- VISUAL_DIRECTION palette: shadow plate, stencil grey, sodium amber.
local SHADOW = Color3.fromHex("07090B")
local STENCIL = Color3.fromHex("B8C0C6")
local AMBER = Color3.fromHex("E8A64A")
local MONO_BOLD = Font.new("rbxasset://fonts/families/RobotoMono.json", Enum.FontWeight.Bold)

local EquipmentController = {}

type Gear = { light: boolean, charge: number, spares: number }
local label: TextLabel
local supplies: Instance
local last: Gear = { light = false, charge = 0, spares = 0 }
local leftBehind = false

local function read(): Gear
	return {
		light = player:GetAttribute("Light") == true,
		charge = player:GetAttribute("Charge") or 0,
		spares = player:GetAttribute("Spares") or 0,
	}
end

-- Above the evidence row. On touch the objective stands there (JournalController), so it goes to the top right.
local function place()
	local touch = UserInputService.PreferredInput == Enum.PreferredInput.Touch
	label.AnchorPoint = if touch then Vector2.new(1, 0) else Vector2.new(0, 1)
	label.Position = if touch then UDim2.new(1, -16, 0, 8) else UDim2.new(0, 16, 1, -122)
end

local function build()
	local gui = Instance.new("ScreenGui")
	gui.Name = "EquipmentUI"
	gui.ResetOnSpawn = false
	label = Instance.new("TextLabel")
	label.Name = "Gear"
	label.Size = UDim2.fromOffset(0, 26)
	label.AutomaticSize = Enum.AutomaticSize.X
	label.BackgroundColor3 = SHADOW
	label.BackgroundTransparency = 0.3
	label.BorderSizePixel = 0
	label.FontFace = MONO_BOLD
	label.TextSize = 15
	label.Visible = false
	local padding = Instance.new("UIPadding")
	padding.PaddingLeft, padding.PaddingRight = UDim.new(0, 10), UDim.new(0, 10)
	padding.Parent = label
	label.Parent = gui
	gui.Parent = player:WaitForChild("PlayerGui")
end

local function announce(now: Gear)
	if workspace:GetAttribute("Phase") ~= "Expedition" then
		leftBehind = false
		return -- a reset takes everything back
	end
	local alive = player:GetAttribute("Agent") == "Alive"
	if now.light and not last.light then
		local key = UserInputService.PreferredInput == Enum.PreferredInput.KeyboardAndMouse
		Notice(if key then "+ FLASHLIGHT [F]" else "+ FLASHLIGHT")
	elseif now.charge == 0 and last.charge > 0 then
		Notice(
			if now.spares > 0
				then "BATTERY DEAD: SWITCH THE LIGHT ON AGAIN TO LOAD A SPARE"
				else "BATTERY DEAD, NO SPARES LEFT",
			true
		)
	elseif now.charge <= BATTERY.Low and last.charge > BATTERY.Low then
		Notice("BATTERY LOW", true)
	elseif now.charge > last.charge then
		Notice("SPARE BATTERY LOADED")
	end
	if now.spares > last.spares then
		Notice(`+ SPARE BATTERY ({now.spares} OF {BATTERY.MaxSpares})`)
	elseif now.spares < last.spares and now.charge <= last.charge then
		leftBehind = true -- not loaded, so lost: told once there is a screen to read it on
	end
	if leftBehind and alive then
		leftBehind = false
		Notice("YOUR SPARE BATTERIES LIE WHERE YOU FELL", true)
	end
end

local function hideTaken()
	local taken = string.split(player:GetAttribute("GearTaken") or "", ",")
	for _, part in supplies:GetChildren() do
		local prompt = part:FindFirstChildWhichIsA("ProximityPrompt", true)
		if part:IsA("BasePart") and prompt and part.Name ~= "Pile" and part.Name ~= "Dropped" then
			local gone = table.find(taken, part.Name) ~= nil
			part.LocalTransparencyModifier = if gone then 1 else 0
			prompt.Enabled = not gone -- local only: teammates still see theirs
		end
	end
end

local function refresh()
	local now = read()
	announce(now)
	last = now
	local spares = if now.spares > 0 then `  +{now.spares} SPARE` else ""
	label.Visible = (now.light or now.spares > 0) and player:GetAttribute("Agent") == "Alive" -- not over a teammate's view
	label.Text = if now.light then `BATTERY {math.round(now.charge * 100)}%{spares}` else `NO FLASHLIGHT{spares}`
	label.TextColor3 = if now.light and now.charge > BATTERY.Low then STENCIL else AMBER
	hideTaken()
end

function EquipmentController.Start()
	supplies = workspace:WaitForChild("M8Chapter"):WaitForChild("Gear")
	build()
	place()
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(place)
	last = read()
	-- The server changes several attributes at once; one refresh sees them all.
	local waiting = false
	local function later()
		if not waiting then
			waiting = true
			task.defer(function()
				waiting = false
				refresh()
			end)
		end
	end
	for _, name in { "Light", "Charge", "Spares", "GearTaken", "Agent" } do
		player:GetAttributeChangedSignal(name):Connect(later)
	end
	supplies.DescendantAdded:Connect(later) -- streamed in again with the server's look
	refresh()
end

return EquipmentController
