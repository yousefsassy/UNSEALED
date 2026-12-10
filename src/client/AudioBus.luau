--!strict
-- The minimal sound-group structure (M5 Phase 5B), created once under SoundService:
--   UnsealedCritical  targeted warning cues (never ducked)
--   UnsealedCreature  positional Listener audio (ducked while a critical cue plays)
--   UnsealedGameplay  everything else a player makes or hears (movement, later machinery)
-- Every Sound the project plays on the client sets its SoundGroup from here, so one slider per group can exist later.
-- Two volume states combine per group: Duck (creature, under a critical cue) and Isolate (all, under the debrief).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("ListenerAudio"))

local function group(name: string): SoundGroup
	local full = `Unsealed{name}`
	local existing = SoundService:FindFirstChild(full)
	if existing and existing:IsA("SoundGroup") then
		return existing
	end
	local created = Instance.new("SoundGroup")
	created.Name = full
	created.Volume = (Config.Groups :: any)[name]
	created.Parent = SoundService
	return created
end

local AudioBus = {
	Critical = group("Critical"),
	Creature = group("Creature"),
	Gameplay = group("Gameplay"),
}

local ducked = false
local isolated = false

-- One goal per group from both states, so the duck and the debrief isolation never undo each other.
local function retune(name: string, time: number)
	local goal = (Config.Groups :: any)[name]
	if name == "Creature" and ducked then
		goal *= Config.Duck.Volume
	end
	if isolated then
		goal *= Config.Isolate.Volume
	end
	TweenService:Create((AudioBus :: any)[name], TweenInfo.new(time), { Volume = goal }):Play()
end

-- While a critical cue is audible the creature group drops to Config.Duck.Volume (attack fast, release slower).
function AudioBus.Duck(on: boolean)
	if on == ducked then
		return
	end
	ducked = on
	retune("Creature", if on then Config.Duck.Attack else Config.Duck.Release)
end

-- The debrief (M6 P4): every group fades out while it shows and back in afterwards.
function AudioBus.Isolate(on: boolean)
	if on == isolated then
		return
	end
	isolated = on
	for name in Config.Groups do
		retune(name, if on then Config.Isolate.Fade else Config.Isolate.Release)
	end
end

return AudioBus
