--!strict
-- What a player sees and reads of the Mourner (M8-C1a). Two layers that never mix (docs/M8_C1A_PLAN_088.md R2):
--   atmosphere, for everyone above ground: a quiet sign that she hums near, far, or not at all (Workspace Mourner). It is
--     no all-clear: humming only means that she hunts nobody now.
--   personal, from the MournerCue remote to one player: she turns to you, reaches for you, looks into your closet, has
--     found you. A caption and a darkening at the screen edges, on the same two switches as the Listener's (K and V).
-- A cue is answered once (CueShown), after a frame with it has been drawn. That tells the server when this client showed
-- it, not that anybody looked.
-- Her head turns here, from the model's Gaze and Tilt.
-- What she is heard to do (C1a step 2; temporary sounds, Config/DuetAudio), only above ground:
--   the hum: no tune, says the same as the sign; steps, by the way she has gone and what lies under her.
--   the motif (the model's Motif): her notes of the tune at the piano's own pitches, a missing one left empty in time. Its
--     caption draws the four places. It never sounds together with the hum, and never means the same: until its caption
--     has gone, hum and sign are still. No Motif, or she is out of this world: it breaks off.
--   her words (the model's Line, Config/MournerVoice), with a caption: from where she stands, but to the player she has
--     just caught from everywhere, to the end, wherever the camera goes. Hum and sign wait for them as for the motif.
-- Studio only: BindableFunction ReplicatedStorage.MournerInspect, with the drawn time of every cue and of the death;
-- Player attribute TestAnswer makes this client answer late or never.
local ContentProvider = game:GetService("ContentProvider")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local AudioBus = require(script.Parent.Parent:WaitForChild("AudioBus"))
local ListenerCueTwin = require(script.Parent.Parent:WaitForChild("ListenerCueTwin"))
local Takes = require(script.Parent.Parent:WaitForChild("Takes"))
local Audio = require(ReplicatedStorage.Shared.Config.DuetAudio) :: any
local Melody = require(ReplicatedStorage.Shared.Config.Melody)
local Lines = require(ReplicatedStorage.Shared.Config.MournerVoice)
local Mourner = require(ReplicatedStorage.Shared.Config.Mourner)
local Zones = require(ReplicatedStorage.Shared.Zones)

local DARK = Color3.fromHex("07090B")
local FADED = Color3.fromHex("8A9298")
-- How dark the edges get (1: not at all) and how quickly.
local EDGE: { [string]: { to: number, time: number } } = {
	Warning = { to = 0.45, time = 0.6 },
	Look = { to = 0.45, time = 0.4 },
	Windup = { to = 0.05, time = 0.5 },
	Final = { to = 0.05, time = 0.5 },
}
local CAPTION: { [string]: string } = {
	Warning = "SHE TURNS TOWARD YOU",
	Windup = "SHE REACHES FOR YOU",
	Final = "SHE HAS FOUND YOU. GET OUT OF HER SIGHT",
	Wide = "SHE PULLS IT WIDE OPEN. GET OUT",
	Look = "SHE BENDS DOWN TO LOOK IN", -- from where, only she shows: the player has to watch her (#089)
}

-- How far she is heard, in studs. Not in the Creature group: that one falls silent above ground, for the Listener's sake.
local HUM, TUNE, STEPS = { Min = 6, Max = 70 }, { Min = 10, Max = 100 }, { Min = 5, Max = 55 }
local BREATH = 0.8 -- seconds between two breaths of the hum
local STRIDE = { Least = 3.2, PerSpeed = 0.12 } -- studs; she takes longer steps when she hurries
local MOTIF_STAYS = 2.5 -- seconds the caption stays after the last note

local player = Players.LocalPlayer

local MournerController = {}

local caption: TextLabel
local sign: TextLabel
local edges: { Frame }
local shown: string? = nil -- the cue on screen
local warned = false -- the warning still holds beneath a shorter cue
local yaw, pitch = 0, 0
local tune: TextLabel
local singing = 0 -- a newer tune ends the older one
local sings = false -- until its caption has gone
local voice: Sound? = nil
local says: TextLabel
local speaking = 0 -- a newer line ends the older one
local speaks = false
local line: Sound? = nil
local mineUntil = 0 -- the end of the catch that was this player's own
local hum: Sound? = nil
local nextHum, breaths = 0, 0
local lastAt: Vector3? = nil
local gone, steps = 0, 0
local record: { any } = {} -- Studio only

local function closetModel(): Instance?
	local name = player:GetAttribute("Closet")
	local night = workspace:FindFirstChild("M8Night")
	local closets = night and night:FindFirstChild("Closets")
	return if closets and type(name) == "string" then closets:FindFirstChild(name) else nil
end

local function render()
	local captions, visual = ListenerCueTwin.Switches()
	local kind = shown
	local words = kind and CAPTION[kind]
	local closet = closetModel()
	if kind == "Final" and closet and closet:GetAttribute("Wide") then
		words = CAPTION.Wide
	end
	caption.Visible = captions and words ~= nil
	caption.Text = words or ""
	local edge = if visual and kind then EDGE[kind] else nil
	local info = TweenInfo.new(if edge then edge.time else 0.4, Enum.EasingStyle.Linear)
	for _, band in edges do
		TweenService:Create(band, info, { BackgroundTransparency = if edge then edge.to else 1 }):Play()
	end
end

local function onCue(kind: string, id: number, sentAt: number, answer: RemoteEvent)
	if kind == "Clear" then
		warned, shown = false, nil
	elseif kind == "Struck" then
		shown = if warned then "Warning" else nil
	else
		warned = warned or kind == "Warning"
		shown = kind
	end
	render()
	if id == 0 then
		return
	end
	RunService.PreRender:Wait() -- the frame that draws it begins
	RunService.PreRender:Wait() -- and is done
	if RunService:IsStudio() then
		table.insert(record, { kind = kind, id = id, sent = sentAt, drawn = workspace:GetServerTimeNow() })
		local fault = player:GetAttribute("TestAnswer") -- seconds this client answers late; below 0: never
		if type(fault) == "number" then
			if fault < 0 then
				return
			end
			task.wait(fault)
		end
	end
	answer:FireServer(id)
end

-- One voice: a note ends before the next one, and with the tune when that breaks off.
local function release()
	if voice then
		Takes.Stop(voice)
		voice = nil
	end
end

local function hush()
	singing += 1
	sings, tune.Visible = false, false
	release()
end

-- What she hums of the tune, note by note, and the four places as they fill.
local function sing(her: Model, value: any)
	if value == nil then
		hush()
		return
	end
	local fields = if type(value) == "string" then string.split(value, ";") else {}
	local root = her.PrimaryPart
	if not root or not fields[2] or workspace:GetServerTimeNow() - (tonumber(fields[1]) or 0) > 2 then
		return -- an old one, seen when her body comes into the world again
	end
	singing += 1
	sings = true
	local mine = singing
	local notes, places = string.split(fields[2], ","), {}
	for i = 1, #Melody.Answer do
		places[i] = "·"
	end
	for i, word in notes do
		local key = tonumber(word) or 0
		places[i] = if key == 0 then "–" else word
		local above = not Zones.Underground(workspace.CurrentCamera.CFrame.Position)
		tune.Text = `SHE HUMS   {table.concat(places, "  ")}`
		tune.Visible = above and (ListenerCueTwin.Switches())
		if above and key > 0 then
			local take = Audio.Voice[1]
			local speed = Melody.Hz * Melody.VoiceOctave * 2 ^ (Melody.Semitones[key] / 12) / take.Hz
			release()
			voice = Takes.Play(root, take, speed, 1, TUNE, AudioBus.Gameplay)
		end
		task.wait(Melody.NoteTime)
		if singing ~= mine then
			return
		end
	end
	task.wait(MOTIF_STAYS)
	if singing == mine then
		sings, tune.Visible = false, false
	end
end

-- What she says, and its caption part by part.
local function quiet()
	speaking += 1
	speaks, says.Visible = false, false
	if line then
		Takes.Stop(line, 0.08)
		line = nil
	end
end

local function speak(her: Model, value: any)
	if os.clock() < mineUntil then
		return
	end
	quiet()
	local fields = if type(value) == "string" then string.split(value, ";") else {}
	local said = Lines[fields[2] or ""]
	if not said or workspace:GetServerTimeNow() - (tonumber(fields[1]) or 0) > 2 then
		return
	end
	local mine = tonumber(fields[3]) == player.UserId
	local root = her.PrimaryPart
	if not mine and (not root or Zones.Underground(workspace.CurrentCamera.CFrame.Position)) then
		return
	end
	local began, turn = os.clock(), speaking
	speaks = true
	if mine then
		mineUntil = began + said.To
		line = Takes.Play(SoundService, said, 1, 1, nil, AudioBus.Gameplay)
	else
		line = Takes.Play(root :: BasePart, said, 1, 1, said.Reach, AudioBus.Gameplay)
	end
	for _, part in said.Words do
		task.wait(began + part.At - os.clock())
		if speaking ~= turn then
			return
		end
		says.Text = part.Text
		says.Visible = (ListenerCueTwin.Switches())
	end
	task.wait(began + said.To - os.clock())
	if speaking == turn then
		speaks, says.Visible, line = false, false, nil
	end
end

local function breathe(root: BasePart?, hums: boolean)
	local now = os.clock()
	if not (root and hums) then
		if hum then
			Takes.Stop(hum, 0.25)
			hum, nextHum = nil, 0
		end
	elseif now >= nextHum then
		local take = Audio.Hum[1]
		breaths += 1
		local speed = 2 ^ (take.Drift[breaths % #take.Drift + 1] / 12)
		hum = Takes.Play(root :: BasePart, take, speed, 1, HUM, AudioBus.Gameplay)
		nextHum = now + (take.To - take.From) / ((take.Speed or 1) * speed) + BREATH
	end
end

local ground = RaycastParams.new()
ground.FilterType = Enum.RaycastFilterType.Exclude

local function walk(root: BasePart?, dt: number)
	local at = root and root.Position
	if not root or not at or not lastAt or (at - lastAt).Magnitude > 6 then
		lastAt, gone = at, 0
		return
	end
	local moved = Vector3.new(at.X - lastAt.X, 0, at.Z - lastAt.Z).Magnitude
	lastAt = at
	gone += moved
	if gone < STRIDE.Least + STRIDE.PerSpeed * moved / math.max(dt, 1e-3) then
		return
	end
	gone = 0
	steps += 1
	ground.FilterDescendantsInstances = { root.Parent :: Instance }
	local floor = workspace:Raycast(at, Vector3.new(0, -8, 0), ground)
	local list = if floor and floor.Material == Enum.Material.Snow then Audio.StepSnow else Audio.StepFloor
	Takes.Play(root, list[steps % #list + 1], 0.94 + 0.12 * math.random(), 1, STEPS, AudioBus.Gameplay)
end

-- Between two looks the caption goes; the warning stays under it as long as she is after this player.
local function step(dt: number)
	local closet = closetModel()
	local phase = closet and closet:GetAttribute("Phase")
	if (shown == "Look" and phase ~= "Announced" and phase ~= "Look") or (shown == "Final" and phase ~= "Final") then
		shown = if warned then "Warning" else nil
		render()
	end

	local camera = workspace.CurrentCamera
	local state = workspace:GetAttribute("Mourner")
	local above = camera ~= nil and not Zones.Underground(camera.CFrame.Position)
	sign.Visible = above and state ~= nil
	local her = workspace:FindFirstChild("Mourner")
	local root = her and her:FindFirstChild("HumanoidRootPart")
	local heard = if above and root and root:IsA("BasePart") then root else nil
	if sings and not heard then
		hush()
	end
	if speaks and not heard and os.clock() >= mineUntil then
		quiet()
	end
	local hums = state == "Humming" and not sings and not speaks
	if above and hums then
		local near = root
			and root:IsA("BasePart")
			and (root.Position - camera.CFrame.Position).Magnitude <= Mourner.Near
		sign.Text = if near then "[HUMMING]  NEAR" else "[HUMMING]  FAR AWAY"
	else
		sign.Text = "NO HUMMING"
	end
	breathe(heard, hums)
	walk(heard, dt)

	local neck = root and root:FindFirstChild("Neck")
	if her and neck and neck:IsA("Motor6D") then
		local alpha = 1 - math.exp(-8 * dt)
		yaw += ((her:GetAttribute("Gaze") :: number? or 0) - yaw) * alpha
		pitch += ((her:GetAttribute("Tilt") :: number? or 0) - pitch) * alpha
		neck.Transform = CFrame.Angles(0, math.rad(yaw), 0) * CFrame.Angles(math.rad(pitch), 0, 0)
	end
end

-- Nobody stands on her: to a body in the air, or higher than her shoulders, she is not solid, until it is clear of her.
-- The server does the same (MournerService.shed), but this body moves on this screen: its answer comes after the landing.
local function shed(root: BasePart)
	local character = player.Character
	local body = character and character.PrimaryPart
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not body or not humanoid then
		return
	end
	local offset = body.Position - root.Position
	if humanoid.FloorMaterial == Enum.Material.Air or offset.Y > 4 then
		root.CanCollide = false
	elseif Vector3.new(offset.X, 0, offset.Z).Magnitude > 3 then
		root.CanCollide = true
	end
end

local function onCharacter(character: Model)
	shown, warned = nil, false
	render()
	local humanoid = character:WaitForChild("Humanoid", 10)
	if humanoid and humanoid:IsA("Humanoid") then
		humanoid.Died:Connect(function()
			shown, warned = nil, false
			render()
			if RunService:IsStudio() then
				table.insert(record, { kind = "Death", drawn = workspace:GetServerTimeNow() })
			end
		end)
	end
end

function MournerController.Start()
	local gui = Instance.new("ScreenGui")
	gui.Name = "MournerUI"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 5 -- as the Listener's twin: under the round's blackout and debrief
	edges = ListenerCueTwin.Edges(gui)
	for _, band in edges do
		band.BackgroundColor3 = DARK
	end
	caption = ListenerCueTwin.Label("Caption", gui, 20)
	caption.Position = UDim2.new(0.5, 0, 1, -184) -- the Listener's slot: the two are never on the same level
	caption.Size = UDim2.fromOffset(0, 36)
	sign = ListenerCueTwin.Label("Humming", gui, 14)
	sign.AnchorPoint = Vector2.new(1, 0)
	sign.Position = UDim2.new(1, -16, 0, 72)
	sign.Size = UDim2.fromOffset(0, 26)
	sign.TextColor3 = FADED
	tune = ListenerCueTwin.Label("Motif", gui, 22)
	tune.Position = UDim2.new(0.5, 0, 1, -232) -- above her warnings
	tune.Size = UDim2.fromOffset(0, 40)
	tune.Visible = false
	local over = Instance.new("ScreenGui")
	over.Name = "MournerWords"
	over.ResetOnSpawn = false
	over.IgnoreGuiInset = true
	over.DisplayOrder = 11 -- above the round's blackout (10): whoever she has just caught reads what she says
	says = ListenerCueTwin.Label("Words", over, 22)
	says.Position = tune.Position -- never both
	says.Size = UDim2.fromOffset(0, 40)
	says.Visible = false
	gui.Parent = player:WaitForChild("PlayerGui")
	over.Parent = gui.Parent
	render()
	local function meet(her: Instance)
		if her.Name == "Mourner" and her:IsA("Model") then
			her:GetAttributeChangedSignal("Motif"):Connect(function()
				sing(her, her:GetAttribute("Motif"))
			end)
			her:GetAttributeChangedSignal("Line"):Connect(function()
				speak(her, her:GetAttribute("Line"))
			end)
		end
	end
	workspace.ChildAdded:Connect(meet)
	local there = workspace:FindFirstChild("Mourner")
	if there then
		meet(there)
	end

	player.CharacterAdded:Connect(onCharacter)
	if player.Character then
		task.spawn(onCharacter, player.Character)
	end
	if RunService:IsStudio() then
		local hook = Instance.new("BindableFunction")
		hook.Name = "MournerInspect"
		hook.OnInvoke = function(command: string?): any
			if command == "Clear" then
				table.clear(record)
			end
			return {
				record = record,
				shown = shown,
				caption = caption.Visible and caption.Text,
				sign = sign.Text,
				tune = tune.Visible and tune.Text,
				words = says.Visible and says.Text,
				line = line and {
					id = line.SoundId,
					at = line.TimePosition,
					playing = line.IsPlaying,
					mine = os.clock() < mineUntil,
				},
			}
		end
		hook.Parent = ReplicatedStorage
	end
	RunService.PreRender:Connect(step)
	RunService.PreSimulation:Connect(function()
		local her = workspace:FindFirstChild("Mourner")
		local root = her and her:FindFirstChild("HumanoidRootPart")
		if root and root:IsA("BasePart") then
			shed(root)
		end
	end)

	-- The remotes exist only while she is on (MournerService).
	local remotes = ReplicatedStorage:WaitForChild("Remotes")
	local answer = remotes:WaitForChild("CueShown", 10) :: RemoteEvent?
	local cue = remotes:WaitForChild("MournerCue", 10) :: RemoteEvent?
	if cue and answer then
		cue.OnClientEvent:Connect(function(kind: string, id: number, sentAt: number)
			onCue(kind, id, sentAt, answer)
		end)
		local sounds = {} -- a warning in words may not wait for its sound to load
		for _, said in Lines do
			local sound = Instance.new("Sound") -- by the bare id Roblox does not know that it is one
			sound.SoundId = `rbxassetid://{said.Id}`
			table.insert(sounds, sound)
		end
		ContentProvider:PreloadAsync(sounds)
	end
end

return MournerController
