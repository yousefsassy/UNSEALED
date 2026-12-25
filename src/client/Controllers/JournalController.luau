--!strict
-- The objective line and the shared journal, drawn only from the replicated chapter state (rules: Shared/Objective, words:
-- Config/Journal). Everyone sees the same journal, also the dead, late joiners and whoever comes back.
--   Objective line: the first open lead, how many more there are, and a hint after the team made no progress for a while.
--     Where the viewer is counts, so separated players each read what is true for them. The place is the camera's, which
--     is the watched agent's while spectating.
--   Journal (J, gamepad Select, or a tap on the objective line): every open lead, then what the team knows.
-- The journal closes for the terminal, the wiring panel and the results; it never pauses the game.
local ContextActionService = game:GetService("ContextActionService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local ChapterState = require(script.Parent.Parent:WaitForChild("ChapterState"))
local Chapter = require(ReplicatedStorage.Shared.Config.Chapter)
local Journal = require(ReplicatedStorage.Shared.Config.Journal)
local NightTest = require(ReplicatedStorage.Shared.Config.NightTest) -- horror test
local Objective = require(ReplicatedStorage.Shared.Objective)
local Zones = require(ReplicatedStorage.Shared.Zones)

local player = Players.LocalPlayer

-- VISUAL_DIRECTION palette: shadow plate, dark sheet, stencil grey, sodium amber.
local SHADOW = Color3.fromHex("07090B")
local SHEET = Color3.fromHex("0D1114")
local STENCIL = Color3.fromHex("B8C0C6")
local AMBER = Color3.fromHex("E8A64A")
local MONO = Font.new("rbxasset://fonts/families/RobotoMono.json")
local MONO_BOLD = Font.new("rbxasset://fonts/families/RobotoMono.json", Enum.FontWeight.Bold)
local REFRESH = 0.5 -- seconds: the viewer's place and the stall change without an event

local JournalController = {}

local gui: ScreenGui
local line: TextButton
local head: TextLabel
local goal: TextLabel
local hint: TextLabel
local sheet: Frame
local pages: ScrollingFrame
local close: TextButton
local case: Instance
local road: BasePart
local drawn: string? = nil -- what the open journal shows

local function text(parent: Instance, name: string, order: number, size: number, color: Color3, font: Font): TextLabel
	local label = Instance.new("TextLabel")
	label.Name = name
	label.LayoutOrder = order
	label.Size = UDim2.fromScale(1, 0)
	label.AutomaticSize = Enum.AutomaticSize.Y
	label.BackgroundTransparency = 1
	label.FontFace = font
	label.TextSize = size
	label.TextColor3 = color
	label.TextWrapped = true
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Parent = parent
	return label
end

local function pad(parent: Instance, x: number, y: number)
	local padding = Instance.new("UIPadding")
	padding.PaddingLeft, padding.PaddingRight = UDim.new(0, x), UDim.new(0, x)
	padding.PaddingTop, padding.PaddingBottom = UDim.new(0, y), UDim.new(0, y)
	padding.Parent = parent
end

local function list(parent: Instance, gap: number)
	local layout = Instance.new("UIListLayout")
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, gap)
	layout.Parent = parent
end

local function limit(parent: Instance, x: number, y: number)
	local size = Instance.new("UISizeConstraint")
	size.MaxSize = Vector2.new(x, y)
	size.Parent = parent
end

-- Horror test: its own objective and notes instead of the chapter's, for as long as Workspace NightTest is there.
local function nightTest(): { notes: { string }, answer: string? }?
	local json = workspace:GetAttribute("NightTest")
	return if type(json) == "string" then HttpService:JSONDecode(json) else nil
end

local function leads(): { Objective.Lead }
	local test = nightTest()
	if test then
		return { { Goal = test.answer or NightTest.Goal, Hint = NightTest.Hint } }
	end
	local state = ChapterState()
	local eye = workspace.CurrentCamera.CFrame.Position
	local offset = road.CFrame:PointToObjectSpace(eye)
	return Objective.Leads({
		facts = state.facts,
		escape = state.escape,
		outside = math.abs(offset.X) <= road.Size.X / 2 and math.abs(offset.Z) <= road.Size.Z / 2,
		underground = Zones.Underground(eye),
		case = case:GetAttribute("State"),
	})
end

local function stalled(): boolean
	return workspace:GetServerTimeNow() - ChapterState().since >= Journal.StallTime
end

local function draw(open: { Objective.Lead }, hints: boolean)
	local test = nightTest()
	local facts = if test then {} else ChapterState().facts
	local clues = ChapterState().clues
	local rows: { { any } } = { { "WHAT WE COULD DO", 13, STENCIL, MONO } }
	for _, words in if test then NightTest.Sheet else {} do
		table.insert(rows, { words, 14, STENCIL, MONO })
	end
	for _, lead in open do
		table.insert(rows, { lead.Goal, 16, AMBER, MONO_BOLD })
		if hints then
			table.insert(rows, { lead.Hint, 14, STENCIL, MONO })
		end
	end
	table.insert(rows, { "WHAT WE KNOW", 13, STENCIL, MONO })
	for _, entry in Journal.Entries do
		if facts[entry[1]] then
			table.insert(rows, { Chapter.Facts[entry[1]].Label, 15, STENCIL, MONO_BOLD })
			table.insert(rows, { entry[2], 14, STENCIL, MONO })
			if clues[entry[1]] then
				table.insert(rows, { clues[entry[1]], 15, AMBER, MONO_BOLD })
			end
		end
	end
	for _, note in if test then test.notes else {} do
		table.insert(rows, { note, 15, STENCIL, MONO_BOLD })
	end
	if next(facts) == nil and not (test and #test.notes > 0) then
		table.insert(rows, { "Nothing yet.", 14, STENCIL, MONO })
	end
	local parts = {}
	for _, row in rows do
		table.insert(parts, row[1])
	end
	local content = table.concat(parts, "\n")
	if content == drawn then
		return
	end
	drawn = content
	for _, item in pages:GetChildren() do
		if item:IsA("TextLabel") then
			item:Destroy()
		end
	end
	for order, row in rows do
		text(pages, "Row", order, row[2], row[3], row[4]).Text = row[1]
	end
end

local function key(): string
	local input = UserInputService.PreferredInput
	return if input == Enum.PreferredInput.Touch
		then "TAP FOR THE JOURNAL"
		elseif input == Enum.PreferredInput.Gamepad then "SELECT: JOURNAL"
		else "J: JOURNAL"
end

local function onTouch(): boolean
	return UserInputService.PreferredInput == Enum.PreferredInput.Touch
end

-- Left edge, half way up: clear of the chat, the banner, the carry lines. A phone is too low for that (measured at 667 x
-- 375): there it stands on the evidence row and grows upwards.
local function place()
	local touch = onTouch()
	line.AnchorPoint = Vector2.new(0, if touch then 1 else 0.5)
	line.Position = if touch then UDim2.new(0, 16, 1, -122) else UDim2.new(0, 16, 0.5, 0)
end

local function setOpen(on: boolean)
	sheet.Visible = on
	drawn = nil
end

local function refresh()
	local playing = workspace:GetAttribute("Phase") == "Expedition"
	local agent = player:GetAttribute("Agent")
	-- Returning: a blackout. A phone has no room beside a panel, and the line would catch its taps.
	line.Visible = playing and agent ~= "Returning" and not (onTouch() and player:GetAttribute("OpenPanel"))
	local test = nightTest()
	if workspace:GetAttribute("NoticesHidden") and not (test and test.answer) then
		line.Visible = false
	end
	if sheet.Visible and (not playing or player:GetAttribute("OpenPanel")) then
		setOpen(false)
	end
	if not playing then
		return
	end
	local open, hints = leads(), stalled()
	local first = open[1]
	if not first then
		line.Visible = false
		return
	end
	head.Text = if #open > 1 then `OBJECTIVE, {#open - 1} MORE  ({key()})` else `OBJECTIVE  ({key()})`
	goal.Text = first.Goal
	hint.Text = first.Hint
	hint.Visible = hints
	if sheet.Visible then
		draw(open, hints)
	end
end

local function toggle()
	if workspace:GetAttribute("Phase") == "Expedition" and not player:GetAttribute("OpenPanel") then
		setOpen(not sheet.Visible)
		refresh()
	end
end

local function build()
	gui = Instance.new("ScreenGui")
	gui.Name = "JournalUI"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 4 -- under the wiring panel and the round's blackouts

	line = Instance.new("TextButton")
	line.Name = "Objective"
	line.Size = UDim2.new(0.4, 0, 0, 44) -- 44 px: a comfortable touch target
	line.AutomaticSize = Enum.AutomaticSize.Y
	line.AutoButtonColor = false
	line.BackgroundColor3 = SHADOW
	line.BackgroundTransparency = 0.45
	line.BorderSizePixel = 0
	line.Text = ""
	line.Visible = false
	line.Parent = gui
	limit(line, 340, math.huge)
	pad(line, 10, 8)
	list(line, 3)
	head = text(line, "Head", 1, 12, STENCIL, MONO)
	goal = text(line, "Goal", 2, 16, STENCIL, MONO_BOLD)
	hint = text(line, "Hint", 3, 14, AMBER, MONO)
	line.Activated:Connect(toggle)

	sheet = Instance.new("Frame")
	sheet.Name = "Journal"
	sheet.AnchorPoint = Vector2.new(0.5, 0.5)
	sheet.Position = UDim2.fromScale(0.5, 0.5)
	sheet.Size = UDim2.fromScale(0.9, 0.84)
	sheet.BackgroundColor3 = SHEET
	sheet.BackgroundTransparency = 0.04
	sheet.BorderSizePixel = 0
	sheet.Visible = false
	sheet.Parent = gui
	limit(sheet, 620, 560)
	local stroke = Instance.new("UIStroke")
	stroke.Color = STENCIL
	stroke.Transparency = 0.8
	stroke.Parent = sheet
	pad(sheet, 20, 16)
	local title = text(sheet, "Title", 1, 18, STENCIL, MONO_BOLD)
	title.Text = "FIELD JOURNAL"
	pages = Instance.new("ScrollingFrame")
	pages.Name = "Pages"
	pages.Position = UDim2.fromOffset(0, 32)
	pages.Size = UDim2.new(1, 0, 1, -88)
	pages.CanvasSize = UDim2.new()
	pages.AutomaticCanvasSize = Enum.AutomaticSize.Y
	pages.ScrollingDirection = Enum.ScrollingDirection.Y
	pages.ScrollBarThickness = 6
	pages.ScrollBarImageColor3 = STENCIL
	pages.BackgroundTransparency = 1
	pages.BorderSizePixel = 0
	pages.Parent = sheet
	list(pages, 7)
	local gutter = Instance.new("UIPadding")
	gutter.PaddingRight = UDim.new(0, 14)
	gutter.Parent = pages
	close = Instance.new("TextButton")
	close.Name = "Close"
	close.AnchorPoint = Vector2.new(0, 1)
	close.Position = UDim2.fromScale(0, 1)
	close.Size = UDim2.new(1, 0, 0, 44)
	close.BackgroundColor3 = SHADOW
	close.FontFace = MONO_BOLD
	close.TextSize = 16
	close.TextColor3 = STENCIL
	close.Text = "CLOSE"
	close.Modal = true -- frees the mouse in first person while the journal is open
	close.Parent = sheet
	close.Activated:Connect(function()
		setOpen(false)
	end)
	gui.Parent = player:WaitForChild("PlayerGui")
end

function JournalController.Start()
	local chapter = workspace:WaitForChild("M8Chapter")
	case = chapter:WaitForChild("Evidence"):WaitForChild("Case")
	road = chapter:WaitForChild("Exit") :: BasePart
	build()
	place()
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(place)
	ContextActionService:BindAction("UnsealedJournal", function(_, state: Enum.UserInputState)
		if state == Enum.UserInputState.Begin then
			toggle()
		end
		return Enum.ContextActionResult.Sink
	end, false, Enum.KeyCode.J, Enum.KeyCode.ButtonSelect)
	for _, name in { "Chapter", "Clues", "Phase", "NightTest" } do
		workspace:GetAttributeChangedSignal(name):Connect(refresh)
	end
	case:GetAttributeChangedSignal("State"):Connect(refresh)
	player:GetAttributeChangedSignal("OpenPanel"):Connect(refresh)
	while true do
		refresh()
		task.wait(REFRESH)
	end
end

return JournalController
