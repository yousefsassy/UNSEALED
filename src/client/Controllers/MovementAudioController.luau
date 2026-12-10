--!strict
-- Stance-dependent movement audio (M5 Phase 5B): footsteps and landings for every character, from actual movement.
-- Presentation only. Noise (NoiseService) is derived on the server from observed movement and is never fed by this.
-- Roblox's default character sounds are removed here (an override script named RbxCharacterSounds is not honoured by
-- Studio Play, which reinserts the default): the script is destroyed and its sounds are deleted as they appear.
-- A step plays every `stride` studs of ground travel, with the stance the server accepted (Character attribute Stance):
-- crouch is very quiet, walk ordinary, sprint clearly stronger. Landing volume follows the downward speed at touch-down.
-- Sounds come from the engine's bundled assets (no upload) and play through the Gameplay group, positional at the root.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local AudioBus = require(script.Parent.Parent:WaitForChild("AudioBus"))
local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("PlayerAudio"))

type Tracked = {
	character: Model,
	humanoid: Humanoid,
	root: BasePart,
	step: Sound,
	landing: Sound,
	travelled: number,
	airborne: boolean,
	fall: number, -- most negative vertical speed since take-off
}

local MovementAudioController = {}

local tracked: { [Model]: Tracked } = {}
-- Connections on a character, held until it leaves the workspace. A character the server destroys only loses its
-- parent here, so connections left in place keep it (and their closures) alive on this client.
local owned: { [Model]: { RBXScriptConnection } } = {}
local rng = Random.new()
local counts = { steps = 0, landings = 0 }

local DEFAULT_SOUNDS = {
	Climbing = true,
	Died = true,
	FreeFalling = true,
	GettingUp = true,
	Jumping = true,
	Landing = true,
	Running = true,
	Splash = true,
	Swimming = true,
}

local function dropDefault(child: Instance)
	if child:IsA("Sound") and DEFAULT_SOUNDS[child.Name] then
		child:Destroy()
	end
end

local function make(parent: Instance, id: string): Sound
	local sound = Instance.new("Sound")
	sound.SoundId = id
	sound.SoundGroup = AudioBus.Gameplay
	sound.RollOffMode = Enum.RollOffMode.InverseTapered
	sound.RollOffMinDistance = Config.MinDistance
	sound.RollOffMaxDistance = Config.MaxDistance
	sound.Parent = parent
	return sound
end

local AIRBORNE = {
	[Enum.HumanoidStateType.Freefall] = true,
	[Enum.HumanoidStateType.Jumping] = true,
	[Enum.HumanoidStateType.Flying] = true,
}

local function untrack(character: Model)
	local t = tracked[character]
	if t then
		tracked[character] = nil
		t.step:Destroy()
		t.landing:Destroy()
	end
end

-- Ends tracking and releases the character. Safe to call more than once.
local function release(character: Model)
	untrack(character)
	local connections = owned[character]
	if connections then
		owned[character] = nil
		for _, connection in connections do
			connection:Disconnect()
		end
	end
end

local function track(character: Model)
	local humanoid = character:WaitForChild("Humanoid", 10)
	local root = character:WaitForChild("HumanoidRootPart", 10)
	if
		not (humanoid and humanoid:IsA("Humanoid") and root and root:IsA("BasePart"))
		or not character:IsDescendantOf(workspace)
	then
		return
	end
	release(character)
	for _, child in root:GetChildren() do
		dropDefault(child)
	end
	tracked[character] = {
		character = character,
		humanoid = humanoid,
		root = root,
		step = make(root, Config.FootstepSound),
		landing = make(root, Config.LandingSound),
		travelled = 0,
		airborne = false,
		fall = 0,
	}
	owned[character] = {
		root.ChildAdded:Connect(dropDefault),
		humanoid.Died:Connect(function()
			untrack(character) -- audio stops; default sounds are still dropped until the character leaves
		end),
		character.AncestryChanged:Connect(function()
			if not character:IsDescendantOf(workspace) then
				release(character) -- respawned, removed, or streamed out
			end
		end),
	}
end

local function landed(t: Tracked, fallSpeed: number)
	local landing = Config.Landing
	if fallSpeed < landing.Soft then
		return
	end
	local a = math.clamp((fallSpeed - landing.Soft) / (landing.Hard - landing.Soft), 0, 1)
	t.landing.Volume = landing.SoftVolume + (landing.HardVolume - landing.SoftVolume) * a
	t.landing.PlaybackSpeed = 1 - 0.15 * a
	t.landing:Play()
	counts.landings += 1
end

local function update(t: Tracked, dt: number)
	local humanoid, root = t.humanoid, t.root
	if humanoid.Health <= 0 then
		return
	end
	local velocity = root.AssemblyLinearVelocity
	local air = AIRBORNE[humanoid:GetState()] == true
	if air then
		t.airborne = true
		t.fall = math.min(t.fall, velocity.Y)
		return
	end
	if t.airborne then
		t.airborne = false
		landed(t, -t.fall)
		t.fall, t.travelled = 0, 0
		return
	end
	local speed = Vector3.new(velocity.X, 0, velocity.Z).Magnitude
	if speed < Config.MinSpeed then
		t.travelled = 0
		return
	end
	local stance = Config.Stances[t.character:GetAttribute("Stance") or "Walk"] or Config.Stances.Walk
	t.travelled += speed * dt
	if t.travelled >= stance.stride then
		t.travelled -= stance.stride
		t.step.Volume = stance.volume
		t.step.PlaybackSpeed = stance.pitch * (1 + rng:NextNumber(-Config.PitchJitter, Config.PitchJitter))
		t.step:Play()
		counts.steps += 1
	end
end

local function watch(player: Player)
	player.CharacterAdded:Connect(function(character: Model)
		track(character)
	end)
	if player.Character then
		task.spawn(track, player.Character)
	end
end

function MovementAudioController.Start()
	local defaults = Players.LocalPlayer:WaitForChild("PlayerScripts"):FindFirstChild("RbxCharacterSounds")
	if defaults then
		defaults:Destroy()
	end
	for _, player in Players:GetPlayers() do
		watch(player)
	end
	Players.PlayerAdded:Connect(watch)
	if RunService:IsStudio() then
		local hook = Instance.new("BindableFunction")
		hook.Name = "MovementAudioInspect"
		hook.OnInvoke = MovementAudioController.Inspect
		hook.Parent = ReplicatedStorage
	end
	RunService.Heartbeat:Connect(function(dt: number)
		for _, t in tracked do
			update(t, dt)
		end
	end)
end

-- Test and measurement access (Studio). Reads state only.
function MovementAudioController.Inspect(): any
	local characters, holders = 0, 0
	for _ in tracked do
		characters += 1
	end
	for _ in owned do
		holders += 1
	end
	return { characters = characters, owned = holders, steps = counts.steps, landings = counts.landings }
end

return MovementAudioController
