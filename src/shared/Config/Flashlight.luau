--!strict
-- Flashlight tuning (pure data). One SpotLight per lit character, none cast shadows:
-- with voxel-based local-light shadows (ShadowMap/Voxel lighting) a light at the player's own head is self-occluded
-- and lights nothing (seen in the M1 playtest). Revisit LocalShadows with the M2 lighting baseline.
return {
	Brightness = 5,
	Range = 45,
	Angle = 55,
	Color = Color3.fromRGB(255, 238, 214),

	-- Own light: offset from the camera (slightly low and right, as if held), ahead of the head.
	LocalOffset = CFrame.new(0.3, -0.3, -1),
	LocalShadows = false,
	-- Teammates' lights: offset from their Head, tilted a little down; no shadows (cost).
	RemoteOffset = CFrame.new(0, 0, -0.7) * CFrame.Angles(math.rad(-8), 0, 0),
	RemoteShadows = false,

	-- Client prediction lasts this long (s) before the server-set attribute wins.
	PredictionTimeout = 1,
	ToggleRate = { Burst = 6, PerSecond = 4 },
}
