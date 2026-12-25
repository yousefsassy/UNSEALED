-- M8-C1a, owner's decision #091 (perches, answer 5): the three graybox edits that take away the last steps to a raised place.
-- The rest of the answer is code: Config/Movement.JumpHeight, Config/Mourner.StrikeVertical, CharacterService (BODIES).
-- Edit mode, on a UNSEALED_M8_WORKING*.rbxl file only, Rojo disconnected. Run it after M8_Blockout.luau, and again after
-- every rerun of that. Sets fixed values, so it may run twice. REVERT = true puts the accepted #080 values back.
local REVERT = false

local blockout = workspace:FindFirstChild("M8Blockout")
assert(game.PlaceId == 0 and blockout and workspace:FindFirstChild("M8Chapter"), "M8_Perch: wrong place")
assert(string.find(game.Name, "UNSEALED", 1, true), "M8_Perch: wrong place") -- Rojo may rename the open place

local G, T = -36, -28
local step -- the low wall beside the fuel tank; there are three of that name
for _, part in blockout.Yard:GetChildren() do
	if part.Name == "LowWall" and math.abs(part.Position.X + 21.5) < 0.1 then
		step = part
	end
end
local tilt = CFrame.Angles(0, 0.6, math.rad(40))

if REVERT then
	step.Size, step.CFrame = Vector3.new(1, 3.5, 20), CFrame.new(-21.5, G + 1.75, 106)
	blockout.Headworks.Winder.Size, blockout.Headworks.Winder.CFrame = Vector3.new(16, 8, 4), CFrame.new(0, G + 4, -4)
	blockout.MirrorsTerrace.FallenDish.CFrame = CFrame.new(-59, T + 3, -27) * tilt
	return "reverted"
end
step.Size, step.CFrame = Vector3.new(1, 3.5, 15), CFrame.new(-21.5, G + 1.75, 108.5) -- 5 shorter at the tank's end
blockout.Headworks.Winder.Size, blockout.Headworks.Winder.CFrame = Vector3.new(16, 11, 4), CFrame.new(0, G + 5.5, -4) -- 3 taller
blockout.MirrorsTerrace.FallenDish.CFrame = CFrame.new(-59, T - 1, -27) * tilt -- 4 lower in the snow
return "patched"
