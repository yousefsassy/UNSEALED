--!strict
-- Accessibility twin of the Listener's critical cues (M7-P2B): a caption and a non-directional screen-edge glow for
-- Warning, Retarget and Telegraph. Listener-specific; owned by Controllers/ListenerAudioController, which calls Show every
-- frame with CriticalCues.Showing. So the twin appears only while the cue sound plays, for the same player, with the same
-- priority, expiry, cancel, clear and epoch rules, and it can never say more than the sound does.
-- Captions and glow switch independently (Config.ListenerAudio.Twin keys); the choice is not saved.
-- The Mourner's warnings (Controllers/MournerController) follow the same two switches and use the same plate and edges.
local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Twin = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("ListenerAudio")).Twin

-- House HUD style (RoundController, VaultController): dark plate, stencil grey RobotoMono bold.
local SHADOW = Color3.fromHex("07090B")
local STENCIL = Color3.fromHex("B8C0C6")
local MONO_BOLD = Font.new("rbxasset://fonts/families/RobotoMono.json", Enum.FontWeight.Bold)
local CAPTIONS_ACTION, VISUAL_ACTION = "UnsealedCueCaptions", "UnsealedCueVisual"
-- Edge band depth as a share of the screen: peripheral, clear of the centre, prompts and HUD lines.
local BAND_Y, BAND_X = 0.16, 0.1

local ListenerCueTwin = {}

local captionsOn, visualOn = Twin.CaptionsOn, Twin.VisualOn
local shownKind: string?, shownEnds: number? = nil, nil
local caption: TextLabel
local accent: Frame
local hint: TextLabel
local edges: { Frame } = {}
local hintUntil = 0

local function setEdges(transparency: number, time: number, color: Color3?)
	if GuiService.ReducedMotionEnabled then
		time = 0
	end
	for _, edge in edges do
		if color then
			edge.BackgroundColor3 = color
		end
		TweenService
			:Create(edge, TweenInfo.new(time, Enum.EasingStyle.Linear), { BackgroundTransparency = transparency })
			:Play()
	end
end

local function render(now: number)
	local kind = shownKind
	caption.Visible = captionsOn and kind ~= nil
	if not (visualOn and kind) then
		setEdges(1, Twin.FadeOut)
	end
	if not kind then
		return
	end
	local edge = (Twin.Edge :: any)[kind]
	caption.Text = (Twin.Captions :: any)[kind]
	accent.BackgroundColor3 = edge.color
	if visualOn then
		-- Telegraph: one tightening across the windup that is left; the others ease in. Never a pulse.
		local rise = if kind == "Telegraph" then math.max(0, (shownEnds or now) - now) else Twin.FadeIn
		if kind == "Telegraph" then
			for _, frame in edges do
				frame.BackgroundTransparency = 1 - edge.start
			end
		end
		setEdges(1 - edge.peak, rise, edge.color)
	end
end

local function renderHint()
	local between = workspace:GetAttribute("Phase") ~= "Expedition"
	hint.Visible = between or os.clock() < hintUntil
	local captions = if captionsOn then "ON" else "OFF"
	local visual = if visualOn then "ON" else "OFF"
	hint.Text = `{Twin.CaptionsKey.Name}  CAPTIONS {captions}   ·   {Twin.VisualKey.Name}  VISUAL CUES {visual}`
end

local function onToggle(action: string, state: Enum.UserInputState): Enum.ContextActionResult
	if state ~= Enum.UserInputState.Begin then
		return Enum.ContextActionResult.Pass
	end
	if action == CAPTIONS_ACTION then
		captionsOn = not captionsOn
	else
		visualOn = not visualOn
	end
	render(os.clock())
	hintUntil = os.clock() + Twin.HintTime
	renderHint()
	task.delay(Twin.HintTime, renderHint)
	return Enum.ContextActionResult.Sink
end

-- kind and endsAt from CriticalCues.Showing (nil when no cue is audible). Cheap when unchanged.
function ListenerCueTwin.Show(kind: string?, endsAt: number?)
	if kind == shownKind and endsAt == shownEnds then
		return
	end
	shownKind, shownEnds = kind, endsAt
	render(os.clock())
end

function ListenerCueTwin.Label(name: string, parent: Instance, size: number): TextLabel
	local text = Instance.new("TextLabel")
	text.Name = name
	text.AnchorPoint = Vector2.new(0.5, 1)
	text.AutomaticSize = Enum.AutomaticSize.X
	text.BackgroundColor3 = SHADOW
	text.BackgroundTransparency = 0.2 -- dark enough for stencil text over a bright scene (house plates use 0.3)
	text.BorderSizePixel = 0
	text.FontFace = MONO_BOLD
	text.TextSize = size
	text.TextColor3 = STENCIL
	text.Visible = false
	local padding = Instance.new("UIPadding")
	padding.PaddingLeft = UDim.new(0, 16)
	padding.PaddingRight = UDim.new(0, 12)
	padding.Parent = text
	text.Parent = parent
	return text
end

-- Four bands at the screen edges, invisible until their BackgroundTransparency changes.
function ListenerCueTwin.Edges(gui: ScreenGui): { Frame }
	local bands: { Frame } = {}
	-- Same depth on all four sides: says "now", never "where". Rotation points the gradient inward.
	local sides: { { name: string, at: Vector2, size: Vector2, rotation: number } } = {
		{ name = "Top", at = Vector2.new(0, 0), size = Vector2.new(1, BAND_Y), rotation = 90 },
		{ name = "Bottom", at = Vector2.new(0, 1), size = Vector2.new(1, BAND_Y), rotation = -90 },
		{ name = "Left", at = Vector2.new(0, 0), size = Vector2.new(BAND_X, 1), rotation = 0 },
		{ name = "Right", at = Vector2.new(1, 0), size = Vector2.new(BAND_X, 1), rotation = 180 },
	}
	for _, side in sides do
		local edge = Instance.new("Frame")
		edge.Name = side.name
		edge.AnchorPoint = side.at
		edge.Position = UDim2.fromScale(side.at.X, side.at.Y)
		edge.Size = UDim2.fromScale(side.size.X, side.size.Y)
		edge.BackgroundTransparency = 1
		edge.BorderSizePixel = 0
		local gradient = Instance.new("UIGradient")
		gradient.Rotation = side.rotation
		gradient.Transparency = NumberSequence.new(0, 1) -- opaque at the screen edge, gone inward
		gradient.Parent = edge
		edge.Parent = gui
		table.insert(bands, edge)
	end
	return bands
end

-- Captions and visual cues, as this player has them now.
function ListenerCueTwin.Switches(): (boolean, boolean)
	return captionsOn, visualOn
end

function ListenerCueTwin.Start()
	local gui = Instance.new("ScreenGui")
	gui.Name = "ListenerCueUI"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 5 -- under RoundUI (10): its blackout and debrief cover the twin

	edges = ListenerCueTwin.Edges(gui)

	-- Its own slot above the vault (-136) and power (-96) captions, so none covers another. While the junction-box panel
	-- is open (it fills the middle of a 720p screen) the caption moves above it, under the round banner.
	caption = ListenerCueTwin.Label("Caption", gui, 20)
	local player = Players.LocalPlayer
	local function placeCaption()
		caption.Position = if player:GetAttribute("OpenPanel") == "Electrical"
			then UDim2.new(0.5, 0, 0, 160)
			else UDim2.new(0.5, 0, 1, -184)
	end
	player:GetAttributeChangedSignal("OpenPanel"):Connect(placeCaption)
	placeCaption()
	caption.Size = UDim2.fromOffset(0, 36)
	accent = Instance.new("Frame") -- cue colour as a bar; the words, not the colour, tell the cues apart
	accent.Name = "Accent"
	accent.Position = UDim2.fromOffset(-16, 0) -- the plate's left edge (UIPadding shifts children)
	accent.Size = UDim2.new(0, 4, 1, 0)
	accent.BorderSizePixel = 0
	accent.Parent = caption

	hint = ListenerCueTwin.Label("Hint", gui, 13)
	hint.Position = UDim2.new(0.5, 0, 1, -228)
	hint.Size = UDim2.fromOffset(0, 22)
	hint.TextTransparency = 0.15 -- house secondary text (RoundController KEY_FADE)

	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

	ContextActionService:BindAction(CAPTIONS_ACTION, onToggle, false, Twin.CaptionsKey)
	ContextActionService:BindAction(VISUAL_ACTION, onToggle, false, Twin.VisualKey)
	workspace:GetAttributeChangedSignal("Phase"):Connect(renderHint)
	renderHint()
end

-- Studio test access, through ListenerAudioController.Inspect. Reads state only.
function ListenerCueTwin.Inspect(): any
	return {
		captionsOn = captionsOn,
		visualOn = visualOn,
		kind = shownKind,
		caption = caption and caption.Visible and caption.Text or nil,
		edge = edges[1] and edges[1].BackgroundTransparency,
		edgeColor = edges[1] and edges[1].BackgroundColor3:ToHex(),
		hint = hint and hint.Visible and hint.Text or nil,
	}
end

return ListenerCueTwin
