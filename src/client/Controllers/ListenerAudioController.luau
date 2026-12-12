--!strict
-- Client audio for the Listener (M5 Phase 5B). Two paths, neither with any gameplay authority:
--   1. Targeted cues from the server (Remotes.ListenerCue, one-way): Warning, Retarget, Telegraph, Cancel, Clear. They
--      play 2D through the Critical sound group, independent of whether the Listener is streamed in. The rules (one voice,
--      priority, expiry, duplicates, epochs, cancel) are src/shared/CriticalCues.luau.
--   2. Positional creature audio (src/client/ListenerSpatial.luau) from replicated state.
-- The critical cues' caption and visual twin (src/client/ListenerCueTwin.luau) follow the audible cue every frame.
-- Nothing is sent back: the server never waits for playback, and damage timing is untouched.
-- The critical sounds are created and preloaded at start; a cue that arrives before its asset has loaded still plays as
-- soon as it loads (its caption and visual twin show at once). Load results and cue timings are kept for Studio tests.
local ContentProvider = game:GetService("ContentProvider")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local AudioBus = require(script.Parent.Parent:WaitForChild("AudioBus"))
local ListenerCueTwin = require(script.Parent.Parent:WaitForChild("ListenerCueTwin"))
local ListenerSpatial = require(script.Parent.Parent:WaitForChild("ListenerSpatial"))
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"):WaitForChild("ListenerAudio"))
local CriticalCues = require(Shared:WaitForChild("CriticalCues"))

local LOG_SIZE = 60

local player = Players.LocalPlayer

local ListenerAudioController = {}

local state: CriticalCues.State
local sounds: { [string]: Sound } = {}
local loadStatus: { [string]: string } = {}
local fadeToken: { [string]: number } = {}
local log: { any } = {}
local pendingOnset: { [string]: any } = {} -- kind -> log entry waiting for the sound to be heard starting
local ducking = false
local telegraphOn = false

local function record(entry: any)
	table.insert(log, entry)
	if #log > LOG_SIZE then
		table.remove(log, 1)
	end
end

local function localAlive(): boolean
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	return humanoid ~= nil and humanoid.Health > 0
end

local function stopSound(kind: string, immediately: boolean?)
	local sound = sounds[kind]
	if not sound or not sound.IsPlaying and not pendingOnset[kind] then
		return
	end
	pendingOnset[kind] = nil
	fadeToken[kind] = (fadeToken[kind] or 0) + 1
	if immediately then
		sound:Stop()
		sound.Volume = Config.Critical[kind].volume
		return
	end
	local token = fadeToken[kind]
	TweenService:Create(sound, TweenInfo.new(Config.FadeOut), { Volume = 0 }):Play()
	task.delay(Config.FadeOut, function()
		if fadeToken[kind] == token then
			sound:Stop()
			sound.Volume = Config.Critical[kind].volume
		end
	end)
end

local function stopAll(immediately: boolean?)
	for kind in sounds do
		stopSound(kind, immediately)
	end
	ListenerSpatial.SetTelegraphActive(false)
end

local function execute(result: CriticalCues.Result, entry: any)
	if result.stop then
		-- Everything audible is replaced or withdrawn; the new cue (if any) starts below.
		for kind in sounds do
			if not (result.play and result.play.kind == kind) then
				stopSound(kind)
			end
		end
	end
	local play = result.play
	if not play then
		entry.rejected = result.rejected
		return
	end
	local sound = sounds[play.kind]
	fadeToken[play.kind] = (fadeToken[play.kind] or 0) + 1 -- a fade still running for this sound must not stop it
	sound.Volume = Config.Critical[play.kind].volume
	sound.TimePosition = play.position
	sound:Play()
	entry.playCalled, entry.position, entry.loaded = os.clock(), play.position, sound.IsLoaded
	pendingOnset[play.kind] = entry
	if play.kind == "Telegraph" then
		ListenerSpatial.SetTelegraphActive(true)
	end
end

local function onCue(kind: any, epoch: any, cueId: any, serverTime: any, attackId: any)
	if type(kind) ~= "string" or type(epoch) ~= "number" or type(cueId) ~= "number" or type(serverTime) ~= "number" then
		return
	end
	local now, serverNow = os.clock(), workspace:GetServerTimeNow()
	local entry = {
		kind = kind,
		epoch = epoch,
		id = cueId,
		attackId = attackId,
		received = now,
		late = serverNow - serverTime,
		serverTime = serverTime,
	}
	record(entry)
	if (kind == "Warning" or kind == "Retarget" or kind == "Telegraph") and not localAlive() then
		entry.rejected = "no living character"
		return
	end
	execute(CriticalCues.Receive(state, now, serverNow, kind, epoch, cueId, serverTime, attackId :: number?), entry)
end

-- Everything of this player's own: a death or a new character voids the cues.
local function clearLocal(reason: string)
	local result =
		CriticalCues.Receive(state, os.clock(), workspace:GetServerTimeNow(), "Clear", state.epoch, 0, 0, nil)
	stopAll(true)
	ListenerCueTwin.Show(nil, nil)
	record({ kind = "LocalClear", reason = reason, at = os.clock(), stopped = result.stop })
end

local function watchCharacter(character: Model)
	clearLocal("character")
	local humanoid = character:WaitForChild("Humanoid", 10)
	if humanoid and humanoid:IsA("Humanoid") then
		humanoid.Died:Connect(function()
			clearLocal("died")
		end)
	end
end

local function step(_: number)
	local now = os.clock()
	local busy = CriticalCues.Busy(state, now)
	if busy then
		local result = CriticalCues.Tick(state, now, workspace:GetServerTimeNow())
		if result.play then
			local entry = { kind = result.play.kind, dequeued = true, received = now }
			record(entry)
			execute(result, entry)
		end
		busy = CriticalCues.Busy(state, now)
	end
	for kind, entry in pendingOnset do
		local sound = sounds[kind]
		-- Heard starting: the playhead has moved on from where the cue began (IsPlaying alone is set at Play()).
		if sound.IsPlaying and sound.TimePosition > (entry.position or 0) + 0.005 then
			entry.onset = now
			entry.onsetPosition = sound.TimePosition
			pendingOnset[kind] = nil
		end
	end
	local showing, endsAt = CriticalCues.Showing(state, now)
	ListenerCueTwin.Show(showing, endsAt)
	local telegraph = showing == "Telegraph"
	if telegraph ~= telegraphOn then
		telegraphOn = telegraph -- the positional windup stays silent for the player who hears the 2D one
		ListenerSpatial.SetTelegraphActive(telegraph)
	end
	if busy ~= ducking then
		ducking = busy
		AudioBus.Duck(busy)
	end
end

function ListenerAudioController.Start()
	state = CriticalCues.new(Config.Critical, Config.CatchUpTail, Config.StrikeGuard)
	local preload: { Instance } = {}
	for kind, spec in Config.Critical do
		local sound = Instance.new("Sound")
		sound.Name = `ListenerCritical_{kind}`
		sound.SoundId = spec.id
		sound.Volume = spec.volume
		sound.SoundGroup = AudioBus.Critical
		sound.Parent = SoundService -- not under a part: 2D, so distance and walls never touch it
		sounds[kind] = sound
		table.insert(preload, sound)
	end
	-- Loads are recorded, never awaited: a slow asset must not hold a cue back (it plays when it arrives).
	task.spawn(function()
		ContentProvider:PreloadAsync(preload, function(contentId: string, status: Enum.AssetFetchStatus)
			for kind, sound in sounds do
				if sound.SoundId == contentId then
					loadStatus[kind] = status.Name
				end
			end
		end)
	end)

	local remote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("ListenerCue") :: RemoteEvent
	remote.OnClientEvent:Connect(onCue)
	RunService.Heartbeat:Connect(step)
	player.CharacterAdded:Connect(watchCharacter)
	if player.Character then
		task.spawn(watchCharacter, player.Character)
	end
	ListenerSpatial.Start()
	ListenerCueTwin.Start()
	if RunService:IsStudio() then
		-- Client-local, read-only: lets a Studio test read this module's live state (a fresh require would not).
		local hook = Instance.new("BindableFunction")
		hook.Name = "ListenerAudioInspect"
		hook.OnInvoke = ListenerAudioController.Inspect
		hook.Parent = ReplicatedStorage
	end
end

-- Test and measurement access (Studio). Reads state only.
function ListenerAudioController.Inspect(): any
	local playing: { [string]: boolean } = {}
	local loaded: { [string]: boolean } = {}
	for kind, sound in sounds do
		playing[kind] = sound.IsPlaying
		loaded[kind] = sound.IsLoaded
	end
	return {
		log = log,
		loadStatus = loadStatus,
		playing = playing,
		loaded = loaded,
		epoch = state and state.epoch,
		lastId = state and state.lastId,
		ducked = AudioBus.Creature.Volume,
		spatial = ListenerSpatial.Inspect(),
		twin = ListenerCueTwin.Inspect(),
	}
end

return ListenerAudioController
