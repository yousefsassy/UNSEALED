--!strict
-- What the carrier of the evidence case sees and may ask (server: EvidenceService): a carry line with two buttons, set
-- down and hand over. Keys and gamepad through ContextActionService, touch through the buttons themselves; both exist
-- only while this player carries the case. Everything is drawn from the case's attributes State and Holder.
local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer

-- VISUAL_DIRECTION palette: shadow plate, stencil grey, sodium amber.
local SHADOW = Color3.fromHex("07090B")
local STENCIL = Color3.fromHex("B8C0C6")
local AMBER = Color3.fromHex("E8A64A")
local MONO_BOLD = Font.new("rbxasset://fonts/families/RobotoMono.json", Enum.FontWeight.Bold)
local ACTIONS = {
	{ name = "SetDown", text = "SET DOWN", key = Enum.KeyCode.G, pad = Enum.KeyCode.DPadDown },
	{ name = "HandOver", text = "HAND OVER", key = Enum.KeyCode.H, pad = Enum.KeyCode.DPadUp },
}
local PAD_NAMES = { SetDown = "D-PAD DOWN", HandOver = "D-PAD UP" }

local EvidenceController = {}

local remote: RemoteEvent
local row: Frame
local buttons: { [string]: TextButton } = {}
local carrying = false

local function build()
	local gui = Instance.new("ScreenGui")
	gui.Name = "EvidenceUI"
	gui.ResetOnSpawn = false
	row = Instance.new("Frame")
	row.Name = "Carrying"
	row.AnchorPoint = Vector2.new(0, 1)
	row.Position = UDim2.new(0, 16, 1, -70) -- above the artifact's carry line
	row.AutomaticSize = Enum.AutomaticSize.XY
	row.BackgroundTransparency = 1
	row.Visible = false
	row.Parent = gui
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, 6)
	layout.Wraps = true
	layout.Parent = row
	local function style(item: TextLabel | TextButton, order: number, color: Color3)
		item.LayoutOrder = order
		item.AutomaticSize = Enum.AutomaticSize.X
		item.BackgroundColor3 = SHADOW
		item.BackgroundTransparency = 0.3
		item.FontFace = MONO_BOLD
		item.TextSize = 16
		item.TextColor3 = color
		local padding = Instance.new("UIPadding")
		padding.PaddingLeft, padding.PaddingRight = UDim.new(0, 10), UDim.new(0, 10)
		padding.Parent = item
		item.Parent = row
	end
	local label = Instance.new("TextLabel")
	label.Text = "CARRYING — THE EVIDENCE"
	style(label, 0, AMBER)
	for order, action in ACTIONS do
		local button = Instance.new("TextButton")
		button.Name = action.name
		style(button, order, STENCIL)
		button.Activated:Connect(function()
			remote:FireServer(action.name)
		end)
		buttons[action.name] = button
	end
	gui.Parent = player:WaitForChild("PlayerGui")
end

local function relabel()
	local input = UserInputService.PreferredInput
	local height = if input == Enum.PreferredInput.Touch then 44 else 28
	for _, action in ACTIONS do
		local hint = if input == Enum.PreferredInput.Touch
			then ""
			elseif input == Enum.PreferredInput.Gamepad then ` [{PAD_NAMES[action.name]}]`
			else ` [{action.key.Name}]`
		buttons[action.name].Text = action.text .. hint
	end
	for _, item in row:GetChildren() do
		if item:IsA("GuiObject") then
			item.Size = UDim2.fromOffset(0, height)
		end
	end
end

local function setCarrying(on: boolean)
	if on == carrying then
		return
	end
	carrying = on
	row.Visible = on
	for _, action in ACTIONS do
		local id = `Unsealed{action.name}`
		if on then
			ContextActionService:BindAction(id, function(_, state: Enum.UserInputState)
				if state == Enum.UserInputState.Begin then
					remote:FireServer(action.name)
				end
				return Enum.ContextActionResult.Sink
			end, false, action.key, action.pad)
		else
			ContextActionService:UnbindAction(id)
		end
	end
end

function EvidenceController.Start()
	remote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Evidence") :: RemoteEvent
	build()
	relabel()
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(relabel)
	local case = workspace:WaitForChild("M8Chapter"):WaitForChild("Evidence"):WaitForChild("Case")
	local function update()
		setCarrying(case:GetAttribute("State") == "Held" and case:GetAttribute("Holder") == player.UserId)
	end
	case:GetAttributeChangedSignal("Holder"):Connect(update)
	case:GetAttributeChangedSignal("State"):Connect(update)
	update()
end

return EvidenceController
