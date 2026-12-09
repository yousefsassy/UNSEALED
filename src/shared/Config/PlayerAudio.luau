--!strict
-- Player movement audio (pure data, M5 Phase 5B). Presentation only: noise tiers and radii stay in Config/Noise.
-- Reuses the engine's bundled sounds (nothing is uploaded). Provisional volumes: the owner judges them by ear.
return {
	FootstepSound = "rbxasset://sounds/action_footsteps_plastic.mp3",
	LandingSound = "rbxasset://sounds/action_jump_land.mp3",
	-- Per stance (Character attribute Stance, set by the server): a step every Stride studs of ground travel.
	-- Crouch is very quiet, sprint is clearly stronger than walk.
	Stances = {
		Crouch = { volume = 0.05, pitch = 0.85, stride = 2.6 },
		Walk = { volume = 0.30, pitch = 1.0, stride = 3.6 },
		Sprint = { volume = 0.65, pitch = 1.12, stride = 4.4 },
	},
	MinSpeed = 1.5, -- horizontal studs/s below which a character is standing (no steps)
	MinDistance = 6,
	MaxDistance = 60,
	PitchJitter = 0.05,
	-- Landing: downward speed (studs/s) at touch-down. Below Soft is silent; Hard is the full-volume impact.
	-- The server's landing noise starts at a 9-stud drop (about 59 studs/s); these are only the sound.
	Landing = { Soft = 28, Hard = 70, SoftVolume = 0.25, HardVolume = 0.9 },
}
