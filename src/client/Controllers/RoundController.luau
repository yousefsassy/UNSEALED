--!strict
-- Round presentation (M6 P1-P4), drawn only from replicated attributes: Workspace Phase, PhaseEndsAt, Expedition,
-- Outcome, Results (the frozen snapshot as JSON), Gate*, Lift*, every Player's Agent, and the local Player's LiftRefusal
-- and LiftRefusalAt (see RoundService and TransportService). It observes; it never decides an outcome or a time.
--   Pending, or no expedition running -> blackout card: the expedition being prepared, or awaiting the next one
--   Alive while Preparing -> a stand-by line; the blackout fades out on the own spawn
--   Alive in Expedition -> a short deployment line, then the lift line (countdown, ride, cancellation, refused pull) or,
--     once the broadcast has ended, the gate line (who or what is missing, countdown)
--   Dead or Waiting in Expedition -> spectating (below) after a short signal-lost cut, or a signal-lost blackout
--     when nobody can be watched (opaque at once: the camera may still be on a body)
--   Dead also shows when the next return comes and how many are left (Workspace ReturnAt, Returns)
--   Returning -> blackout card until the new body stands at the checkpoint
--   Results -> about 2 s fade to black, then the debrief dossier (Shared/Debrief) and the next-expedition countdown;
--     project audio is isolated (AudioBus.Isolate) until the phase leaves Results
--   Lift departing or moving -> the lights of both lift cars shift to sodium amber (local tweens of the Studio-owned
--     lights); anything else restores the values they had before the shift
-- Dying costs the team a return, so the standard reset-character button is disabled.
-- Spectating (P3; rules in Shared/Spectate): the camera's subject is the target's Humanoid; SpectatorView then shows
-- the target from a third-person camera that follows the target's own view direction (#049, third person M7 #059).
-- Q/E, gamepad L1/R1 and two touch buttons cycle living participants. Bindings
-- exist only while spectating; leaving it unbinds them. Whenever the player is not spectating, the camera belongs to
-- the own living character: set here, because the engine does not hand it over on every client (look()).
-- Project Sounds are heard from CurrentCamera (the SoundService default), so hearing follows the watched agent too.
local ContextActionService = game:GetService("ContextActionService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local AudioBus = require(script.Parent.Parent:WaitForChild("AudioBus"))
local SpectatorView = require(script.Parent.Parent:WaitForChild("SpectatorView"))
local Debrief = require(ReplicatedStorage.Shared.Debrief)
local Round = require(ReplicatedStorage.Shared.Config.Round)
local Spectate = require(ReplicatedStorage.Shared.Spectate)

local player = Players.LocalPlayer

-- VISUAL_DIRECTION palette: shadow, stencil grey, sodium amber, emergency red; the dossier is a dark sheet.
local SHADOW = Color3.fromHex("07090B")
local SHEET = Color3.fromHex("0D1114")
local STENCIL = Color3.fromHex("B8C0C6")
local AMBER = Color3.fromHex("E8A64A")
local RED_TEXT = Color3.fromHex("FF4A3D") -- emergency red #E0201C lifted for text on the dark sheet (>= 4.5:1)
local DIM = STENCIL:Lerp(SHADOW, 0.25) -- secondary statuses (DISCONNECTED, NOT DEPLOYED), still >= 4.5:1
local KEY_FADE = 0.15 -- secondary text transparency (about 7.7:1 on the sheet)
local LENS_AMBER = Color3.fromRGB(190, 118, 44) -- VISUAL_DIRECTION amber lens
local MONO = Font.new("rbxasset://fonts/families/RobotoMono.json")
local MONO_BOLD = Font.new("rbxasset://fonts/families/RobotoMono.json", Enum.FontWeight.Bold)
local REFRESH = 0.25 -- seconds between countdown refreshes
local REFUSAL_TIME = 3 -- seconds a refused pull's reason stays on screen
-- Presentation timing (seconds). The debrief fits inside the server's Results time (Round.ResultsTime, 12 s).
local FADE = 2 -- Results: fade to black before the dossier
local LINE_STEP = 0.2 -- the dossier reveals one line per step
local REVEAL = 1.2 -- a blackout lifting (own spawn, a spectator view arriving)
local SIGNAL_CUT = 1.5 -- own death: signal-lost cut before the spectator view
local STAMP_TIME = 4 -- the deployment line at the start of an expedition
local LIFT_SHIFT, LIFT_RESTORE, LIFT_GAIN = 1.5, 0.8, 1.25 -- lift lights: to amber, back, brightness factor
local REASONS: { [string]: string } = { -- lift and gate
	sealed = "SEAL NOT RELEASED",
	finished = "NOTHING LEFT TO DO BELOW",
	evidence = "THE EVIDENCE IS STILL DOWN HERE",
	dead = "LIFT DEAD, USE THE MAINTENANCE STAIR",
	cargo = "SOMEONE MUST CARRY THE EVIDENCE",
	aboard = "EVERYONE MUST BE HERE",
	rearming = "LIFT REARMING",
}
local PREV, NEXT = "UnsealedSpectatePrev", "UnsealedSpectateNext"
local HINTS: { [Enum.PreferredInput]: string } = {
	[Enum.PreferredInput.Gamepad] = "L1 / R1 — SWITCH AGENT",
	[Enum.PreferredInput.Touch] = "< / > — SWITCH AGENT",
}

local RoundController = {}

local cover: Frame -- full-screen black whose transparency fades
local card: Frame
local title: TextLabel
local detail: TextLabel
local sub: TextLabel
local dossier: Frame? = nil
local dossierLines: { GuiObject } = {} -- in reveal order; the last is the next-expedition line
local dossierSource: string? = nil -- the Results JSON the dossier was built from
local coverGoal = 1
local coverTween: Tween? = nil
local liftAmber = false
-- Strong keys: an Instance's Lua proxy can be collected while the Instance lives, which would lose a weak entry.
local liftOriginals: { [Instance]: { [string]: any } } = {}
local lastPhase: any, lastAgent: any = nil, nil
local resultsAt, deployedAt, deadAt = -math.huge, -math.huge, -math.huge
local revealing = false -- Results until the last dossier line shows: rendered every frame for an even reveal
local gui: ScreenGui
local banner: TextLabel
local hint: TextLabel
local switches: Frame -- touch previous / next buttons
local spectating = false
local targetId: number? = nil -- the watched player's UserId (kept after they leave, to move on to the next one)

local switch: (step: number) -> ()

local function text(parent: Instance, name: string, size: number, color: Color3): TextLabel
	local label = Instance.new("TextLabel")
	label.Name = name
	label.BackgroundTransparency = 1
	label.FontFace = MONO_BOLD
	label.TextSize = size
	label.TextColor3 = color
	label.TextTruncate = Enum.TextTruncate.AtEnd
	label.Parent = parent
	return label
end

local function build()
	gui = Instance.new("ScreenGui")
	gui.Name = "RoundUI"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 10 -- above the gameplay panels and captions

	cover = Instance.new("Frame")
	cover.Name = "Cover"
	cover.Size = UDim2.fromScale(1, 1)
	cover.BackgroundColor3 = SHADOW
	cover.BackgroundTransparency = 1
	cover.BorderSizePixel = 0
	cover.Parent = gui

	-- A centred stack (640 px wide at most); lines wrap rather than truncate, so a narrow window keeps every word.
	card = Instance.new("Frame")
	card.Name = "Card"
	card.AnchorPoint = Vector2.new(0.5, 0.5)
	card.Position = UDim2.fromScale(0.5, 0.5)
	card.Size = UDim2.new(1, -48, 0, 0)
	card.AutomaticSize = Enum.AutomaticSize.Y
	card.BackgroundTransparency = 1
	card.Visible = false
	card.Parent = gui
	local cardLimit = Instance.new("UISizeConstraint")
	cardLimit.MaxSize = Vector2.new(640, math.huge)
	cardLimit.Parent = card
	local stack = Instance.new("UIListLayout")
	stack.SortOrder = Enum.SortOrder.LayoutOrder
	stack.HorizontalAlignment = Enum.HorizontalAlignment.Center
	stack.Padding = UDim.new(0, 10)
	stack.Parent = card
	local function cardLine(name: string, order: number, size: number, color: Color3): TextLabel
		local label = text(card, name, size, color)
		label.LayoutOrder = order
		label.Size = UDim2.fromScale(1, 0)
		label.AutomaticSize = Enum.AutomaticSize.Y
		label.TextWrapped = true
		label.TextTruncate = Enum.TextTruncate.None
		return label
	end
	local header = cardLine("Header", 1, 13, STENCIL)
	header.FontFace = MONO
	header.Text = "UNSEALED · CONTAINMENT DIVISION"
	header.TextTransparency = 0.35
	title = cardLine("Title", 2, 28, STENCIL)
	detail = cardLine("Detail", 3, 18, AMBER)
	sub = cardLine("Sub", 4, 15, STENCIL)
	sub.FontFace = MONO
	sub.TextTransparency = KEY_FADE

	-- Banner over hint, 560 px wide at most; a long line wraps and pushes the hint down.
	local top = Instance.new("Frame")
	top.Name = "Top"
	top.AnchorPoint = Vector2.new(0.5, 0)
	top.Position = UDim2.new(0.5, 0, 0, 64)
	top.Size = UDim2.new(1, -32, 0, 0)
	top.AutomaticSize = Enum.AutomaticSize.Y
	top.BackgroundTransparency = 1
	top.Parent = gui
	local topLimit = Instance.new("UISizeConstraint")
	topLimit.MaxSize = Vector2.new(560, math.huge)
	topLimit.Parent = top
	local topLayout = Instance.new("UIListLayout")
	topLayout.SortOrder = Enum.SortOrder.LayoutOrder
	topLayout.Padding = UDim.new(0, 2)
	topLayout.Parent = top

	banner = text(top, "Banner", 16, STENCIL)
	banner.LayoutOrder = 1
	banner.Size = UDim2.new(1, 0, 0, 30)
	banner.AutomaticSize = Enum.AutomaticSize.Y
	banner.TextWrapped = true
	banner.TextTruncate = Enum.TextTruncate.None
	banner.BackgroundColor3 = SHADOW
	banner.BackgroundTransparency = 0.3
	banner.Visible = false

	hint = text(top, "Hint", 13, STENCIL)
	hint.LayoutOrder = 2
	hint.Size = UDim2.new(1, 0, 0, 20)
	hint.TextTransparency = KEY_FADE
	hint.Visible = false

	switches = Instance.new("Frame")
	switches.Name = "SpectateSwitch"
	switches.AnchorPoint = Vector2.new(0.5, 1)
	switches.Position = UDim2.new(0.5, 0, 1, -24)
	switches.Size = UDim2.fromOffset(200, 56)
	switches.BackgroundTransparency = 1
	switches.Visible = false
	switches.Parent = gui
	for step = -1, 1, 2 do
		local x = (step + 1) / 2 -- left edge for previous, right edge for next
		local button = Instance.new("TextButton")
		button.Name = if step < 0 then "Prev" else "Next"
		button.Text = if step < 0 then "<" else ">"
		button.AnchorPoint = Vector2.new(x, 0)
		button.Position = UDim2.fromScale(x, 0)
		button.Size = UDim2.fromOffset(72, 56)
		button.BackgroundColor3 = SHADOW
		button.BackgroundTransparency = 0.3
		button.FontFace = MONO_BOLD
		button.TextSize = 24
		button.TextColor3 = STENCIL
		button.Parent = switches
		button.Activated:Connect(function()
			switch(step)
		end)
	end

	gui.Parent = player:WaitForChild("PlayerGui")
end

-- One fade at a time; time 0 sets the cover at once (a blackout must never show a frame of the world first).
local function setCover(goal: number, time: number)
	if goal == coverGoal then
		return
	end
	coverGoal = goal
	if coverTween then
		coverTween:Cancel()
		coverTween = nil
	end
	if time <= 0 then
		cover.BackgroundTransparency = goal
		return
	end
	local fade =
		TweenService:Create(cover, TweenInfo.new(time, Enum.EasingStyle.Sine), { BackgroundTransparency = goal })
	coverTween = fade
	fade:Play()
end

-- The freight lift's Studio-owned lights (Lights: lamps and their Neon lenses) shift to sodium amber and back. Each
-- instance's own values are recorded the first time it is touched, so the restore returns exactly what the server
-- set; an instance streamed in again arrives with those values anyway.
local function setLiftLights(on: boolean)
	if on == liftAmber then
		return
	end
	liftAmber = on
	local facility = workspace:FindFirstChild("Facility")
	local rooms = facility and facility:FindFirstChild("Rooms")
	local room = rooms and rooms:FindFirstChild("FreightElevator")
	local chapter = workspace:FindFirstChild("M8Chapter")
	local cars = chapter and chapter:FindFirstChild("Lift")
	local items = {}
	for _, root in { room and room:FindFirstChild("Lights") or false, cars and cars:FindFirstChild("Upper") or false } do
		if root then
			table.move(root:GetDescendants(), 1, #root:GetDescendants(), #items + 1, items)
		end
	end
	for item in liftOriginals do
		if not item:IsDescendantOf(workspace) then
			liftOriginals[item] = nil -- streamed out or removed: a returning copy carries the server's values
		end
	end
	local info = TweenInfo.new(if on then LIFT_SHIFT else LIFT_RESTORE, Enum.EasingStyle.Sine)
	for _, item in items do
		local goal: { [string]: any }? = nil
		if item:IsA("Light") then
			local original = liftOriginals[item] or { Color = item.Color, Brightness = item.Brightness }
			liftOriginals[item] = original
			goal = if on then { Color = AMBER, Brightness = original.Brightness * LIFT_GAIN } else original
		elseif item:IsA("BasePart") and item.Material == Enum.Material.Neon then
			local original = liftOriginals[item] or { Color = item.Color }
			liftOriginals[item] = original
			goal = if on then { Color = LENS_AMBER } else original
		end
		if goal then
			TweenService:Create(item, info, goal):Play()
		end
	end
end

local function line(parent: Instance, order: number, key: string, value: string, color: Color3?): Frame
	local row = Instance.new("Frame")
	row.Name = `Line{order}`
	row.LayoutOrder = order
	row.BackgroundTransparency = 1
	row.Size = UDim2.new(1, 0, 0, 22)
	row.AutomaticSize = Enum.AutomaticSize.Y
	row.Visible = false
	row.Parent = parent
	local left = text(row, "Key", 14, STENCIL)
	left.FontFace = MONO
	left.Text = key
	left.TextTransparency = KEY_FADE
	left.TextXAlignment = Enum.TextXAlignment.Left
	left.Size = UDim2.new(0.5, 0, 0, 22)
	-- Values wrap rather than truncate, so a narrow window still shows the whole fact.
	local right = text(row, "Value", 14, color or STENCIL)
	right.Text = value
	right.TextXAlignment = Enum.TextXAlignment.Left
	right.TextYAlignment = Enum.TextYAlignment.Top
	right.TextTruncate = Enum.TextTruncate.None
	right.TextWrapped = true
	right.Position = UDim2.new(0.5, 0, 0, 3)
	right.Size = UDim2.new(0.5, 0, 0, 16)
	right.AutomaticSize = Enum.AutomaticSize.Y
	return row
end

local function rule(parent: Instance, order: number): Frame
	local bar = Instance.new("Frame")
	bar.Name = `Rule{order}`
	bar.LayoutOrder = order
	bar.BackgroundColor3 = STENCIL
	bar.BackgroundTransparency = 0.8
	bar.BorderSizePixel = 0
	bar.Size = UDim2.new(1, 0, 0, 1)
	bar.Visible = false
	bar.Parent = parent
	return bar
end

-- The outcome: the dossier's dominant line, large, in its colour, on a panel tinted and outlined with it.
local function outcomeBlock(parent: Instance, order: number, value: string, color: Color3): Frame
	local block = Instance.new("Frame")
	block.Name = "Outcome"
	block.LayoutOrder = order
	block.BackgroundColor3 = color
	block.BackgroundTransparency = 0.9
	block.BorderSizePixel = 0
	block.Size = UDim2.fromScale(1, 0)
	block.AutomaticSize = Enum.AutomaticSize.Y
	block.Visible = false
	block.Parent = parent
	local stroke = Instance.new("UIStroke")
	stroke.Color = color
	stroke.Transparency = 0.5
	stroke.Parent = block
	local padding = Instance.new("UIPadding")
	padding.PaddingTop, padding.PaddingBottom = UDim.new(0, 10), UDim.new(0, 12)
	padding.PaddingLeft, padding.PaddingRight = UDim.new(0, 14), UDim.new(0, 14)
	padding.Parent = block
	local layout = Instance.new("UIListLayout")
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, 4)
	layout.Parent = block
	local key = text(block, "Key", 12, STENCIL)
	key.FontFace = MONO
	key.Text = "OUTCOME"
	key.TextTransparency = KEY_FADE
	key.TextXAlignment = Enum.TextXAlignment.Left
	key.LayoutOrder = 1
	key.Size = UDim2.new(1, 0, 0, 16)
	local big = text(block, "Value", 28, color)
	big.Text = value
	big.TextXAlignment = Enum.TextXAlignment.Left
	big.TextWrapped = true
	big.TextTruncate = Enum.TextTruncate.None
	big.LayoutOrder = 2
	big.Size = UDim2.fromScale(1, 0)
	big.AutomaticSize = Enum.AutomaticSize.Y
	return block
end

-- The debrief dossier: a dark sheet over the black cover, one line per fact, revealed in order by render().
local function buildDossier(view: Debrief.View)
	local sheet = Instance.new("Frame")
	sheet.Name = "Dossier"
	sheet.AnchorPoint = Vector2.new(0.5, 0.5)
	sheet.Position = UDim2.fromScale(0.5, 0.5)
	sheet.Size = UDim2.new(1, -32, 0, 0) -- 600 px wide at most; narrower windows get the full width less a margin
	sheet.AutomaticSize = Enum.AutomaticSize.Y
	local limit = Instance.new("UISizeConstraint")
	limit.MaxSize = Vector2.new(600, math.huge)
	limit.Parent = sheet
	sheet.BackgroundColor3 = SHEET
	sheet.BorderSizePixel = 0
	sheet.Visible = false
	local stroke = Instance.new("UIStroke")
	stroke.Color = STENCIL
	stroke.Transparency = 0.8
	stroke.Parent = sheet
	local padding = Instance.new("UIPadding")
	padding.PaddingTop, padding.PaddingBottom = UDim.new(0, 24), UDim.new(0, 24)
	padding.PaddingLeft, padding.PaddingRight = UDim.new(0, 24), UDim.new(0, 24)
	padding.Parent = sheet
	local layout = Instance.new("UIListLayout")
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, 6)
	layout.Parent = sheet

	local lines: { GuiObject } = {}
	local function add(item: GuiObject)
		table.insert(lines, item)
	end
	local stamp = line(sheet, 1, "UNSEALED · CONTAINMENT DIVISION", "RESTRICTED", RED_TEXT)
	local stampKey, stampValue = stamp:FindFirstChild("Key") :: TextLabel, stamp:FindFirstChild("Value") :: TextLabel
	stampValue.TextXAlignment = Enum.TextXAlignment.Right
	stampKey.TextSize, stampValue.TextSize = 12, 12
	stampKey.Size = UDim2.new(0.7, 0, 0, 22) -- the letterhead is longer than the stamp
	stampValue.Position, stampValue.Size = UDim2.new(0.7, 0, 0, 3), UDim2.new(0.3, 0, 0, 16)
	add(stamp)
	local heading = text(sheet, "Heading", 20, STENCIL)
	heading.LayoutOrder = 2
	heading.Text = `FIELD DEBRIEF — EXPEDITION {view.serial}`
	heading.TextXAlignment = Enum.TextXAlignment.Left
	heading.Size = UDim2.new(1, 0, 0, 30)
	heading.Visible = false
	add(heading)
	add(rule(sheet, 3))
	local order = 4
	add(outcomeBlock(sheet, order, view.outcome, if view.success then AMBER else RED_TEXT))
	for _, pair in view.rows do
		order += 1
		add(line(sheet, order, pair[1], pair[2]))
	end
	order += 1
	add(rule(sheet, order))
	order += 1
	local columns = line(sheet, order, "AGENT", "FINAL STATUS")
	local columnValue = columns:FindFirstChild("Value") :: TextLabel
	columnValue.FontFace = MONO
	columnValue.TextTransparency = KEY_FADE
	add(columns)
	for _, agent in view.agents do
		order += 1
		local status = agent[2]
		local color = if status == "KIA" then RED_TEXT elseif status == "EXTRACTED" then STENCIL else DIM
		add(line(sheet, order, agent[1], status, color))
	end
	order += 1
	add(rule(sheet, order))
	order += 1
	local nextLine = text(sheet, "Next", 14, AMBER)
	nextLine.LayoutOrder = order
	nextLine.TextXAlignment = Enum.TextXAlignment.Left
	nextLine.Size = UDim2.new(1, 0, 0, 22)
	nextLine.Visible = false
	add(nextLine)

	sheet.Parent = gui
	dossier, dossierLines = sheet, lines
end

-- Keeps the dossier in step with the replicated record: built once per record, removed when it is cleared.
local function syncDossier(): boolean
	local source = workspace:GetAttribute("Results")
	local json = if type(source) == "string" then source else nil
	if json == dossierSource then
		return dossier ~= nil
	end
	dossierSource = json
	if dossier then
		dossier:Destroy()
		dossier, dossierLines = nil, {}
	end
	local ok, record = pcall(HttpService.JSONDecode, HttpService, json or "")
	local view = if json and ok then Debrief.Build(record) else nil
	if view then
		buildDossier(view)
	end
	return dossier ~= nil
end

local function assigned(): number
	local count = 0
	for _, other in Players:GetPlayers() do
		local agent = other:GetAttribute("Agent")
		if agent == "Pending" or agent == "Alive" then
			count += 1
		end
	end
	return count
end

local function secondsTo(name: string): number
	local ends = workspace:GetAttribute(name)
	return if type(ends) == "number" then math.max(0, math.ceil(ends - workspace:GetServerTimeNow())) else 0
end

local function why(reason: any, missing: any): string
	if type(missing) == "string" then
		return `WAITING FOR {string.upper(missing)}`
	end
	return REASONS[reason] or "NOT POSSIBLE NOW"
end

local function liftLine(): string?
	local now = workspace:GetServerTimeNow()
	local left = secondsTo("LiftEndsAt")
	local lift = workspace:GetAttribute("Lift")
	if lift == "Departing" then
		return `LIFT DEPARTING IN {left} — STAY IN THE CAGE`
	elseif lift == "Moving" then
		return `LIFT MOVING — {left}`
	elseif lift == "Cancelled" and left > 0 then
		return `DEPARTURE CANCELLED — {why(
			workspace:GetAttribute("LiftReason"),
			workspace:GetAttribute("LiftMissing")
		)}`
	end
	local at = player:GetAttribute("LiftRefusalAt")
	if type(at) == "number" and now - at < REFUSAL_TIME then
		return `LIFT LOCKED — {why(player:GetAttribute("LiftRefusal"), workspace:GetAttribute("LiftMissing"))}`
	end
	return nil
end

-- The way out of the chapter, from the end of the broadcast on.
local function gateLine(): string?
	local gate = workspace:GetAttribute("Gate")
	if gate == "Leaving" then
		return `LEAVING IN {secondsTo("GateEndsAt")} — STAY ON THE ROAD`
	elseif gate == "Open" then
		return `OUTER GATE OPEN — {why(workspace:GetAttribute("GateReason"), workspace:GetAttribute("GateMissing"))}`
	end
	return nil
end

-- What a dead player is waiting for.
local function returnLine(): string
	local left = workspace:GetAttribute("Returns")
	local at = workspace:GetAttribute("ReturnAt")
	if type(at) == "number" then
		return `RETURN IN {math.max(0, math.ceil(at - workspace:GetServerTimeNow()))} — {left} LEFT`
	end
	return if left == 0 then "NO RETURNS LEFT" else "WAITING FOR A TEAM RETURN"
end

local function livingHumanoid(other: Player): Humanoid?
	local character = other.Character
	local humanoid = character and character.Parent and character:FindFirstChildOfClass("Humanoid")
	return if humanoid and humanoid.Health > 0 and humanoid.RootPart then humanoid else nil
end

-- Living current participants other than the local player, ascending ids. A character whose root is not streamed
-- in does not count, so the camera never follows a body the client cannot see.
local function candidates(): { number }
	local ids = {}
	for _, other in Players:GetPlayers() do
		if other ~= player and other:GetAttribute("Agent") == "Alive" and livingHumanoid(other) then
			table.insert(ids, other.UserId)
		end
	end
	table.sort(ids)
	return ids
end

-- Points the camera at a body. A client that joined during an expedition has never had a character: its camera starts
-- Fixed (the subject alone moves nothing) and the engine did not take it back on its later spawns (seen in #046).
local function look(subject: Humanoid)
	local camera = workspace.CurrentCamera
	if camera.CameraType ~= Enum.CameraType.Custom then
		camera.CameraType = Enum.CameraType.Custom
	end
	if camera.CameraSubject ~= subject then
		camera.CameraSubject = subject
	end
end

-- Picks the target (step 0: keep, +1 / -1: cycle) and points the camera at it. nil: nobody can be watched; the
-- camera stays on the last body, hidden by the blackout (the engine ignores a nil CameraSubject, seen in #044).
local function follow(step: number): Player?
	targetId = Spectate.Pick(candidates(), targetId, step)
	local target = if targetId then Players:GetPlayerByUserId(targetId) else nil
	local subject = if target then livingHumanoid(target) else nil
	if target and subject then
		look(subject)
		SpectatorView.Watch(subject, target.UserId)
	end
	return target
end

-- True when the watched body is gone: checked every frame, so a target's death, departure or stream-out moves on
-- at once instead of waiting for the next refresh.
local function lost(): boolean
	local subject = workspace.CurrentCamera.CameraSubject
	return not (
		subject
		and subject:IsA("Humanoid")
		and subject.Health > 0
		and subject.RootPart ~= nil
		and subject:IsDescendantOf(workspace)
	)
end

local function onSwitch(action: string, state: Enum.UserInputState): Enum.ContextActionResult
	if state == Enum.UserInputState.Begin then
		switch(if action == NEXT then 1 else -1)
	end
	return Enum.ContextActionResult.Sink
end

local function setSpectating(on: boolean)
	if on == spectating then
		return
	end
	spectating = on
	if on then
		-- High priority: while spectating, E switches agents rather than reaching any prompt (the dead cannot act).
		local priority = Enum.ContextActionPriority.High.Value
		ContextActionService:BindActionAtPriority(
			PREV,
			onSwitch,
			false,
			priority,
			Enum.KeyCode.Q,
			Enum.KeyCode.ButtonL1
		)
		ContextActionService:BindActionAtPriority(
			NEXT,
			onSwitch,
			false,
			priority,
			Enum.KeyCode.E,
			Enum.KeyCode.ButtonR1
		)
		return
	end
	ContextActionService:UnbindAction(PREV)
	ContextActionService:UnbindAction(NEXT)
	targetId = nil
end

local function render()
	local now = os.clock()
	local phase = workspace:GetAttribute("Phase")
	local agent = player:GetAttribute("Agent")
	if phase ~= lastPhase then
		lastPhase = phase
		if phase == "Results" then
			resultsAt = now
		elseif phase == "Expedition" then
			deployedAt = now
		end
	end
	if agent ~= lastAgent then
		lastAgent = agent
		if agent == "Dead" then
			deadAt = now
		end
	end
	local watching = Spectate.Active(phase, agent)
	setSpectating(watching)
	-- Not spectating: the own living body. Sound is heard from the camera, so a spectator entering Results stays at
	-- the last view while it fades out instead of cutting back to the own corpse (seen in #047). A characterless
	-- player also keeps the last subject (nil is ignored), behind the blackout, until the next spawn.
	local own = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if own and own.Health > 0 and not watching then
		look(own)
		SpectatorView.Release()
	end
	local inResults = phase == "Results"
	AudioBus.Isolate(inResults)
	local lift = workspace:GetAttribute("Lift")
	setLiftLights(phase == "Expedition" and (lift == "Departing" or lift == "Moving"))
	local ends = workspace:GetAttribute("PhaseEndsAt")
	local remaining = if type(ends) == "number"
		then math.max(0, math.ceil(ends - workspace:GetServerTimeNow()))
		else nil
	local epoch = workspace:GetAttribute("Expedition")
	local serial = Debrief.Serial(if type(epoch) == "number" then epoch else 0)

	local heading, detailText, subText, bannerText, bannerColor, hintText = nil, "", "", nil, STENCIL, nil
	local hintColor, observing = STENCIL, false
	local shown = 0 -- dossier lines revealed
	local hasDossier = syncDossier() -- also removes the dossier as soon as the reset clears the record
	if inResults then
		local elapsed = now - resultsAt - FADE
		if hasDossier then
			if elapsed >= 0 then
				shown = math.floor(elapsed / LINE_STEP) + 1
				local nextLine = dossierLines[#dossierLines] :: TextLabel
				nextLine.Text = if remaining then `NEXT EXPEDITION IN {remaining}` else "NEXT EXPEDITION PENDING"
			end
		elseif elapsed >= 0 then -- no readable record: the outcome alone
			heading = if workspace:GetAttribute("Outcome") == "Success"
				then "EXTRACTION COMPLETE"
				else "EXPEDITION FAILED"
			detailText = if remaining then `NEXT EXPEDITION IN {remaining}` else ""
		end
	elseif agent == "Dead" and phase == "Expedition" and now - deadAt < SIGNAL_CUT then
		heading, detailText = "SIGNAL LOST", "AGENT VITAL SIGNS ABSENT"
	elseif agent == "Alive" then
		if phase == "Preparing" then
			bannerText = `EXPEDITION {serial} — STAND BY FOR DEPLOYMENT`
		else
			local travel = liftLine() or gateLine()
			if travel then
				bannerText, bannerColor = travel, AMBER
			elseif now - deployedAt < STAMP_TIME then
				bannerText = `EXPEDITION {serial} — AGENTS DEPLOYED`
			end
		end
	elseif watching then
		local target = follow(0)
		local status = if agent == "Dead" then "SIGNAL LOST" else "AWAITING NEXT EXPEDITION"
		if target then
			observing = true
			bannerText = `{status} — OBSERVING {string.upper(target.DisplayName)}`
			if agent == "Dead" then
				bannerText ..= `\n{returnLine()}`
			end
			if lift == "Departing" then -- the countdown only, as the lift shows it
				hintText, hintColor = `LIFT DEPARTING IN {secondsTo("LiftEndsAt")}`, AMBER
			else
				hintText = HINTS[UserInputService.PreferredInput] or "Q / E — SWITCH AGENT"
			end
		else
			heading, detailText = status, if agent == "Dead" then returnLine() else "NO AGENT SIGNAL"
		end
	elseif agent == "Returning" then
		heading, detailText = "SIGNAL REACQUIRED", "RETURNING TO THE LAST CHECKPOINT"
	elseif agent == "Pending" then
		heading = `EXPEDITION {serial}`
		detailText = `PREPARING — AGENTS ASSIGNED {assigned()} / {Round.MaxAgents}`
		subText = if remaining then `DEPLOYMENT T-{remaining}` else ""
	else
		heading = "AWAITING NEXT EXPEDITION"
		subText = if phase == "Preparing" then `EXPEDITION {serial} — ROSTER CLOSED` else ""
	end

	-- Results fades to black; every other blackout is opaque at once; anything else lifts the cover gently.
	if inResults then
		setCover(0, FADE)
	elseif heading then
		setCover(0, 0)
	else
		setCover(1, REVEAL)
	end
	card.Visible = heading ~= nil
	title.Text = heading or ""
	detail.Text = detailText
	detail.Visible = detailText ~= ""
	sub.Text = subText
	sub.Visible = subText ~= ""
	for index, item in dossierLines do
		item.Visible = index <= shown
	end
	if dossier then
		dossier.Visible = inResults and shown > 0
	end
	revealing = inResults and shown < #dossierLines
	banner.Visible = bannerText ~= nil
	banner.Text = bannerText or ""
	banner.TextColor3 = bannerColor
	hint.Visible = hintText ~= nil
	hint.Text = hintText or ""
	hint.TextColor3 = hintColor
	switches.Visible = observing and UserInputService.PreferredInput == Enum.PreferredInput.Touch
end

switch = function(step: number)
	if spectating then
		follow(step)
		render()
	end
end

-- SetCore fails until the core scripts register it; retry a bounded number of times.
local function disableReset()
	for _ = 1, 20 do
		if pcall(StarterGui.SetCore, StarterGui, "ResetButtonCallback", false) then
			return
		end
		task.wait(0.5)
	end
	warn("[Round] could not disable the reset-character button")
end

function RoundController.Start()
	build()
	task.spawn(disableReset)
	task.spawn(SpectatorView.Start)
	for _, name in
		{
			"Phase",
			"PhaseEndsAt",
			"Expedition",
			"Outcome",
			"Results",
			"Lift",
			"LiftEndsAt",
			"Gate",
			"GateReason",
			"GateMissing",
			"Returns",
			"ReturnAt",
		}
	do
		workspace:GetAttributeChangedSignal(name):Connect(render)
	end
	player:GetAttributeChangedSignal("Agent"):Connect(render)
	player:GetAttributeChangedSignal("LiftRefusalAt"):Connect(render)
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(render)
	RunService.Heartbeat:Connect(function()
		if revealing or (spectating and targetId and lost()) then
			render()
		end
	end)
	render()
	while true do
		task.wait(REFRESH)
		render()
	end
end

return RoundController
