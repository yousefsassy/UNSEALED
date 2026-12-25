--!strict
-- Short lines above the captions: what the team just did, why a request was refused, what happened to the gear. The
-- newest is at the bottom; several at once stack up instead of replacing each other.
local Players = game:GetService("Players")

-- VISUAL_DIRECTION palette: shadow plate, stencil grey, sodium amber.
local SHADOW = Color3.fromHex("07090B")
local STENCIL = Color3.fromHex("B8C0C6")
local AMBER = Color3.fromHex("E8A64A")
local MONO_BOLD = Font.new("rbxasset://fonts/families/RobotoMono.json", Enum.FontWeight.Bold)
local SHOW_TIME = 4
local MOST = 3

local gui = Instance.new("ScreenGui")
gui.Name = "NoticeUI"
gui.ResetOnSpawn = false
gui.DisplayOrder = 5 -- over a long objective on a phone
local stack = Instance.new("Frame")
stack.Name = "Notices"
stack.AnchorPoint = Vector2.new(0.5, 1)
stack.Position = UDim2.new(0.5, 0, 1, -176) -- above the artifact and power captions
stack.Size = UDim2.new(1, -32, 0, 0)
stack.AutomaticSize = Enum.AutomaticSize.Y
stack.BackgroundTransparency = 1
stack.Parent = gui
local limit = Instance.new("UISizeConstraint")
limit.MaxSize = Vector2.new(560, math.huge)
limit.Parent = stack
local layout = Instance.new("UIListLayout")
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Padding = UDim.new(0, 4)
layout.Parent = stack
gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

local shown: { TextLabel } = {}
local count = 0

-- warn: amber, for a refusal or a loss.
return function(text: string, warn: boolean?)
	if workspace:GetAttribute("NoticesHidden") then
		return -- horror test
	end
	count += 1
	local line = Instance.new("TextLabel")
	line.Name = "Notice"
	line.LayoutOrder = count
	line.Size = UDim2.new(1, 0, 0, 32)
	line.AutomaticSize = Enum.AutomaticSize.Y
	line.BackgroundColor3 = SHADOW
	line.BackgroundTransparency = 0.3
	line.BorderSizePixel = 0
	line.FontFace = MONO_BOLD
	line.TextSize = 18
	line.TextWrapped = true
	line.TextColor3 = if warn then AMBER else STENCIL
	line.Text = text
	line.Parent = stack
	table.insert(shown, line)
	if #shown > MOST then
		(table.remove(shown, 1) :: TextLabel):Destroy()
	end
	task.delay(SHOW_TIME, function()
		local index = table.find(shown, line)
		if index then
			table.remove(shown, index)
			line:Destroy()
		end
	end)
end
