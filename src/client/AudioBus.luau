--!strict
-- The minimal sound-group structure (M5 Phase 5B), created once under SoundService:
--   UnsealedCritical  targeted warning cues (never ducked)
--   UnsealedCreature  positional Listener audio (ducked while a critical cue plays)
--   UnsealedGameplay  everything else a player makes or hears (movement, later machinery)
-- Every Sound the project plays on the client sets its SoundGroup from here, so one slider per group can exist later.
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

-- While a critical cue is audible the creature group drops to Config.Duck.Volume (attack fast, release slower).
function AudioBus.Duck(on: boolean)
	if on == ducked then
		return
	end
	ducked = on
	local duck = Config.Duck
	local goal = Config.Groups.Creature * (if on then duck.Volume else 1)
	TweenService:Create(AudioBus.Creature, TweenInfo.new(if on then duck.Attack else duck.Release), { Volume = goal })
		:Play()
end

return AudioBus
