--!strict
-- Flashlight tuning (pure data). One SpotLight per lit character.
-- M2 (LightingStyle Realistic): brightness 5 blew far walls out to white. #074 F1 (owner): a wider, softer spot; was
-- 1.8 / 45 / 50.
-- The own light casts shadows: under Realistic it is not self-occluded (M1's problem was the Soft/voxel path),
-- props throw real shadows, and the measured cost was within noise (60 fps capped, worst frame 56.0 vs 55.3).
return {
	Brightness = 1.5,
	Range = 45,
	Angle = 65,
	Color = Color3.fromRGB(255, 238, 214),

	-- Own light: offset from the camera (slightly low and right, as if held), ahead of the head.
	LocalOffset = CFrame.new(0.3, -0.3, -1),
	LocalShadows = true,
	-- Teammates' lights: offset from their Head, tilted a little down; no shadows (cost grows with each teammate).
	RemoteOffset = CFrame.new(0, 0, -0.7) * CFrame.Angles(math.rad(-8), 0, 0),
	RemoteShadows = false,

	-- Client prediction lasts this long (s) before the server-set attribute wins.
	PredictionTimeout = 1,
	ToggleRate = { Burst = 6, PerSecond = 4 },

	-- Batteries (M8-B2.5, provisional; rules: src/server/Gear.luau). Seconds of light. Nothing in the chapter needs a
	-- light, so running out can never end a run.
	Battery = {
		Life = 300,
		Start = 120, -- what is left in the battery the flashlight is found with
		MaxSpares = 2,
		Low = 0.2, -- at this share of Life the screen warns
	},
	PickUpSlack = 2, -- studs beyond the prompt's distance
	PickUpRate = { Burst = 3, PerSecond = 1 },
}
