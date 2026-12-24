--!strict
-- Client side of the electrical task (see TaskService). The server opens the junction-box panel with
-- ElectricalTask("Open", session, box); this renders it only from the box's replicated attributes
-- (Snapshot = "revision;state;patch;reading;operatorUserId", Known = "feed:terminal,...") and sends
-- ElectricalTask(session, "Patch" | "Close", feed, terminal, revision).
-- After a send, input waits for a new revision or Config.ResyncTimeout, then re-renders from the latest snapshot,
-- so lost, stale or rate-limited requests never lock the panel. ElectricalTask("Powered") shows a short caption.
local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local ElectricalTask =
	require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("ElectricalTask"))

local player = Players.LocalPlayer

-- VISUAL_DIRECTION palette (shadow, concrete) plus a neutral stencil grey for labels.
local SHADOW = Color3.fromHex("07090B")
local PLATE = Color3.fromHex("14191D")
local CONCRETE = Color3.fromHex("2B3238")
local STENCIL = Color3.fromHex("B8C0C6")
local MONO = Font.fromEnum(Enum.Font.RobotoMono)
local MONO_BOLD = Font.new("rbxasset://fonts/families/RobotoMono.json", Enum.FontWeight.Bold)

local N = ElectricalTask.Connections
local FEEDS = ElectricalTask.Feeds
local WIDTH, HEIGHT = 560, 440
local SOCKET = 56
local FEED_TOP, TERMINAL_TOP = 50, 210
local CLOSE_ACTION = "UnsealedCloseElectrical"

local ElectricalTaskController = {}

type Snapshot = { revision: number, state: string, patch: { number }, reading: number, operator: number }

local remote: RemoteEvent
local gui: ScreenGui
local panel: Frame
local wires: Frame
local feedButtons: { TextButton } = {}
local feedStrokes: { UIStroke } = {}
local terminalButtons: { TextButton } = {}
local terminalTags: { TextLabel } = {}
local circuitLamp: Frame
local circuitWord: TextLabel
local schedule: TextLabel
local needle: Frame
local ammeterValue: TextLabel
local status: TextLabel
local caption: TextLabel
local captionToken = 0

local box: Instance? = nil
local session = 0
local selected: number? = nil
local pendingRevision: number? = nil
local hiddenPrompt: ProximityPrompt? = nil
local watch: RBXScriptConnection? = nil

local function centerX(index: number): number
	return 141 + 90 * (index - 1)
end

local function parse(): Snapshot?
	local source = box and box:GetAttribute("Snapshot")
	if type(source) ~= "string" then
		return nil
	end
	local revision, state, patchText, reading, operator = string.match(source, "^(%d+);(%a+);([%d,]+);(%d+);(%-?%d+)$") -- Studio test players have negative UserIds
	if not revision then
		return nil
	end
	local patch = {}
	for value in string.gmatch(patchText :: string, "%d+") do
		table.insert(patch, tonumber(value) :: number)
	end
	if #patch ~= N then
		return nil
	end
	return {
		revision = tonumber(revision) :: number,
		state = state :: string,
		patch = patch,
		reading = tonumber(reading) :: number,
		operator = tonumber(operator) :: number,
	}
end

local function knownFeeds(): { [number]: number }
	local byTerminal = {}
	local source = box and box:GetAttribute("Known")
	if type(source) == "string" then
		for feed, terminal in string.gmatch(source, "(%d+):(%d+)") do
			byTerminal[tonumber(terminal) :: number] = tonumber(feed) :: number
		end
	end
	return byTerminal
end

local function label(name: string, x: number, y: number, w: number, h: number, size: number, color: Color3): TextLabel
	local text = Instance.new("TextLabel")
	text.Name = name
	text.Position = UDim2.fromOffset(x, y)
	text.Size = UDim2.fromOffset(w, h)
	text.BackgroundTransparency = 1
	text.FontFace = MONO
	text.TextSize = size
	text.TextColor3 = color
	text.TextXAlignment = Enum.TextXAlignment.Left
	text.TextWrapped = true
	text.ZIndex = 3
	text.Parent = panel
	return text
end

local function socket(name: string, x: number, y: number, round: boolean): (TextButton, UIStroke)
	local b = Instance.new("TextButton")
	b.Name = name
	b.AnchorPoint = Vector2.new(0.5, 0)
	b.Position = UDim2.fromOffset(x, y)
	b.Size = UDim2.fromOffset(SOCKET, SOCKET)
	b.BackgroundColor3 = SHADOW
	b.AutoButtonColor = false
	b.FontFace = MONO_BOLD
	b.TextSize = 24
	b.ZIndex = 2
	local corner = Instance.new("UICorner")
	corner.CornerRadius = if round then UDim.new(0.5, 0) else UDim.new(0, 6)
	corner.Parent = b
	local stroke = Instance.new("UIStroke")
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Thickness = 2
	stroke.Parent = b
	b.Parent = panel
	return b, stroke
end

local function line(from: Vector2, to: Vector2, color: Color3, transparency: number)
	local delta = to - from
	local segment = Instance.new("Frame")
	segment.AnchorPoint = Vector2.new(0.5, 0.5)
	segment.Position = UDim2.fromOffset((from.X + to.X) / 2, (from.Y + to.Y) / 2)
	segment.Size = UDim2.fromOffset(delta.Magnitude, 4)
	segment.Rotation = math.deg(math.atan2(delta.Y, delta.X))
	segment.BackgroundColor3 = color
	segment.BackgroundTransparency = transparency
	segment.BorderSizePixel = 0
	segment.Parent = wires
end

local function canEdit(snapshot: Snapshot?): boolean
	return snapshot ~= nil and snapshot.state == "Wiring" and snapshot.operator == player.UserId
end

local function render()
	local snapshot = parse()
	if not snapshot then
		status.Text = "NO SIGNAL"
		return
	end
	if pendingRevision and snapshot.revision ~= pendingRevision then
		pendingRevision = nil
	end
	local editable = canEdit(snapshot)
	if not editable then
		selected = nil
	end

	-- Wires: seated wires run from the feed socket to the terminal; loose wires hang as short stubs.
	wires:ClearAllChildren()
	for feed, terminal in snapshot.patch do
		local from = Vector2.new(centerX(feed), FEED_TOP + SOCKET)
		if terminal == 0 then
			line(from, from + Vector2.new(0, 22), FEEDS[feed].Color, 0.35)
		else
			line(from, Vector2.new(centerX(terminal), TERMINAL_TOP), FEEDS[feed].Color, 0)
		end
	end
	for feed, button in feedButtons do
		local stroke = feedStrokes[feed]
		stroke.Thickness = if feed == selected then 5 else 2
		button.BackgroundColor3 = if feed == selected then CONCRETE else SHADOW
	end
	local seatedOn = {}
	for feed, terminal in snapshot.patch do
		if terminal ~= 0 then
			seatedOn[terminal] = feed
		end
	end
	for terminal, tag in terminalTags do
		local feed = seatedOn[terminal]
		tag.Text = if feed then FEEDS[feed].Letter else "-"
		tag.TextColor3 = if feed then FEEDS[feed].Color else CONCRETE
		terminalButtons[terminal].BackgroundColor3 = if feed then PLATE else SHADOW
	end

	local known = knownFeeds()
	local entries = table.create(N, "")
	for terminal = 1, N do
		local feed = known[terminal]
		entries[terminal] = `{terminal}:{if feed then FEEDS[feed].Letter else "?"}`
	end
	schedule.Text = table.concat(entries, "  ")

	TweenService:Create(needle, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {
		Position = UDim2.fromOffset(4 + 200 * snapshot.reading / N, 0),
	}):Play()
	ammeterValue.Text = `{snapshot.reading} / {N}`

	local color = if snapshot.state == "Wiring"
		then ElectricalTask.Red
		elseif snapshot.state == "Ready" then ElectricalTask.Amber
		else ElectricalTask.Green
	circuitLamp.BackgroundColor3 = color
	circuitWord.TextColor3 = color
	circuitWord.Text = if snapshot.state == "Wiring"
		then "OPEN"
		elseif snapshot.state == "Ready" then "READY"
		else "POWER"
	if snapshot.state == "Ready" then
		status.Text = "CIRCUIT CLOSED. ENGAGE THE MAIN BREAKER: SWITCHGEAR, NORTH WALL."
	elseif snapshot.state == "Powered" then
		status.Text = "POWER RESTORED. SECURITY TERMINAL ONLINE."
	elseif not editable then
		status.Text = "READ-ONLY: ANOTHER OPERATOR HOLDS THE PANEL."
	elseif selected then
		status.Text = `FEED {FEEDS[selected].Letter} SELECTED. CHOOSE A TERMINAL.`
	else
		status.Text = "CIRCUIT OPEN. SELECT A FEED, THEN A TERMINAL."
	end
end

local function send(action: string, feed: number, terminal: number)
	local snapshot = parse()
	if not snapshot or session == 0 then
		return
	end
	remote:FireServer(session, action, feed, terminal, snapshot.revision)
	if action == "Patch" then
		local waitingFor = snapshot.revision
		pendingRevision = waitingFor
		task.delay(ElectricalTask.ResyncTimeout, function()
			if pendingRevision == waitingFor then
				pendingRevision = nil -- lost, stale or refused: resync from the latest snapshot
				if box then
					render()
				end
			end
		end)
	end
end

local function onFeed(feed: number)
	if pendingRevision or not canEdit(parse()) then
		return
	end
	selected = if selected == feed then nil else feed
	render()
end

local function onTerminal(terminal: number)
	local snapshot = parse()
	if pendingRevision or not snapshot or not canEdit(snapshot) then
		return
	end
	local chosen = selected
	if chosen then
		selected = nil
		send("Patch", chosen, terminal)
	else
		local seated = table.find(snapshot.patch, terminal)
		if seated then
			send("Patch", seated, 0) -- pull the wire
		end
	end
	render()
end

local function hide()
	panel.Visible = false
	box = nil
	session = 0
	selected = nil
	pendingRevision = nil
	if watch then
		watch:Disconnect()
		watch = nil
	end
	if hiddenPrompt then
		hiddenPrompt.Enabled = true
		hiddenPrompt = nil
	end
	ContextActionService:UnbindAction(CLOSE_ACTION)
end

local function requestClose()
	if box then
		send("Close", 0, 0)
	end
	hide()
end

local function show(id: number, target: Instance)
	hide()
	session = id
	box = target
	watch = target:GetAttributeChangedSignal("Snapshot"):Connect(render)
	local prompt = target:FindFirstChildWhichIsA("ProximityPrompt", true)
	if prompt then
		prompt.Enabled = false -- local only: the server's prompt stays enabled for everyone else
		hiddenPrompt = prompt
	end
	ContextActionService:BindAction(CLOSE_ACTION, function(_, inputState)
		if inputState == Enum.UserInputState.Begin then
			requestClose()
		end
		return Enum.ContextActionResult.Sink
	end, false, Enum.KeyCode.E, Enum.KeyCode.ButtonB)
	render()
	panel.Visible = true
end

-- Each caption gets a token, so an older caption's timer never hides a newer one.
local function showCaption()
	captionToken += 1
	local token = captionToken
	caption.Visible = true
	task.delay(ElectricalTask.CaptionTime, function()
		if token == captionToken then
			caption.Visible = false
		end
	end)
end

local function hideCaption()
	captionToken += 1
	caption.Visible = false
end

local function build()
	gui = Instance.new("ScreenGui")
	gui.Name = "ElectricalTaskUI"
	gui.ResetOnSpawn = false
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
	gui.DisplayOrder = 5

	panel = Instance.new("Frame")
	panel.Name = "Panel"
	panel.AnchorPoint = Vector2.new(0.5, 0.5)
	panel.Position = UDim2.fromScale(0.5, 0.5)
	panel.Size = UDim2.fromOffset(WIDTH, HEIGHT)
	panel.BackgroundColor3 = PLATE
	panel.BackgroundTransparency = 0.04
	panel.Visible = false
	local stroke = Instance.new("UIStroke")
	stroke.Color = CONCRETE
	stroke.Thickness = 3
	stroke.Parent = panel
	-- Desktop first: shrink only when the screen is smaller than the panel (mobile layout is MVP work).
	local scale = Instance.new("UIScale")
	scale.Parent = panel
	local camera = workspace.CurrentCamera
	local function fit()
		local view = camera.ViewportSize
		scale.Scale = math.clamp(math.min((view.X - 24) / WIDTH, (view.Y - 72) / HEIGHT), 0.6, 1)
	end
	camera:GetPropertyChangedSignal("ViewportSize"):Connect(fit)
	fit()

	wires = Instance.new("Frame")
	wires.Name = "Wires"
	wires.Size = UDim2.fromScale(1, 1)
	wires.BackgroundTransparency = 1
	wires.ZIndex = 1
	wires.Parent = panel

	local title = label("Title", 16, 12, 360, 22, 18, STENCIL)
	title.FontFace = MONO_BOLD
	title.Text = "JUNCTION BOX JB-2"
	circuitLamp = Instance.new("Frame")
	circuitLamp.Name = "CircuitLamp"
	circuitLamp.Position = UDim2.fromOffset(452, 16)
	circuitLamp.Size = UDim2.fromOffset(14, 14)
	circuitLamp.ZIndex = 3
	local lampCorner = Instance.new("UICorner")
	lampCorner.CornerRadius = UDim.new(0.5, 0)
	lampCorner.Parent = circuitLamp
	circuitLamp.Parent = panel
	circuitWord = label("CircuitWord", 474, 12, 74, 22, 14, STENCIL)
	circuitWord.FontFace = MONO_BOLD

	label("FeedRow", 16, FEED_TOP + 20, 70, 16, 12, STENCIL).Text = "FEED"
	label("TerminalRow", 16, TERMINAL_TOP + 20, 70, 16, 12, STENCIL).Text = "TERM"
	for feed = 1, N do
		local info = FEEDS[feed]
		local name = label(`FeedName{feed}`, centerX(feed) - 28, FEED_TOP - 16, SOCKET, 14, 12, info.Color)
		name.Text = info.Name
		name.TextXAlignment = Enum.TextXAlignment.Center
		local b, ring = socket(`Feed{feed}`, centerX(feed), FEED_TOP, true)
		b.Text = info.Letter
		b.TextColor3 = info.Color
		ring.Color = info.Color
		feedStrokes[feed] = ring
		b.Activated:Connect(function()
			onFeed(feed)
		end)
		feedButtons[feed] = b
	end
	for terminal = 1, N do
		local b, ring = socket(`Terminal{terminal}`, centerX(terminal), TERMINAL_TOP, false)
		b.Text = ""
		ring.Color = STENCIL
		local number = Instance.new("TextLabel")
		number.Name = "Number"
		number.Size = UDim2.fromScale(1, 0.6)
		number.BackgroundTransparency = 1
		number.FontFace = MONO_BOLD
		number.TextSize = 22
		number.TextColor3 = STENCIL
		number.Text = tostring(terminal)
		number.ZIndex = 3
		number.Parent = b
		local tag = Instance.new("TextLabel")
		tag.Name = "Tag"
		tag.Position = UDim2.fromScale(0, 0.6)
		tag.Size = UDim2.new(1, 0, 0.4, -2)
		tag.BackgroundTransparency = 1
		tag.FontFace = MONO_BOLD
		tag.TextSize = 14
		tag.ZIndex = 3
		tag.Parent = b
		b.Activated:Connect(function()
			onTerminal(terminal)
		end)
		terminalButtons[terminal] = b
		terminalTags[terminal] = tag
	end

	local divider = Instance.new("Frame")
	divider.Position = UDim2.fromOffset(16, 282)
	divider.Size = UDim2.fromOffset(WIDTH - 32, 1)
	divider.BackgroundColor3 = CONCRETE
	divider.BorderSizePixel = 0
	divider.Parent = panel

	label("ScheduleLabel", 16, 292, 300, 14, 12, STENCIL).Text = "LOAD SCHEDULE  terminal:feed"
	schedule = label("Schedule", 16, 310, 300, 22, 16, STENCIL)
	schedule.FontFace = MONO_BOLD
	label("AmmeterLabel", 336, 292, 100, 14, 12, STENCIL).Text = "AMMETER"
	ammeterValue = label("AmmeterValue", 444, 292, 100, 14, 12, STENCIL)
	ammeterValue.TextXAlignment = Enum.TextXAlignment.Right
	local dial = Instance.new("Frame")
	dial.Name = "Dial"
	dial.Position = UDim2.fromOffset(336, 310)
	dial.Size = UDim2.fromOffset(208, 24)
	dial.BackgroundColor3 = SHADOW
	dial.BorderSizePixel = 0
	dial.ClipsDescendants = true
	dial.Parent = panel
	for mark = 0, N do
		local tick = Instance.new("Frame")
		tick.Position = UDim2.fromOffset(4 + 200 * mark / N, 14)
		tick.Size = UDim2.fromOffset(1, 10)
		tick.BackgroundColor3 = STENCIL
		tick.BorderSizePixel = 0
		tick.Parent = dial
	end
	needle = Instance.new("Frame")
	needle.Name = "Needle"
	needle.AnchorPoint = Vector2.new(0.5, 0)
	needle.Position = UDim2.fromOffset(4, 0)
	needle.Size = UDim2.fromOffset(3, 24)
	needle.BackgroundColor3 = ElectricalTask.Amber
	needle.BorderSizePixel = 0
	needle.Parent = dial

	local help = label("Help", 16, 342, WIDTH - 32, 32, 12, STENCIL)
	help.TextTransparency = 0.25
	help.Text = "Seat every feed on its terminal. SCHEDULE: confirmed pairs. "
		.. "AMMETER: how many feeds sit correctly. Click a seated terminal to pull its wire."
	status = label("Status", 16, 384, 392, 44, 14, STENCIL)
	status.FontFace = MONO_BOLD
	status.TextYAlignment = Enum.TextYAlignment.Center

	local closeButton = Instance.new("TextButton")
	closeButton.Name = "Close"
	closeButton.Position = UDim2.fromOffset(WIDTH - 136, 384)
	closeButton.Size = UDim2.fromOffset(120, 44)
	closeButton.BackgroundColor3 = SHADOW
	closeButton.FontFace = MONO
	closeButton.TextSize = 16
	closeButton.TextColor3 = STENCIL
	closeButton.Text = "CLOSE  [E]"
	closeButton.Modal = true -- frees the mouse cursor in first person while the panel is visible
	local closeStroke = Instance.new("UIStroke")
	closeStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	closeStroke.Color = STENCIL
	closeStroke.Transparency = 0.4
	closeStroke.Parent = closeButton
	closeButton.Activated:Connect(requestClose)
	closeButton.Parent = panel
	panel.Parent = gui

	caption = Instance.new("TextLabel")
	caption.Name = "Caption"
	caption.AnchorPoint = Vector2.new(0.5, 1)
	caption.Position = UDim2.new(0.5, 0, 1, -96)
	caption.Size = UDim2.fromOffset(520, 32)
	caption.BackgroundColor3 = SHADOW
	caption.BackgroundTransparency = 0.3
	caption.FontFace = MONO_BOLD
	caption.TextSize = 18
	caption.TextColor3 = ElectricalTask.Green
	caption.Text = "POWER RESTORED  /  SECURITY TERMINAL ONLINE"
	caption.Visible = false
	caption.Parent = gui

	gui.Parent = player:WaitForChild("PlayerGui")
end

function ElectricalTaskController.Start()
	remote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("ElectricalTask") :: RemoteEvent
	build()
	remote.OnClientEvent:Connect(function(kind: string, id: any, target: any)
		if kind == "Open" and type(id) == "number" and typeof(target) == "Instance" then
			show(id, target)
		elseif kind == "Close" and id == session then
			hide()
		elseif kind == "Powered" then
			showCaption()
		end
	end)
	player.CharacterRemoving:Connect(function()
		if box then
			hide()
		end
	end)
	workspace:GetAttributeChangedSignal("Expedition"):Connect(hideCaption) -- a new expedition: power is off again
end

return ElectricalTaskController
