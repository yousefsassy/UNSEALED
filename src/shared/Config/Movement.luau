--!strict
-- Movement tuning (pure data). Noise speed bands in Config/Noise must sit between these speeds.
return {
	WalkSpeed = 12,
	CrouchSpeed = 6,
	SprintSpeed = 20,
	-- Owner, #091: low, so that nobody gets out of the Mourner's reach. With the jump key held against a wall the body steps
	-- up onto ledges just under 6 studs (10.5 with Roblox's 7.2). Window sills and low walls stay possible.
	JumpHeight = 2.5,

	-- First-person camera drop while crouched, in studs (Humanoid.CameraOffset.Y).
	CrouchCameraOffset = -1.6,
	-- Exponential smoothing rate (1/s) for speed and camera height on stance changes; higher is snappier.
	TransitionRate = 12,

	-- Client sends its stance at most this often (s). Server limit below stays above it, so honest clients are never rejected.
	StanceSendInterval = 0.15,
	StanceRate = { Burst = 10, PerSecond = 8 },
}
