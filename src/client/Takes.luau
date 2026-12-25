--!strict
-- Plays one take of Config/DuetAudio: a part of a licensed file at a given speed, faded at both ends. The sound removes
-- itself when it is over; a loop runs until Takes.Stop.
local Debris = game:GetService("Debris")
local TweenService = game:GetService("TweenService")

local Takes = {}

export type Reach = { Min: number, Max: number }

local function fade(sound: Sound, to: number, time: number)
	TweenService:Create(sound, TweenInfo.new(time, Enum.EasingStyle.Linear), { Volume = to }):Play()
end

function Takes.Stop(sound: Sound, time: number?)
	fade(sound, 0, time or 0.15)
	Debris:AddItem(sound, (time or 0.15) + 0.05)
end

-- parent: a part or attachment (heard from there) or anything else (heard everywhere). loud: a factor.
function Takes.Play(
	parent: Instance,
	take: any,
	speed: number?,
	loud: number?,
	reach: Reach?,
	group: SoundGroup?,
	loop: boolean?
): Sound
	local rate = (take.Speed or 1) * (speed or 1)
	local sound = Instance.new("Sound")
	sound.Name = "Take"
	sound.SoundId = `rbxassetid://{take.Id}`
	sound.PlaybackRegionsEnabled = true
	sound.PlaybackRegion = NumberRange.new(take.From, take.To)
	sound.LoopRegion = sound.PlaybackRegion
	sound.Looped = loop == true
	sound.PlaybackSpeed = rate
	sound.SoundGroup = group
	if reach then
		sound.RollOffMode = Enum.RollOffMode.InverseTapered
		sound.RollOffMinDistance, sound.RollOffMaxDistance = reach.Min, reach.Max
	end
	if take.High then
		local filter = Instance.new("EqualizerSoundEffect")
		filter.LowGain, filter.MidGain, filter.HighGain = 0, take.High / 4, take.High
		filter.Parent = sound
	end
	local volume = take.Volume * (loud or 1)
	local ends = take.Fade or 0.03
	sound.Volume = 0
	sound.Parent = parent
	sound:Play()
	fade(sound, volume, ends)
	if not loop then
		local length = (take.To - take.From) / rate
		task.delay(math.max(length - ends, 0), function()
			if sound.Parent then
				fade(sound, 0, ends)
			end
		end)
		Debris:AddItem(sound, length + 0.5)
	end
	return sound
end

return Takes
