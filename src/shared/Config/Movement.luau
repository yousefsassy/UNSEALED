--!strict
-- Movement tuning (pure data). Noise speed bands in Config/Noise must sit between these speeds.
return {
	WalkSpeed = 12,
	CrouchSpeed = 6,
	SprintSpeed = 20,

	-- First-person camera drop while crouched, in studs (Humanoid.CameraOffset.Y).
	CrouchCameraOffset = -1.6,
	-- Exponential smoothing rate (1/s) for speed and camera height on stance changes; higher is snappier.
	TransitionRate = 12,

	-- Client sends its stance at most this often (s). Server limit below stays above it, so honest clients are never rejected.
	StanceSendInterval = 0.15,
	StanceRate = { Burst = 10, PerSecond = 8 },
}
