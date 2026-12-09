--!strict
-- Vault tuning (pure data). Studio objects: Workspace.Facility.Rooms.VaultChamber (Props.VaultDoor with the
-- Hub prompt, Props.Placard, Props.PedestalTop, Lights.*, Lights.CellLight) and ServerStorage.Artifacts.
-- Opening timeline (seconds after the release, all server-driven; see docs/ARCHITECTURE.md "Vault"):
--   0.0        authorization: status lamp red, emergency lights rise; machinery noise
--   0.8-2.6    handwheel turns half a revolution
--   2.6-4.4    four locking pistons retract outward, staggered
--   4.4-6.0    the door unseats (lift + forward); it stops colliding while it moves; machinery noise
--   6.0-11.0   the door rolls east along the wall
--   11.0       Open: final pose, the entrance unblocks, the artifact is revealed and the cell light fades in
return {
	Duration = 11,
	Wheel = { Start = 0.8, Time = 1.8, Angle = math.pi },
	Pistons = { Start = 2.6, Stagger = 0.2, Time = 1.0, Distance = 2.4 },
	Unseat = { Start = 4.4, Time = 1.6, Offset = Vector3.new(0, 0.8, 2.1) },
	Slide = { Start = 6.0, Time = 5.0, Offset = Vector3.new(12.5, 0, 0) },
	-- Seconds after the release at which the mechanism makes machinery noise (NoiseService tier).
	NoiseAt = { 0, 4.4 },
	Noise = "Structural",

	-- Light changes (server tweens; no flashing).
	EmergencyBrightness = 2.0, -- emergency lights during the opening (Studio value 1.2 is restored at Open)
	HazeBrightness = 5.0, -- door haze strip from the unseat until Open (Studio value restored at Open)
	LightTweenTime = 1.0,
	RevealFade = 1.5, -- cell light 0 -> Studio brightness at Open
	StatusColors = {
		Locked = Color3.fromHex("E0201C"),
		Authorized = Color3.fromHex("E8A64A"),
		Opening = Color3.fromHex("E0201C"),
		Open = Color3.fromHex("E0201C"),
	},

	-- Prompt texts (ObjectText). The door prompt is enabled only while Locked (refused) and Authorized.
	DoorText = {
		Locked = "VAULT DOOR — NO POWER",
		Authorized = "VAULT DOOR — AUTHORIZED",
	},

	-- Studs beyond a prompt's MaxActivationDistance the server accepts: the same latency allowance as the M3
	-- electrical task (ElectricalTask.DistanceSlack, owner-approved). Line of sight is always checked.
	DistanceSlack = 2,
	-- Prompt triggers per player (door and artifact).
	TriggerRate = { Burst = 3, PerSecond = 1 },
	-- After Open, seconds between checks that no character overlaps the door before it collides again.
	CollisionCheckInterval = 0.25,

	-- Carrier drop: the carrier's position is sampled every SampleInterval; a sample is a valid drop spot when a
	-- ray down (RayLength) hits a facility floor (a Shell part, normal.Y >= MinNormalY) and a Clearance box
	-- standing on that floor overlaps nothing collidable. With no valid spot the artifact returns to the pedestal.
	Drop = {
		SampleInterval = 0.5,
		RayLength = 12,
		MinNormalY = 0.9,
		Clearance = Vector3.new(2.5, 3.5, 2.5),
	},

	-- Client captions (seconds on screen).
	CaptionTime = 3,
}
