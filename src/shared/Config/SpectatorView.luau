--!strict
-- Locked spectator view tuning (pure data; seconds and radians). Contract: docs/ARCHITECTURE.md "Spectating".
return {
	-- A living agent sends its view this often, only while somebody spectates. The server limit is 1.5 times that.
	Interval = 1 / 20,
	Rate = { Burst = 10, PerSecond = 30 },
	-- The server drops a sample whose send time is further than this from its own clock.
	MaxSkew = 2,
	-- Spectators replay the view this far behind the newest sample: one lost packet leaves no gap.
	Delay = 0.1,

	-- Third-person follow camera (M7 #059; provisional tuning). Studs, radians, and rates in 1/s (exponential easing).
	-- Field of view stays the default 70, the living camera's, so nothing is set or restored.
	Camera = {
		Distance = 6, -- behind the pivot along the agent's view; corridors and the ServiceTunnel are 8+ wide, 10+ high
		Height = 2, -- above the tracking pivot (the body's root): about half a stud above the eyes
		PitchLimit = math.rad(60), -- the camera follows the agent's pitch this far, then stays (floor and ceiling)
		Radius = 0.4, -- swept camera volume; the near plane reaches about 0.15 from the centre at FOV 70
		DecorRadius = 0.21, -- clearance from visual-only art: the near plane's farthest corner (0.204 at FOV 70, 21:9)
		HideDistance = 1.2, -- boom shorter than this (backed against a wall): the watched body is hidden from the camera
		FollowRate = 12, -- view direction
		HeightRate = 10, -- pivot height: stairs, landings, crouching
		RestoreRate = 3, -- boom length growing back once an obstruction clears; shrinking is immediate
	},
}
