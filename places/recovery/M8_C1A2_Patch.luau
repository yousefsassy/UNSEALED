-- M8-C1a step 2, "The Duet" (#094), S2.0: what the place needs for it. Placeholder shapes, no final art.
--   S2.0  a pane in both parlour windows; the set table in the dining room's north-east corner, its chair on the other side
-- Edit mode, on a UNSEALED_M8_WORKING*.rbxl file only, Rojo disconnected. Run it after M8_Blockout, M8_Perch_Patch,
-- M8_B2_Patch and M8_C1A_Patch, and again after every rerun of one of them (they stay as they are). It may run twice.
-- REVERT = true puts everything back as those four leave it.
local REVERT = false

local blockout, site = workspace:FindFirstChild("M8Blockout"), workspace:FindFirstChild("M8Chapter")
local night = game:GetService("ServerStorage"):FindFirstChild("M8Night")
assert(game.PlaceId == 0 and blockout and site and night, "M8_C1A2: wrong place")
assert(string.find(game.Name, "UNSEALED", 1, true), "M8_C1A2: wrong place") -- Rojo may rename the open place

local V = Vector3.new
local G = -36
local home, chair = blockout.Residence, night.Things.Chair

local function smooth(part)
	part.Anchored, part.CanTouch = true, false
	part.TopSurface, part.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	return part
end

local function clear(parent, name)
	local old = parent:FindFirstChild(name)
	if old then
		old:Destroy()
	end
end

local function dining(size, at, seat, out, tidy)
	home.SetTable.Size, home.SetTable.CFrame = size, CFrame.new(at)
	chair.Seat.CFrame = CFrame.new(seat)
	chair.Back.CFrame = CFrame.new(seat + V(out * 0.75, 1.4, 0))
	chair.Legs.CFrame = CFrame.new(seat - V(0, 1.07, 0))
	chair:SetAttribute("Tidy", CFrame.new(tidy)) -- under the edge of the table
end

clear(home, "Window1")
clear(home, "Window2")

if REVERT then
	dining(V(8, 3, 6), V(-70, G + 1.5, 86), V(-62.9, G + 2, 86), 1, V(-65.4, G + 2, 86))
	return "reverted"
end

-- S2.0 --------------------------------------------------------------------------------------------------------------------

-- The same pane as every other window of the blockout. Window 2 breaks in S2.3.
for name, box in { Window1 = { V(0.4, 7, 6), V(-56.5, G + 6, 121) }, Window2 = { V(8, 7, 0.4), V(-80.5, G + 6, 131.5) } } do
	local pane = smooth(Instance.new("Part"))
	pane.Name, pane.Size, pane.CFrame = name, box[1], CFrame.new(box[2])
	pane.Material, pane.Color, pane.Transparency = Enum.Material.Glass, Color3.fromHex("cfd8b0"), 0.7
	pane.CastShadow = false
	pane.Parent = home
end
-- x -63 to -57, z 77.5 to 85.5. Her place at the chair: Config/Mourner Notices.ChairStand.
dining(V(6, 3, 8), V(-60, G + 1.5, 81.5), V(-66.1, G + 2, 81.5), -1, V(-63.6, G + 2, 81.5))

return "patched"
