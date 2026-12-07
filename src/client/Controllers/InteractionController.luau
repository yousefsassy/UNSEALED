--!strict
-- Client side of the interaction pattern (see InteractionService). The ProximityPrompt (E / tap) is handled on
-- the server; when the server answers Interaction("Open", target), this shows a minimal terminal panel.
-- Buttons send Interaction(target, "Activate" | "Close"). The server may close the panel at any time
-- (death, range). While open: the panel frees the mouse (Modal), the prompt hides locally, E closes.
local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer

-- VISUAL_DIRECTION palette: shadow, concrete, CRT green, sodium amber.
local SHADOW = Color3.fromHex("07090B")
local CONCRETE = Color3.fromHex("2B3238")
local CRT_GREEN = Color3.fromHex("5BE36B")
local AMBER = Color3.fromHex("E8A64A")
local MONO = Font.fromEnum(Enum.Font.RobotoMono)

local InteractionController = {}

local remote: RemoteEvent
local panel: Frame
local title: TextLabel
local status: TextLabel
local current: Instance? = nil
local hiddenPrompt: ProximityPrompt? = nil
local watch: RBXScriptConnection? = nil

local function label(parent: Instance, name: string, order: number, size: number, color: Color3): TextLabel
	local text = Instance.new("TextLabel")
	text.Name = name
	text.LayoutOrder = order
	text.Size = UDim2.new(1, 0, 0, size + 6)
	text.BackgroundTransparency = 1
	text.FontFace = MONO
	text.TextSize = size
	text.TextColor3 = color
	text.TextXAlignment = Enum.TextXAlignment.Left
	text.TextTruncate = Enum.TextTruncate.AtEnd
	text.Parent = parent
	return text
end

local function button(parent: Instance, name: string, text: string, color: Color3, onClick: () -> ()): TextButton
	local b = Instance.new("TextButton")
	b.Name = name
	b.Size = UDim2.new(0.5, -4, 0, 44) -- 44 px: minimum comfortable touch target
	b.BackgroundColor3 = SHADOW
	b.AutoButtonColor = true
	b.FontFace = MONO
	b.TextSize = 16
	b.Text = text
	b.TextColor3 = color
	b.Modal = true -- frees the mouse cursor in first person while the panel is visible
	local stroke = Instance.new("UIStroke")
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Color = color
	stroke.Transparency = 0.4
	stroke.Parent = b
	b.Activated:Connect(onClick)
	b.Parent = parent
	return b
end

local function refreshStatus()
	local target = current
	if target then
		local cycles = (target:GetAttribute("Activations") :: number?) or 0
		status.Text = `STATUS  ONLINE    CYCLES  {cycles}`
	end
end

local function hide()
	panel.Visible = false
	current = nil
	if watch then
		watch:Disconnect()
		watch = nil
	end
	if hiddenPrompt then
		hiddenPrompt.Enabled = true
		hiddenPrompt = nil
	end
	ContextActionService:UnbindAction("UnsealedCloseInteraction")
end

local function requestClose()
	local target = current
	if target then
		remote:FireServer(target, "Close")
	end
	hide()
end

local function show(target: Instance)
	if current then
		hide()
	end
	current = target
	local name = target:GetAttribute("DisplayName")
	title.Text = if type(name) == "string" then name else string.upper(target.Name)
	refreshStatus()
	watch = target:GetAttributeChangedSignal("Activations"):Connect(refreshStatus)
	local prompt = target:FindFirstChildWhichIsA("ProximityPrompt", true)
	if prompt then
		prompt.Enabled = false -- local only: the server's prompt stays enabled for everyone else
		hiddenPrompt = prompt
	end
	ContextActionService:BindAction("UnsealedCloseInteraction", function(_, state)
		if state == Enum.UserInputState.Begin then
			requestClose()
		end
		return Enum.ContextActionResult.Sink
	end, false, Enum.KeyCode.E, Enum.KeyCode.ButtonB)
	panel.Visible = true
end

local function build()
	local gui = Instance.new("ScreenGui")
	gui.Name = "InteractionUI"
	gui.ResetOnSpawn = false
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

	panel = Instance.new("Frame")
	panel.Name = "Panel"
	panel.AnchorPoint = Vector2.new(0.5, 0.5)
	panel.Position = UDim2.fromScale(0.5, 0.5)
	panel.Size = UDim2.fromScale(0.86, 0)
	panel.AutomaticSize = Enum.AutomaticSize.Y
	panel.BackgroundColor3 = SHADOW
	panel.BackgroundTransparency = 0.08
	panel.Visible = false
	local limit = Instance.new("UISizeConstraint")
	limit.MaxSize = Vector2.new(380, math.huge)
	limit.Parent = panel
	local stroke = Instance.new("UIStroke")
	stroke.Color = CONCRETE
	stroke.Thickness = 2
	stroke.Parent = panel
	local padding = Instance.new("UIPadding")
	padding.PaddingTop = UDim.new(0, 14)
	padding.PaddingBottom = UDim.new(0, 14)
	padding.PaddingLeft = UDim.new(0, 16)
	padding.PaddingRight = UDim.new(0, 16)
	padding.Parent = panel
	local list = Instance.new("UIListLayout")
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Padding = UDim.new(0, 8)
	list.Parent = panel

	title = label(panel, "Title", 1, 18, CRT_GREEN)
	status = label(panel, "Status", 2, 14, CRT_GREEN)
	status.TextTransparency = 0.25

	local row = Instance.new("Frame")
	row.Name = "Buttons"
	row.LayoutOrder = 3
	row.Size = UDim2.new(1, 0, 0, 44)
	row.BackgroundTransparency = 1
	local rowLayout = Instance.new("UIListLayout")
	rowLayout.FillDirection = Enum.FillDirection.Horizontal
	rowLayout.Padding = UDim.new(0, 8)
	rowLayout.SortOrder = Enum.SortOrder.LayoutOrder
	rowLayout.Parent = row
	row.Parent = panel
	local run = button(row, "Activate", "RUN CYCLE", AMBER, function()
		if current then
			remote:FireServer(current, "Activate")
		end
	end)
	run.LayoutOrder = 1
	local closeButton = button(row, "Close", "CLOSE", CRT_GREEN, requestClose)
	closeButton.LayoutOrder = 2

	panel.Parent = gui
	gui.Parent = player:WaitForChild("PlayerGui")
end

function InteractionController.Start()
	remote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Interaction") :: RemoteEvent
	build()
	remote.OnClientEvent:Connect(function(kind: string, target: Instance?)
		if kind == "Open" and target then
			show(target)
		elseif kind == "Close" and target == current then
			hide()
		end
	end)
	player.CharacterRemoving:Connect(function()
		if current then
			hide()
		end
	end)
end

return InteractionController
