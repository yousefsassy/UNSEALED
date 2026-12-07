--!strict
-- Noise tuning (pure data). Footstep noise is derived on the server from observed root movement and the accepted stance.
-- Speeds are horizontal studs/s. Bands assume Config/Movement: crouch 6, walk 12, sprint 20.
return {
	-- Seconds between server samples of every character.
	SampleInterval = 0.25,

	-- Below this speed the character counts as stationary (None).
	StationarySpeed = 1.5,
	-- Up to this speed a crouched character is Low; standing at this pace is still Moderate.
	LowMaxSpeed = 9,
	-- Up to this speed the character is Moderate; above it High.
	ModerateMaxSpeed = 16,
	-- Above this speed a sample is an unexplained jump in position (not a server teleport) and counts as High.
	TeleportSpeed = 80,

	-- Airborne: hold the take-off tier this long (a jump), then go silent (a long fall).
	AirHoldTime = 0.6,
	-- Extra studs below the hip height that still count as standing on the ground.
	GroundProbeSlack = 1.5,
	-- After a respawn or a server teleport, samples are ignored this long while the root settles.
	SpawnGrace = 0.5,

	-- Level: ordering for comparisons. Radius: how far the noise carries (studs), for The Listener (M5).
	Tiers = {
		None = { Level = 0, Radius = 0 },
		Low = { Level = 1, Radius = 10 },
		Moderate = { Level = 2, Radius = 28 },
		High = { Level = 3, Radius = 60 },
	},
}
