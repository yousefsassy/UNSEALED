--!strict
-- What the Mourner does for the duet, beat by beat (pure; the seed varies it). MournerBrain plays it, Config/Mourner Scenes
-- holds the places. Spec: tests/Scenes.spec. Contract: docs/m8_c1a/STEP2_BRIEF_094.md section 4, plan Part 1 section 3.
--   Window       his call has reached her: she waits outside window 1, her back to it, as one waits for a person
--   Hut          called again by hand soon after she waited in vain: she goes to see whose hand it is
--   Recognition  her answer, whole: she lets him in
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config.Mourner)
local Melody = require(ReplicatedStorage.Shared.Config.Melody)
local Brain = require(script.Parent.MournerBrain)

type Notes = { number | false }

local Places, Speed = Config.Scenes, Config.Speed
local UP = Vector3.new(0, 3, 0) -- goals lie where a root is
local BOWED, RAISED, WRIST = Vector3.new(0, -2, 6), Vector3.new(0, 4, 8), Vector3.new(-3, -2, 3.5)

local Scenes = {}

local function length(notes: Notes): number
	return #notes * Melody.NoteTime
end

-- two: what she remembers of her answer (Duet.Performance).
function Scenes.Window(rng: Random, two: Notes): Brain.Scene
	local place = Places.Window
	local at, gate = place.At + UP, place.Gate
	local forward = at + ((gate - at) * Vector3.new(1, 0, 1)).Unit * place.Step
	local waits: { { Brain.Beat } } = {
		{ -- doubt: a step towards the gate, and back again, without turning round
			{ kind = "Wait", slide = forward, speed = 2.5, look = gate, time = 1.8 },
			{ kind = "Wait", look = gate, time = rng:NextNumber(0.8, 1.8) },
			{ kind = "Wait", slide = at, speed = 2.5, look = gate, time = 1.8 },
		},
		{ -- habit: the key at her wrist
			{ kind = "Wait", glance = WRIST, time = rng:NextNumber(2.5, 3.5) },
			{ kind = "Wait", look = gate, time = 0.6 },
		},
		{ -- listening: over her shoulder to the front door, then along the house, and for a moment into the window
			{ kind = "Wait", look = place.Door, face = place.Aside, turn = 70, time = 2.6, heeds = true },
			{ kind = "Wait", look = place.House, face = place.Aside, turn = 40, time = 2.4, heeds = true },
			{ kind = "Wait", look = gate, turn = 70, time = 1.8 },
		},
	}
	rng:Shuffle(waits)
	local beats: { Brain.Beat } = {
		{ kind = "Wait", time = 1 }, -- wherever she is, she stops
		{ kind = "Walk", at = at, speed = Speed.Approach, limit = 45 },
		{ kind = "Wait", slide = at, speed = 2.5, look = gate, time = 1.4 },
		{ kind = "Wait", look = gate, hum = two, time = length(two) + 1.5 },
	}
	for _, wait in waits do
		table.move(wait, 1, #wait, #beats + 1, beats)
	end
	local stay, spent = rng:NextNumber(place.Stay[1], place.Stay[2]), 1.8
	for i = 3, #beats do
		spent += beats[i].time :: number
	end
	table.insert(beats, { kind = "Wait", look = gate, time = math.max(stay - spent, 0.5) })
	table.insert(beats, { kind = "Wait", glance = BOWED, time = 1.8 }) -- nobody comes
	return { name = "Window", beats = beats, most = 90 }
end

function Scenes.Hut(): Brain.Scene
	local place = Places.Hut
	local beats: { Brain.Beat } = {
		{ kind = "Wait", time = 1 },
		{ kind = "Walk", at = place.At + UP, speed = Speed.Approach, limit = 45, heeds = true },
		{ kind = "Hand", hand = "repeat", look = place.Switch, time = 1.2, limit = 3, heeds = true },
	}
	for _, corner in place.Round do
		table.insert(beats, { kind = "Wait", look = corner, turn = 90, time = 2.5, heeds = true })
	end
	return { name = "Hut", beats = beats, most = 70, curious = true }
end

-- two, three, four: Duet.Performance. She does not turn round to whoever played.
function Scenes.Recognition(two: Notes, three: Notes, four: Notes): Brain.Scene
	local place = Places.Recognition
	local whole = length(four) + 2
	return {
		name = "Recognition",
		guarded = true,
		most = place.Most,
		beats = {
			{ kind = "Wait", glance = BOWED, time = 1.2 },
			{ kind = "Wait", glance = BOWED, hum = two, time = length(two) + 0.9 },
			{ kind = "Wait", glance = BOWED, hum = three, time = length(three) + 0.9 },
			{ kind = "Wait", glance = RAISED, hum = four, time = length(four) + 1.2 },
			{ kind = "Walk", at = place.LampFrom + UP, speed = Speed.Approach, limit = 30 },
			{ kind = "Hand", hand = "hall", look = place.Lamp, time = 0.8, limit = 3 },
			{ kind = "Walk", at = place.LockFrom + UP, speed = Speed.Walk, limit = 14 },
			{ kind = "Hand", hand = "workroom", look = place.Lock, time = 1.2, limit = 4 },
			{ kind = "Walk", at = place.WindowFrom + UP, speed = Speed.Walk, limit = 8 },
			{ kind = "Wait", look = place.Garden, time = 5 },
			{ kind = "Walk", at = place.Away + UP, speed = Speed.Walk, limit = 16, hum = four, again = whole },
		},
	}
end

return Scenes
