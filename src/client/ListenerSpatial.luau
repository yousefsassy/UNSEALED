--!strict
-- Positional Listener audio on the client (M5 Phase 5B). Cosmetic only: it reads what the server already replicates
-- (the body's State and CueId attributes, and the server's Animator tracks with their markers) and plays Sounds parented
-- to the body's root, so streaming the body out or destroying it removes every sound and listener with it. It never
-- feeds NoiseService or any remote, and it never decides gameplay.
-- Loops: one at a time by State, crossfaded. Footsteps and the strike play on clip markers, never on timers, so they stop
-- with the clip (listening, windup, PostKill have no step markers). Windup (bystanders) follows the AttackStrike clip and
-- stops if the clip is withdrawn; the target hears the 2D critical windup instead.
-- A primitive fallback body has no clips: loops, the wake sound and distance-based footsteps still work.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local AudioBus = require(script.Parent.AudioBus)
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"):WaitForChild("ListenerAudio"))
local ListenerConfig = require(Shared:WaitForChild("Config"):WaitForChild("Listener"))
local Zones = require(Shared:WaitForChild("Zones"))

local ListenerSpatial = {}

type Binding = {
	model: Model,
	root: BasePart,
	connections: { RBXScriptConnection },
	loops: { [string]: Sound },
	levels: { [string]: number },
	oneShots: { [string]: Sound }, -- Wake, PostKill, Windup
	strikes: { Sound },
	steps: { Sound },
	activeUntil: { [Sound]: number }, -- positional one-shots (not footsteps), until they end
	stepUntil: { [Sound]: number }, -- footstep voices
	animator: Animator?,
	hooked: { [AnimationTrack]: boolean },
	playing: { [AnimationTrack]: boolean },
	seenTrack: boolean,
	windupTrack: AnimationTrack?,
	state: string,
	holdUntil: number,
	lastStep: number,
	lastTake: number,
	travelled: number,
	rng: Random,
}

local clipOf: { [string]: string } = {}
for name, id in ListenerConfig.Animations do
	clipOf[id] = name
end

local binding: Binding? = nil
local telegraphActive = false -- this player is hearing the 2D windup, so the positional one is silent
local stats = { loopsStarted = 0, steps = 0, strikes = 0, windups = 0, wakes = 0, postKills = 0, skipped = 0 }
local log: { any } = {}

local function note(entry: any)
	table.insert(log, entry)
	if #log > 60 then
		table.remove(log, 1)
	end
end

local function make(parent: Instance, id: string, volume: number, min: number, max: number, looped: boolean): Sound
	local sound = Instance.new("Sound")
	sound.SoundId = id
	sound.Volume = volume
	sound.Looped = looped
	sound.RollOffMode = Enum.RollOffMode.InverseTapered
	sound.RollOffMinDistance = min
	sound.RollOffMaxDistance = max
	sound.SoundGroup = AudioBus.Creature
	sound.Parent = parent
	return sound
end

-- Starts a positional one-shot unless too many are already sounding. Returns whether it started.
local function play(b: Binding, sound: Sound, volume: number, speed: number?, cap: number, kind: string): boolean
	local now = os.clock()
	local active = 0
	for other, untilTime in b.activeUntil do
		if untilTime > now then
			active += 1
		else
			b.activeUntil[other] = nil
		end
	end
	if active >= cap then
		stats.skipped += 1
		return false
	end
	sound.Volume = volume
	sound.PlaybackSpeed = speed or 1
	sound.TimePosition = 0
	sound:Play()
	b.activeUntil[sound] = now + math.max(sound.TimeLength, 0.3) / (speed or 1)
	note({ at = now, kind = kind })
	return true
end

local function footstep(b: Binding, clip: string)
	local steps = Config.Footsteps
	local base = steps.Volume[clip]
	local now = os.clock()
	if not base or now - b.lastStep < steps.Cooldown then
		return
	end
	-- Count the footstep voices alone against their own cap.
	local voices = 0
	for _, sound in b.steps do
		if (b.stepUntil[sound] or 0) > now then
			voices += 1
		end
	end
	if voices >= Config.MaxFootsteps then
		stats.skipped += 1
		return
	end
	local take = b.rng:NextInteger(1, if b.lastTake > 0 then #b.steps - 1 else #b.steps)
	if b.lastTake > 0 and take >= b.lastTake then
		take += 1 -- never the same take twice in a row
	end
	b.lastTake, b.lastStep = take, now
	local db = b.rng:NextNumber(-steps.VolumeJitterDb, steps.VolumeJitterDb)
	local speed = 1 + b.rng:NextNumber(-steps.PitchJitter, steps.PitchJitter)
	local sound = b.steps[take]
	sound.Volume = base * 10 ^ (db / 20)
	sound.PlaybackSpeed = speed
	sound.TimePosition = 0
	sound:Play()
	b.stepUntil[sound] = now + math.max(sound.TimeLength, 0.3) / speed
	stats.steps += 1
	note({ at = now, kind = "Footstep", clip = clip, take = take })
end

local function startWindup(b: Binding)
	if telegraphActive then
		return
	end
	local windup = b.oneShots.Windup
	if play(b, windup, Config.Windup.volume, 1, Config.MaxOneShots, "Windup") then
		stats.windups += 1
	end
end

local function stopWindup(b: Binding)
	local windup = b.oneShots.Windup
	if windup.IsPlaying then
		windup:Stop() -- a withdrawn attack, or the target's 2D windup has taken over
		b.activeUntil[windup] = nil
	end
end

local function hook(b: Binding, track: AnimationTrack)
	if b.hooked[track] then
		return
	end
	b.hooked[track] = true
	local clip = clipOf[track.Animation and track.Animation.AnimationId or ""] or track.Name
	if Config.Footsteps.Volume[clip] then
		local function onStep()
			if track.WeightTarget >= 0.5 and track.WeightCurrent >= Config.Footsteps.MinWeight then
				footstep(b, clip)
			end
		end
		table.insert(b.connections, track:GetMarkerReachedSignal("Footstep"):Connect(onStep))
		table.insert(b.connections, track:GetMarkerReachedSignal("Footstep2"):Connect(onStep))
	elseif clip == "AttackStrike" then
		table.insert(
			b.connections,
			track:GetMarkerReachedSignal("Strike"):Connect(function()
				-- A windup withdrawn at its last instant must not sound like a resolved strike.
				if track.WeightTarget < 0.5 then
					return
				end
				local sounds = b.strikes
				if
					play(
						b,
						sounds[b.rng:NextInteger(1, #sounds)],
						Config.Strikes.volume,
						nil,
						Config.MaxOneShots,
						"Strike"
					)
				then
					stats.strikes += 1
				end
			end)
		)
	end
end

local function trackStarted(b: Binding, track: AnimationTrack)
	hook(b, track)
	b.seenTrack = true
	local clip = clipOf[track.Animation and track.Animation.AnimationId or ""] or track.Name
	if clip == "AttackStrike" then
		b.windupTrack = track
		startWindup(b)
	elseif clip == "PostKill" then
		if play(b, b.oneShots.PostKill, Config.PostKill.volume, 1, Config.MaxOneShots, "PostKill") then
			stats.postKills += 1
		end
	end
end

local function wantedLoop(b: Binding): string?
	if os.clock() < b.holdUntil then
		return nil
	end
	return (Config.LoopForState :: any)[b.state]
end

local function update(b: Binding, dt: number)
	local camera = workspace.CurrentCamera
	AudioBus.Elsewhere(Zones.Underground(camera.CFrame.Position) ~= Zones.Underground(b.root.Position))
	-- Loops: the wanted one fades up, every other fades down. Never two audible at full level.
	local wanted = wantedLoop(b)
	local rate = dt / Config.Crossfade
	for name, sound in b.loops do
		local goal = if name == wanted then 1 else 0
		local level = b.levels[name]
		level = if level < goal then math.min(goal, level + rate) else math.max(goal, level - rate)
		b.levels[name] = level
		sound.Volume = (Config.Loops :: any)[name].volume * level
		if level > 0 and not sound.IsPlaying then
			sound:Play()
			stats.loopsStarted += 1
		elseif level == 0 and sound.IsPlaying then
			sound:Stop()
		end
	end

	local animator = b.animator
	if animator then
		local seen: { [AnimationTrack]: boolean } = {}
		for _, track in animator:GetPlayingAnimationTracks() do
			seen[track] = true
			if not b.playing[track] then
				trackStarted(b, track)
			end
		end
		b.playing = seen
		local windup = b.windupTrack
		if windup and (not seen[windup] or windup.WeightTarget < 0.5) then
			b.windupTrack = nil
			stopWindup(b) -- withdrawn before its strike
		end
	elseif not b.seenTrack and b.state ~= "Dormant" then
		-- Primitive fallback: a step for each stride of travel.
		local v = b.root.AssemblyLinearVelocity
		local speed = Vector3.new(v.X, 0, v.Z).Magnitude
		if speed >= Config.Footsteps.FallbackMinSpeed then
			b.travelled += speed * dt
			if b.travelled >= Config.Footsteps.FallbackStride then
				b.travelled = 0
				footstep(
					b,
					if b.state == "Hunting"
						then "HuntRun"
						elseif b.state == "Investigating" then "InvestigateWalk"
						else "PatrolWalk"
				)
			end
		end
	end
end

local function unbind()
	local b = binding
	if not b then
		return
	end
	binding = nil
	for _, connection in b.connections do
		connection:Disconnect()
	end
	for _, sound in b.loops do
		sound:Destroy()
	end
	for _, sound in b.oneShots do
		sound:Destroy()
	end
	for _, sound in b.strikes do
		sound:Destroy()
	end
	for _, sound in b.steps do
		sound:Destroy()
	end
	table.clear(b.connections)
end

local function bind(model: Model, root: BasePart)
	unbind()
	local b: Binding = {
		model = model,
		root = root,
		connections = {},
		loops = {},
		levels = {},
		oneShots = {},
		strikes = {},
		steps = {},
		activeUntil = {},
		stepUntil = {},
		animator = model:FindFirstChildWhichIsA("Animator", true),
		hooked = {},
		playing = {},
		seenTrack = false,
		windupTrack = nil,
		state = (model:GetAttribute("State") :: string?) or "Dormant",
		holdUntil = 0,
		lastStep = -math.huge,
		lastTake = 0,
		travelled = 0,
		rng = Random.new(),
	}
	binding = b
	for name, spec in Config.Loops do
		b.loops[name] = make(root, spec.id, 0, spec.min, spec.max, true)
		b.levels[name] = 0
	end
	b.oneShots.Wake = make(root, Config.Wake.id, Config.Wake.volume, Config.Wake.min, Config.Wake.max, false)
	b.oneShots.PostKill =
		make(root, Config.PostKill.id, Config.PostKill.volume, Config.PostKill.min, Config.PostKill.max, false)
	b.oneShots.Windup = make(root, Config.Windup.id, Config.Windup.volume, Config.Windup.min, Config.Windup.max, false)
	for _, id in Config.Strikes.ids do
		table.insert(b.strikes, make(root, id, Config.Strikes.volume, Config.Strikes.min, Config.Strikes.max, false))
	end
	for _, id in Config.Footsteps.ids do
		table.insert(b.steps, make(root, id, 0, Config.Footsteps.min, Config.Footsteps.max, false))
	end

	table.insert(
		b.connections,
		model:GetAttributeChangedSignal("State"):Connect(function()
			b.state = (model:GetAttribute("State") :: string?) or "Dormant"
		end)
	)
	table.insert(
		b.connections,
		model:GetAttributeChangedSignal("CueId"):Connect(function()
			if model:GetAttribute("Cue") == "wake" then
				b.holdUntil = os.clock() + Config.WakeHold
				if play(b, b.oneShots.Wake, Config.Wake.volume, 1, Config.MaxOneShots, "Wake") then
					stats.wakes += 1
				end
			end
		end)
	)
	table.insert(
		b.connections,
		model.DescendantAdded:Connect(function(descendant: Instance)
			if descendant:IsA("Animator") then
				b.animator = descendant
			end
		end)
	)
	table.insert(
		b.connections,
		RunService.Heartbeat:Connect(function(dt: number)
			update(b, dt)
		end)
	)
	table.insert(
		b.connections,
		root.AncestryChanged:Connect(function()
			if not root:IsDescendantOf(workspace) and binding == b then
				unbind() -- streamed out or destroyed
			end
		end)
	)
end

local function attach(model: Instance)
	if model.Name ~= "Listener" or not model:IsA("Model") then
		return
	end
	local function tryBind()
		local root = model:FindFirstChild("HumanoidRootPart")
		if root and root:IsA("BasePart") and (not binding or binding.root ~= root) then
			bind(model, root)
		end
	end
	tryBind()
	model.DescendantAdded:Connect(function(descendant: Instance)
		if descendant.Name == "HumanoidRootPart" then
			tryBind() -- the root streamed back in
		end
	end)
	model.Destroying:Connect(function()
		if binding and binding.model == model then
			unbind()
		end
	end)
end

-- The 2D critical windup for this player is playing (or ended): the positional one stays silent for them.
function ListenerSpatial.SetTelegraphActive(active: boolean)
	telegraphActive = active
	local b = binding
	if active and b then
		b.windupTrack = nil
		stopWindup(b)
	end
end

function ListenerSpatial.Start()
	workspace.ChildAdded:Connect(attach)
	for _, child in workspace:GetChildren() do
		attach(child)
	end
end

-- Test and measurement access (Studio). Nothing here changes behaviour.
function ListenerSpatial.Inspect(): any
	local b = binding
	local sounds: { [string]: any } = {}
	if b then
		local function describe(sound: Sound)
			return {
				playing = sound.IsPlaying,
				volume = sound.Volume,
				loaded = sound.IsLoaded,
				length = sound.TimeLength,
				parent = sound.Parent == b.root,
			}
		end
		for name, sound in b.loops do
			sounds[name] = describe(sound)
		end
		for name, sound in b.oneShots do
			sounds[name] = describe(sound)
		end
	end
	return {
		bound = b ~= nil,
		state = b and b.state,
		levels = b and b.levels,
		sounds = sounds,
		stats = stats,
		log = log,
		hasAnimator = b ~= nil and b.animator ~= nil,
		seenTrack = b ~= nil and b.seenTrack,
		telegraphActive = telegraphActive,
		root = b and b.root,
	}
end

return ListenerSpatial
