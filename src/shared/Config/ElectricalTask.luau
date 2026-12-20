--!strict
-- Electrical restoration task tuning (pure data). The Studio objects live in Workspace.Facility.Rooms.PowerRoom
-- (Props.JunctionBoxWall, Props.MainBreaker, Props.SwitchgearLamp ×4, Lights.CeilingTubeDim).
return {
	-- Puzzle size: feeds = terminals = Connections. KnownPairs are printed on the load schedule.
	Connections = 5,
	KnownPairs = 2,
	-- Feed identity: colour plus letter. The letter is the non-colour identifier; order = feed index.
	Feeds = {
		{ Letter = "A", Name = "RED", Color = Color3.fromHex("E0201C") },
		{ Letter = "B", Name = "YEL", Color = Color3.fromHex("E8C94A") },
		{ Letter = "C", Name = "BLU", Color = Color3.fromHex("4A86E8") },
		{ Letter = "D", Name = "WHT", Color = Color3.fromHex("E6E8EC") },
		{ Letter = "E", Name = "GRN", Color = Color3.fromHex("5BE36B") },
	},

	-- Studs a player may stand beyond a prompt's MaxActivationDistance on the server. Covers how far a walking
	-- character (12 studs/s) moves during about 0.15 s of latency between the client's check and the server's.
	DistanceSlack = 2,
	-- Per player: prompt triggers (panel and breaker), and panel requests (a fast operator patches ~2/s).
	TriggerRate = { Burst = 3, PerSecond = 1 },
	RequestRate = { Burst = 6, PerSecond = 4 },
	-- Seconds between server checks that open panels are still alive, in range and in sight.
	SessionCheckInterval = 0.5,
	-- Client: after a request, input waits for a new revision at most this long, then resyncs.
	ResyncTimeout = 1,

	-- Restoring power is machinery noise (NoiseService tier).
	BreakerNoise = "Structural",
	-- Power-on feedback: the lever swings up, the power-room tube drops out once, then returns brighter.
	LeverUpAngle = -0.5, -- radians about the hinge's X axis; -(pi - 0.5) is the authored down pose
	LeverSwingTime = 0.25,
	TubeOffTime = 0.2,
	TubeBrightness = 2.2, -- #074: was 1.4; the room fill light had made the power-on jump too small
	-- Client caption after the vault is authorized.
	CaptionTime = 4,

	-- Indicator colours (VISUAL_DIRECTION: emergency red, sodium amber, CRT green).
	Red = Color3.fromHex("E0201C"),
	Amber = Color3.fromHex("E8A64A"),
	Green = Color3.fromHex("5BE36B"),
}
