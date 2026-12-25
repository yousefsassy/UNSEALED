--!strict
-- The horror test's disposable objective and its log (M8-C1a.8). Exists only while Config/NightTest is on and the Mourner
-- is there; otherwise nothing in the world or on screen differs. Rules: src/server/NightTest. Words, places, the order of
-- the runs: Config/NightTest. Guide: docs/m8_c1a/HORROR_TEST.md. Everything goes again after the gate.
-- Nine plates to look at and the board in the gatehouse are built at start; prompts are answered here (reach, line of
-- sight, rate, somebody who may act). A look takes 2 s in light and 6 s in the dark, for whoever holds the prompt.
-- Replicated: Workspace NightTest = JSON { notes, answer }; NoticesHidden (Notice, JournalController).
-- The log says what happened, never whether it was frightening: lines "[Night] {json}" in the output. Players are P1, P2
-- in the order they came, never by name.
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local Config = require(ReplicatedStorage.Shared.Config.NightTest)
local Mourner = require(ReplicatedStorage.Shared.Config.Mourner)
local NightTest = require(script.Parent.Parent.NightTest)
local RateLimit = require(script.Parent.Parent.RateLimit)
local RoundState = require(script.Parent.Parent.RoundState)
local CharacterService = require(script.Parent.CharacterService)
local HouseService = require(script.Parent.HouseService)
local InteractionService = require(script.Parent.InteractionService)
local MournerService = require(script.Parent.MournerService)

local NightTestService = {}

local on = false
local state: NightTest.State
local run = 0
local began = 0
local overAt: number? = nil
local answer: string? = nil
local limit = RateLimit.new(Config.Rate.Burst, Config.Rate.PerSecond)
local looks: { { prompt: ProximityPrompt, at: Vector3 } } = {}
local signs: { LayerCollector } = {} -- the graybox's own signs that testers may read in some runs
local names: { [Player]: string } = {}
local seen: { [Player]: { [string]: any } } = {}
local track: { any }, trackFrom = {}, 0

local function named(player: Player): string
	if not names[player] then
		local n = 0
		for _ in names do
			n += 1
		end
		names[player] = `P{n + 1}`
	end
	return names[player]
end

-- The same for an account name in her log, of somebody who has just left too.
local function nameless(account: string): string
	local player = Players:FindFirstChild(account)
	if player then
		return named(player :: Player)
	end
	for gone, label in names do
		if gone.Name == account then
			return label
		end
	end
	return "P?"
end

local function log(entry: any)
	entry.t = math.round((os.clock() - began) * 100) / 100
	entry.run = run
	print(`[Night] {HttpService:JSONEncode(entry)}`)
end

-- Where everybody was. Never across two runs: its seconds count from the beginning of one.
local function writeTrack()
	if #track > 0 then
		log({ what = "track", from = trackFrom, every = Config.Log.Track, at = track })
		track = {}
	end
end

local function publish()
	workspace:SetAttribute("NightTest", HttpService:JSONEncode({ notes = state.notes, answer = answer }))
end

-- Where the line from a point meets the wall.
local function plate(name: string, from: Vector3, way: Vector3, size: Vector2, words: string, parent: Instance): Part
	local rays = RaycastParams.new()
	rays.FilterType = Enum.RaycastFilterType.Include
	rays.FilterDescendantsInstances = { workspace.M8Blockout }
	local hit = workspace:Raycast(from, way * 40, rays)
	assert(hit, `NightTestService: no wall for {name}`)
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery = true, false, false, false
	part.Size = Vector3.new(size.X, size.Y, 0.15)
	part.CFrame = CFrame.lookAlong(hit.Position + hit.Normal * 0.1, hit.Normal)
	part.Color, part.Material = Color3.fromRGB(196, 190, 172), Enum.Material.SmoothPlastic
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Front
	gui.SizingMode, gui.PixelsPerStud = Enum.SurfaceGuiSizingMode.PixelsPerStud, 60
	local text = Instance.new("TextLabel")
	text.Size, text.BackgroundTransparency = UDim2.fromScale(1, 1), 1
	text.Font, text.TextScaled, text.TextColor3 = Enum.Font.GothamBold, true, Color3.fromRGB(30, 28, 24)
	text.Text = words
	text.Parent = gui
	gui.Parent = part
	part.Parent = parent
	return part
end

local function prompt(part: Part, action: string, object: string, hold: number, done: (Player) -> ())
	local point = Instance.new("Attachment")
	point.Position = Vector3.new(0, 0, -0.6)
	point.Parent = part
	local new = Instance.new("ProximityPrompt")
	new.ActionText, new.ObjectText, new.HoldDuration = action, object, hold
	new.MaxActivationDistance, new.RequiresLineOfSight = Config.Reach, false -- checked here
	new.KeyboardKeyCode, new.GamepadKeyCode = Enum.KeyCode.E, Enum.KeyCode.ButtonX
	new.Parent = point
	new.Triggered:Connect(function(player: Player)
		if overAt == nil and limit:Allow(player) and InteractionService.CanReach(player, part, Config.Slack) then
			done(player)
		end
	end)
	return new
end

local function build(parent: Instance)
	for i, way in Config.Ways do
		for j, place in way.Places do
			local part = plate(place.Name, place.From, place.Way, Vector2.new(3, 1.2), place.Name, parent)
			local look = prompt(part, "LOOK", place.Name, Config.Look.Dark, function(player: Player)
				local line = NightTest.Look(state, i, j)
				if line then
					publish()
				end
				log({ what = "look", player = named(player), way = i, place = place.Name, new = line ~= nil })
			end)
			table.insert(looks, { prompt = look, at = part.Position })
		end
		local side = Vector3.new(0, 0, (i - 2) * Config.Board.Apart)
		local from = Config.Board.From + side
		local part = plate("Report", from, Config.Board.Way, Vector2.new(3.6, 1.6), way.Name, parent)
		prompt(part, "REPORT", way.Name, Config.Report, function(player: Player)
			local report = NightTest.Report(state, i)
			answer = if report.right then Config.Right else Config.Wrong
			overAt = os.clock() + Config.EndTime
			publish()
			log({
				what = "report",
				player = named(player),
				way = i,
				right = report.right,
				settled = report.settled,
				known = report.known,
				guess = report.guess,
			})
		end)
	end
	local words = table.concat(Config.Sheet, "\n\n")
	plate("Sheet", Config.SheetAt.From, Config.SheetAt.Way, Vector2.new(4.5, 5), words, parent)
end

-- A lamp beside it, or anybody's flashlight close by.
local function lit(at: Vector3): boolean
	for _, lamp in HouseService.Lamps() do
		local light = lamp.light :: PointLight
		local from = (light.Parent :: BasePart).Position
		if light.Enabled and light.Brightness >= Mourner.Sight.LampLeast then
			if (from - at).Magnitude <= light.Range * Mourner.Sight.LampShare then
				return true
			end
		end
	end
	for _, player in Players:GetPlayers() do
		local character, _, root = CharacterService.GetAlive(player)
		if character and root and character:GetAttribute("Flashlight") == true then
			if (root.Position - at).Magnitude <= Config.Look.Near then
				return true
			end
		end
	end
	return false
end

-- What players do, as far as the server knows it: only changes are written.
local function watch()
	for player in seen do
		if player.Parent ~= Players then
			log({ what = "left", player = named(player) })
			seen[player] = nil
		end
	end
	for _, player in Players:GetPlayers() do
		local character = player.Character
		local now: { [string]: any } = {
			agent = player:GetAttribute("Agent") or "none",
			closet = player:GetAttribute("Closet") or "none",
			stance = character and character:GetAttribute("Stance") or "none",
			light = character ~= nil and character:GetAttribute("Flashlight") == true,
		}
		local before = seen[player] or {}
		for key, value in now do
			if before[key] ~= value then
				log({ what = key, player = named(player), value = value })
			end
		end
		seen[player] = now
	end
end

local function spot(at: Vector3): { number }
	return { math.round(at.X), math.round(at.Y), math.round(at.Z) }
end

local function follow()
	local world: any = { door = "", photograph = "", phase = "" }
	local nextTrack = 0
	while true do
		task.wait(Config.Log.Poll)
		watch()
		local night = HouseService.Night() :: any
		local now: any = {
			door = HouseService.DoorState(),
			photograph = night.Things.Photograph:GetAttribute("State"),
			phase = RoundState.Phase(),
		}
		for key, value in now do
			if world[key] ~= value then
				log({ what = key, value = value })
			end
		end
		world = now
		for _, look in looks do
			look.prompt.HoldDuration = if lit(look.at) then Config.Look.Lit else Config.Look.Dark
		end
		if os.clock() >= nextTrack and now.phase == "Expedition" then
			nextTrack = os.clock() + Config.Log.Track
			local line: any = {}
			for _, player in Players:GetPlayers() do
				local _, _, root = CharacterService.GetAlive(player)
				if root then
					line[named(player)] = spot(root.Position)
				end
			end
			local her = workspace:FindFirstChild("Mourner") :: Model?
			if her and her.PrimaryPart then
				line.her = spot(her.PrimaryPart.Position)
			end
			if #track == 0 then
				trackFrom = math.round(os.clock() - began)
			end
			table.insert(track, line)
			if #track >= Config.Log.Lines then
				writeTrack()
			end
		end
	end
end

-- RoundService, a new expedition, before MournerService.Reset: the next kind of run.
function NightTestService.Reset(seed: number)
	if not on then
		return
	end
	if run > 0 then
		writeTrack()
		log({ what = "end", reported = overAt ~= nil })
	end
	run += 1
	local first = if RunService:IsStudio() then ServerStorage:GetAttribute("NightRun") else nil
	local kind = Config.Runs[(run - 1 + (if type(first) == "number" then first - 1 else 0)) % #Config.Runs + 1];
	(Mourner :: any).SilentErrands = kind.Errands
	workspace:SetAttribute("NoticesHidden", if kind.Notices then nil else true)
	for _, sign in signs do
		sign.Enabled = kind.Notices
	end
	state = NightTest.New(seed)
	overAt, answer = nil, nil
	table.clear(seen)
	publish()
	began = os.clock()
	log({ what = "run", good = state.good, notices = kind.Notices, errands = kind.Errands, seed = seed })
end

-- RoundService: the team has reported and has read the answer.
function NightTestService.Over(): boolean
	return overAt ~= nil and os.clock() >= overAt
end

function NightTestService.Init()
	local override = if RunService:IsStudio() then ServerStorage:GetAttribute("NightTest") else nil
	if not (if type(override) == "boolean" then override else Config.Enabled) or not HouseService.Night() then
		return
	end
	on = true
	local dark = if RunService:IsStudio() then Config.Dark[ServerStorage:GetAttribute("NightDark")] else nil
	if dark then
		Lighting.Ambient, Lighting.OutdoorAmbient, Lighting.ExposureCompensation =
			dark.Ambient, dark.Ambient, dark.Exposure
	end
	local folder = Instance.new("Folder")
	folder.Name = "M8NightTest"
	build(folder)
	folder.Parent = workspace
	-- Notes to ourselves in the graybox: some give the story away, all of them the game.
	for _, sign in workspace:GetDescendants() do
		if sign:IsA("BillboardGui") then
			local part = sign:FindFirstAncestorWhichIsA("BasePart")
			local name = if part then part.Name else ""
			if name == "Closet" or name == "Name" then
				table.insert(signs, sign)
			else
				sign.Enabled = false
			end
		end
	end
	-- The chapter's own prompts are hidden (plan R6, R7: no story, names, melody or puzzle). Only the gear stays.
	local chapter = workspace:WaitForChild("M8Chapter")
	for _, item in chapter:GetDescendants() do
		if item:IsA("ProximityPrompt") and not item:IsDescendantOf(chapter.Gear) then
			item.MaxActivationDistance = 0 -- Enabled belongs to the services that own them
		end
	end
	MournerService.Noted = function(entry: any)
		local copy = table.clone(entry)
		for key, value in entry do
			if typeof(value) == "Vector3" then
				copy[key] = spot(value)
			end
		end
		for _, key in { "player", "target" } do
			if type(copy[key]) == "string" then
				copy[key] = nameless(copy[key])
			end
		end
		copy.her = true
		log(copy)
	end
	Players.PlayerRemoving:Connect(function(player: Player)
		limit:Forget(player)
	end)
end

function NightTestService.Start()
	if on then
		follow()
	end
end

return NightTestService
