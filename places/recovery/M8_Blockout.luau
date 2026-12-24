-- M8-B1: disposable Chapter 1 blockout (plan docs/M8_B1_PLAN_078B.md, owner approved 2026-12-23), with the #080 residence
-- and building identity correction (docs/m8_b1/REVISION_080.md). The layout before #080: M8_Blockout_079.luau. Edit mode, Command Bar or
-- Studio MCP, on UNSEALED_M8_WORKING.rbxl only. Not final art, no gameplay logic.
-- Everything new is in Workspace.M8Blockout. Existing parts that are cut or hidden move, unchanged, to
-- ServerStorage.M8Originals; the wall pieces left beside a cut stay in their room with the attribute M8Cut.
-- Idempotent: every run restores the originals first. Attribute Revert = true on this script (or REVERT) only restores.
-- Axes: -Z north, +X east. Surface floor Y -36, terrace -28, cellar and culvert -48, facility -100.
local REVERT = script ~= nil and script:GetAttribute("Revert") == true -- or set true by hand

assert(game.PlaceId == 0 and string.find(game.Name, "UNSEALED_M8_WORKING", 1, true), "M8_Blockout: wrong place")
local ServerStorage = game:GetService("ServerStorage")
local R = workspace.Facility.Rooms
local spawnPad = workspace.Facility.Markers.PlayerSpawn
local V = Vector3.new

-- Restore -------------------------------------------------------------------------------------------------------------
local store = ServerStorage:FindFirstChild("M8Originals")
if store then
	for _, slot in store:GetChildren() do
		slot:GetChildren()[1].Parent = slot.Value
	end
	store:Destroy()
	for _, x in workspace.Facility:GetDescendants() do
		if x:GetAttribute("M8Cut") then
			x:Destroy()
		end
	end
	spawnPad.Enabled = true
end
local old = workspace:FindFirstChild("M8Blockout")
if old then
	old:Destroy()
end
if REVERT then
	return "reverted"
end

store = Instance.new("Folder")
store.Name = "M8Originals"
store.Parent = ServerStorage

local function take(x)
	local slot = Instance.new("ObjectValue")
	slot.Name = x.Name
	slot.Value = x.Parent
	slot.Parent = store
	x.Parent = slot
end

local function pick(parent, name, x, z) -- x too: both landing walls have the same bands at the same z
	for _, c in parent:GetChildren() do
		local at = c:GetPivot().Position
		if c.Name == name and math.abs(at.X - x) < 0.6 and math.abs(at.Z - z) < 0.6 then
			return c
		end
	end
	error(`M8_Blockout: {parent:GetFullName()}.{name} not found`)
end

-- Opens a part (long side along world Z) between z0 and z1 up to yTop; the rest stays as clones in the same room.
local function cut(x, z0, z1, yTop)
	local cf, s = x.CFrame, x.Size
	local axes = { X = cf.RightVector, Y = cf.UpVector, Z = cf.LookVector }
	local function along(dir)
		for k, a in axes do
			if math.abs(a:Dot(dir)) > 0.999 then
				return k
			end
		end
		error("M8_Blockout: part is not axis aligned")
	end
	local kz, ky = along(Vector3.zAxis), along(Vector3.yAxis)
	local za, zb = cf.Z - s[kz] / 2, cf.Z + s[kz] / 2
	local ya, yb = cf.Y - s[ky] / 2, cf.Y + s[ky] / 2
	local function piece(a, b, c, d)
		if b - a < 0.02 or d - c < 0.0005 then
			return
		end
		local p = x:Clone()
		local n = { X = s.X, Y = s.Y, Z = s.Z }
		n[kz], n[ky] = b - a, d - c
		p.Size = V(n.X, n.Y, n.Z)
		p.CFrame = cf.Rotation + V(cf.X, (c + d) / 2, (a + b) / 2)
		p:SetAttribute("M8Cut", true)
		p.Parent = x.Parent
	end
	piece(za, z0, ya, yb)
	piece(z1, zb, ya, yb)
	piece(math.max(z0, za), math.min(z1, zb), yTop, yb)
	take(x)
end

-- Helpers -------------------------------------------------------------------------------------------------------------
local root = Instance.new("Folder")
root.Name = "M8Blockout"
local group
local function area(name)
	group = Instance.new("Folder")
	group.Name = name
	group.Parent = root
end

local M = Enum.Material
local C = { -- colour, material
	snow = { "b9c2cc", M.Snow },
	rock = { "4d5358", M.Slate },
	conc = { "7f8488", M.Concrete },
	dark = { "565b60", M.Concrete },
	wood = { "7a6650", M.WoodPlanks },
	home = { "8b8272", M.Wood },
	safe = { "6f8f83", M.Concrete },
	steel = { "5f676e", M.Metal },
	soft = { "56504f", M.Fabric },
	grate = { "44484c", M.DiamondPlate },
	prop = { "9a8f7a", M.SmoothPlastic },
	closet = { "3f7f6b", M.SmoothPlastic },
	horn = { "a08a5c", M.Metal },
	roof = { "4a3f3a", M.WoodPlanks },
	brick = { "7d4f42", M.Brick },
}

local function make(class, name, size, cf, c)
	local p = Instance.new(class)
	p.Name = name
	p.Anchored = true
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Color, p.Material = Color3.fromHex(C[c][1]), C[c][2]
	p.Size = size
	p.CFrame = cf
	p.Parent = group
	return p
end

local function box(name, x0, x1, y0, y1, z0, z1, c)
	assert(x1 > x0 and y1 > y0 and z1 > z0, name)
	return make("Part", name, V(x1 - x0, y1 - y0, z1 - z0), CFrame.new((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2), c)
end

-- Wall along "x" or "z" from a to b, thickness t0..t1. Holes: { a0, a1, top, bottom? } sorted along the wall.
local function wall(name, axis, a, b, t0, t1, y0, y1, c, holes)
	local function seg(p, q, lo, hi)
		if q - p > 0.01 and hi - lo > 0.01 then
			if axis == "x" then
				box(name, p, q, lo, hi, t0, t1, c)
			else
				box(name, t0, t1, lo, hi, p, q, c)
			end
		end
	end
	local at = a
	for _, h in holes or {} do
		seg(at, h[1], y0, y1)
		seg(h[1], h[2], h[3], y1)
		seg(h[1], h[2], y0, h[4] or y0)
		at = h[2]
	end
	seg(at, b, y0, y1)
end

-- Horizontal slab minus rectangular holes { x0, x1, z0, z1 }.
local function slab(name, x0, x1, z0, z1, y0, y1, c, holes)
	local rects = { { x0, x1, z0, z1 } }
	for _, h in holes or {} do
		local nextRects = {}
		for _, r in rects do
			local a, b, d, e = math.max(r[1], h[1]), math.min(r[2], h[2]), math.max(r[3], h[3]), math.min(r[4], h[4])
			if a >= b or d >= e then
				table.insert(nextRects, r)
				continue
			end
			for _, q in { { r[1], a, r[3], r[4] }, { b, r[2], r[3], r[4] }, { a, b, r[3], d }, { a, b, e, r[4] } } do
				if q[2] - q[1] > 0.01 and q[4] - q[3] > 0.01 then
					table.insert(nextRects, q)
				end
			end
		end
		rects = nextRects
	end
	for _, r in rects do
		box(name, r[1], r[2], y0, y1, r[3], r[4], c)
	end
end

-- Solid ramp; dir points to the high end.
local function wedge(name, x0, x1, z0, z1, y0, y1, dir, c)
	local centre = V((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2)
	local alongX = dir.X ~= 0
	local size = V(if alongX then z1 - z0 else x1 - x0, y1 - y0, if alongX then x1 - x0 else z1 - z0)
	return make("WedgePart", name, size, CFrame.lookAt(centre, centre - dir), c)
end

-- Ramp plate between two edges at the same z range, h thick (1 by default); clear underneath.
local function plate(name, xa, ya, xb, yb, z0, z1, c, h)
	h = h or 1
	local a, b = V(xa, ya, (z0 + z1) / 2), V(xb, yb, (z0 + z1) / 2)
	local cf = CFrame.lookAt((a + b) / 2, b)
	return make("Part", name, V(z1 - z0, h, (b - a).Magnitude), cf * CFrame.new(0, -h / 2, 0), c)
end

-- Square beam between two points.
local function beam(name, a, b, t, c)
	return make("Part", name, V(t, t, (b - a).Magnitude), CFrame.lookAt((a + b) / 2, b), c)
end

-- Fixed window pane: solid, see-through.
local function glass(x0, x1, y0, y1, z0, z1)
	local p = box("Glass", x0, x1, y0, y1, z0, z1, "steel")
	p.Material, p.Color, p.Transparency, p.CastShadow = M.Glass, Color3.fromHex("cfd8b0"), 0.7, false
end

-- Painted name board, readable from one side.
local function board(text, x0, x1, y0, y1, z0, z1, face)
	local p = box("NameBoard", x0, x1, y0, y1, z0, z1, "roof")
	local g = Instance.new("SurfaceGui")
	g.Face, g.SizingMode, g.PixelsPerStud = Enum.NormalId[face], Enum.SurfaceGuiSizingMode.PixelsPerStud, 40
	local t = Instance.new("TextLabel")
	t.Size, t.BackgroundTransparency, t.TextColor3 = UDim2.fromScale(1, 1), 1, Color3.fromHex("e8dfc8")
	t.TextScaled, t.Font, t.Text = true, Enum.Font.SpecialElite, text
	t.Parent = g
	g.Parent = p
end

local function label(part, text, colour, range)
	local g = Instance.new("BillboardGui")
	g.Size = UDim2.fromOffset(190, 38)
	g.StudsOffsetWorldSpace = V(0, 1.6, 0)
	g.MaxDistance = range
	local t = Instance.new("TextLabel")
	t.Size = UDim2.fromScale(1, 1)
	t.BackgroundTransparency = 0.35
	t.BackgroundColor3 = Color3.new(0, 0, 0)
	t.TextColor3 = Color3.fromHex(colour)
	t.TextSize = 13
	t.TextWrapped = true
	t.Font = Enum.Font.GothamMedium
	t.Text = text
	t.Parent = g
	g.Parent = part
end

-- Closet: 4 x 3 x 8, open to dir ("s", "n", "e", "w"); x, z are the low corner of the footprint.
local closets = 0
local function closet(x, z, floor, dir)
	closets += 1
	local w, d = 4, 3
	if dir == "e" or dir == "w" then
		w, d = 3, 4
	end
	local x1, z1, top, t = x + w, z + d, floor + 8, 0.3
	local roof = box("Closet", x, x1, top - t, top, z, z1, "closet")
	if dir ~= "n" then
		box("Closet", x, x1, floor, top - t, z, z + t, "closet")
	end
	if dir ~= "s" then
		box("Closet", x, x1, floor, top - t, z1 - t, z1, "closet")
	end
	if dir ~= "w" then
		box("Closet", x, x + t, floor, top - t, z, z1, "closet")
	end
	if dir ~= "e" then
		box("Closet", x1 - t, x1, floor, top - t, z, z1, "closet")
	end
	label(roof, "Closet (hide)", "7dffb0", 30)
end

local lamps = 0
local function lamp(x, y, z, range, brightness, warm)
	lamps += 1
	local p = box("Lamp", x - 0.6, x + 0.6, y - 0.2, y + 0.2, z - 0.6, z + 0.6, "prop")
	p.Material = M.Neon
	p.Color = Color3.fromHex(if warm then "ffd9a0" else "cfe0ff")
	p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = false, false, false, false
	local l = Instance.new("PointLight")
	l.Range, l.Brightness, l.Color, l.Shadows = range, brightness, p.Color, false
	l.Parent = p
end

-- Cuts and hidden dressing ----------------------------------------------------------------------------------------------
local FE, MC, ST = R.FreightElevator, R.MainCorridor, R.ServiceTunnel
take(workspace.Baseplate)
take(FE.Shell.ShaftCap)
spawnPad.Enabled = false
-- z -9..-2, not -1: the shaft wall already stands at z -2
cut(FE.Shell.WallWestLanding, -9, -2, -90)
cut(pick(FE.Art076["1_Shell"], "Band", -12, -7), -9, -2, -90)
cut(pick(FE.Art076["1_Shell"], "BandLine", -12, -7), -9, -2, -90)
cut(pick(FE.Art076["6_Landing"], "contact_strip", -12, -7), -9, -2, -90)
cut(ST.Shell.WallWest, -135.2, -128.8, -90.5)
for _, n in { "damp_base", "leak_joint", "rust_run", "floor_spot" } do
	for _, x in ST.Art075B["6_Details"]:GetChildren() do
		if x.Name == n and x.Position.X < -57.5 and x.Position.Z > -136 and x.Position.Z < -128 then
			take(x)
		end
	end
end
take(MC.Shell.RecessWallEast)
take(MC.Props.Junction.RecessPipe)
cut(MC.Shell.CorridorWallEast, -51, -45, -90.5)
for _, n in { "Band", "BandLine" } do
	for _, x in MC.Art075B["1_Shell"]:GetChildren() do
		if x.Name == n and math.abs(x.Position.X - 5.99) < 0.05 and math.abs(x.Position.Z + 42) < 0.1 then
			cut(x, -51, -45, -90.5)
		end
	end
end
for _, x in MC.Art075B["5_Details"]:GetChildren() do
	local p = x:GetPivot().Position
	if math.abs(p.X - 5.98) < 0.05 and p.Z > -51.5 and p.Z < -44.6 then
		take(x)
	end
end

-- Underground -----------------------------------------------------------------------------------------------------------
local F = -100
area("HornHall")
slab("Floor", -132, -80, -142, -90, F - 2, F, "dark")
slab("Ceiling", -132, -80, -142, -90, -72, -71, "dark")
wall("Wall", "z", -142, -90, -132, -130, F, -72, "dark")
wall("Wall", "z", -142, -90, -82, -80, F, -72, "dark", { { -136, -128, -90 } })
wall("Wall", "x", -130, -82, -142, -140, F, -72, "dark")
wall("Wall", "x", -130, -82, -92, -90, F, -72, "dark", { { -120, -112, -90 }, { -95, -89, -90 } })
slab("Catwalk", -130, -124, -140, -114, -90.5, -90, "grate")
slab("Catwalk", -124, -94, -140, -134, -90.5, -90, "grate")
wedge("CatwalkRamp", -130, -125, -114, -98, F, -90, V(0, 0, -1), "grate")
box("Rail", -124.3, -124, -90, -87, -134, -114, "steel")
box("Rail", -124, -94, -90, -87, -134.3, -134, "steel")
box("Rail", -94, -93.7, -90, -87, -140, -134, "steel")
for _, x in { -118, -106, -94 } do
	local lie = CFrame.Angles(0, math.pi / 2, 0)
	for _, h in { { -123, 6, 11 }, { -130, 8, 6 } } do
		make("Part", "Horn", V(h[2], h[3], h[3]), CFrame.new(x, -84, h[1]) * lie, "horn").Shape = Enum.PartType.Cylinder
	end
	box("HornPost", x - 1, x + 1, F, -89, -124, -122, "steel")
end
box("Crate", -104, -98, F, -95, -108, -102, "prop")
box("Crate", -120, -114, F, -95, -110, -104, "prop")
closet(-86, -95, F, "n")
lamp(-106, -76, -112, 60, 1.6)

area("Adit")
slab("Floor", -80, -63, -138, -126, F - 2, F, "dark")
slab("Ceiling", -80, -63, -138, -126, -90, -89, "dark")
wall("Wall", "x", -80, -63, -138, -136, F, -90, "dark")
wall("Wall", "x", -80, -63, -128, -126, F, -90, "dark")

area("SilentRoom")
slab("Floor", -105, -81, -90, -66, F - 2, F, "soft")
slab("Ceiling", -105, -81, -90, -69, -90, -88, "soft")
wall("Wall", "x", -105, -81, -90, -87, F, -90, "soft", { { -95, -89, -90 } })
wall("Wall", "x", -105, -81, -69, -66, F, -88, "soft", { { -92, -84, -90 } }) -- 8 wide for his body
wall("Wall", "z", -87, -69, -105, -102, F, -90, "soft")
wall("Wall", "z", -87, -69, -84, -81, F, -90, "soft")
box("Baffle", -94.5, -84, F, -90, -79, -77, "soft")
lamp(-99, -90.3, -78, 22, 0.7, true)

area("GratedLink")
slab("Floor", -122, -110, -90, -66, F - 2, F, "grate")
slab("Ceiling", -122, -110, -90, -68, -90, -89, "dark")
wall("Wall", "z", -90, -68, -122, -120, F, -90, "dark")
wall("Wall", "z", -90, -68, -112, -110, F, -90, "dark")

area("ShaftLobby")
slab("Floor", -122, -94, -66, -54, F - 2, F, "conc")
slab("Ceiling", -122, -92, -68, -56, -88, -87, "conc")
wall("Wall", "x", -122, -105, -68, -66, F, -88, "conc", { { -120, -112, -90 } })
wall("Wall", "z", -66, -56, -122, -120, F, -88, "conc")
wall("Wall", "z", -66, -56, -94, -92, F, -88, "conc", { { -65, -57, -90 } })
lamp(-107, -88.3, -61, 34, 1.2)

area("Workstation")
slab("Floor", -94, -46, -66, -32, F - 2, F, "wood")
slab("Ceiling", -94, -46, -68, -32, -88, -87, "conc", { { -81, -71, -49, -39 } })
wall("Wall", "x", -81, -46, -68, -66, F, -88, "conc")
wall("Wall", "z", -66, -32, -48, -46, F, -88, "conc", { { -46, -38, -90 } })
wall("Wall", "x", -92, -48, -34, -32, F, -88, "conc")
wall("AlcoveWall", "z", -50, -34, -85, -84, F, -88, "conc")
wall("AlcoveWall", "z", -50, -34, -68, -67, F, -88, "conc")
wall("AlcoveWall", "x", -84, -78, -50, -49, F, -88, "conc")
box("Cot", -83.5, -80.5, F, -98, -41, -34.5, "home")
box("HisDesk", -76, -69, F, -97, -37, -34.5, "home")
box("RecorderBank", -78, -66, F, -93, -60, -57, "steel")
box("CaseDesk", -62, -54, F, -97, -57, -54, "prop")
closet(-52, -66, F, "s")
lamp(-58, -88.3, -50, 40, 1.4, true)

area("Flue") -- one of two possible emergence mechanisms, provisional until C3b; the grilles come off if it is chosen
wall("Wall", "z", -49, -39, -81, -80, -88, -19, "steel")
wall("Wall", "z", -49, -39, -72, -71, -88, -19, "steel")
wall("Wall", "x", -80, -72, -49, -48, -88, -19, "steel")
wall("Wall", "x", -80, -72, -40, -39, -88, -19, "steel")
box("Grille", -80, -72, -88.4, -88, -48, -40, "steel").Transparency = 0.6
box("Grille", -80, -72, -19.4, -19, -48, -40, "steel").Transparency = 0.6

area("MaintenanceStair") -- monster-capable by clearance; the second possible emergence mechanism
slab("Floor", -122, -94, -54, -32, F - 2, F, "conc")
wall("Wall", "x", -122, -92, -56, -54, F, -16, "conc", { { -100, -94, -90 } })
wall("Wall", "x", -122, -92, -34, -32, F, -16, "conc")
wall("Wall", "z", -54, -34, -122, -120, F, -16, "conc")
wall("Wall", "z", -54, -34, -94, -92, F, -16, "conc", { { -48, -40, -18.5, -28 } })
box("Divider", -114, -100, F, -24, -45, -43, "dark")
for i = 0, 7 do
	local y = F + 9 * i
	if i % 2 == 0 then
		plate("Flight", -100, y, -114, y + 9, -54, -45, "steel")
		box("Landing", -120, -114, y + 8, y + 9, -54, -34, "steel")
	else
		plate("Flight", -114, y, -100, y + 9, -43, -34, "steel")
		box("Landing", -100, -94, y + 8, y + 9, -54, -34, "steel")
	end
end
box("Block", -100.5, -100, F, -83, -43, -34, "dark")
box("Rail", -100.5, -100, -28, -24, -54, -45, "steel")
box("Roof", -122, -92, -16, -15, -56, -32, "conc")
lamp(-107, -64.5, -45.5, 60, 1.4)
lamp(-97, -17, -44, 40, 1.2)

area("LandingPassage")
slab("Floor", -46, -24, -48, -36, F - 2, F, "dark")
slab("Floor", -36, -24, -36, 1, F - 2, F, "dark")
slab("Floor", -24, -14, -11, 1, F - 2, F, "dark")
slab("Ceiling", -46, -24, -48, -36, -90, -89, "dark")
slab("Ceiling", -36, -24, -36, 1, -90, -89, "dark")
slab("Ceiling", -24, -14, -11, 1, -90, -89, "dark")
wall("Wall", "x", -46, -24, -48, -46, F, -90, "dark")
wall("Wall", "x", -46, -34, -38, -36, F, -90, "dark")
wall("Wall", "z", -46, -9, -26, -24, F, -90, "dark")
wall("Wall", "z", -36, 1, -36, -34, F, -90, "dark")
wall("Wall", "x", -34, -14, -1, 1, F, -90, "dark")
wall("Wall", "x", -24, -14, -11, -9, F, -90, "dark")
lamp(-30, -90.3, -32, 34, 1)

area("RecordsArchive")
slab("Floor", 24, 66, -94, -42, F - 2, F, "safe")
slab("Ceiling", 24, 66, -94, -42, -88, -87, "safe")
wall("Wall", "z", -94, -42, 24, 26, F, -88, "safe", { { -87, -81, -92.5 }, { -51, -45, -92.5 } })
wall("Wall", "z", -94, -42, 64, 66, F, -88, "safe")
wall("Wall", "x", 26, 64, -94, -92, F, -88, "safe")
wall("Wall", "x", 26, 64, -44, -42, F, -88, "safe")
for _, x in { 34, 41, 48, 55 } do
	box("Shelf", x, x + 2, F, -91, -88, -70, "wood")
end
box("ReadingDesk", 46, 54, F, -97, -64, -61, "home")
slab("Floor", 8, 24, -53, -43, F - 2, F, "safe")
slab("Ceiling", 8, 24, -53, -43, -90, -89, "safe")
wall("Wall", "x", 8, 24, -53, -51, F, -90, "safe")
wall("Wall", "x", 8, 24, -45, -43, F, -90, "safe")
lamp(44, -88.3, -62, 44, 1.4, true)

-- Surface ---------------------------------------------------------------------------------------------------------------
local G, T = -36, -28 -- ground, terrace
local LOW, TOP = G - 4, G + 20 -- slab underside, top of the outer walls
area("Road")
slab("Ground", -50, 50, 164, 244, LOW, G, "snow")
wall("Cliff", "z", 162, 246, -52, -50, LOW, G + 26, "rock")
wall("Cliff", "z", 162, 188, 50, 52, LOW, G + 26, "rock")
wall("Cliff", "z", 188, 246, 50, 52, LOW, G + 38, "rock")
wall("Cliff", "x", -50, 50, 244, 246, LOW, TOP, "rock")
wall("Fence", "x", -50, 34, 190, 192, G, G + 26, "conc", { { -10, 10, G + 14 } })
box("Vehicle", -22, -12, G, G + 6, 214, 232, "steel")
-- One-way arrival. Lip 24 above the forecourt: alone a player reaches 7.2, the top of a tower of 2, 3, 4 players about
-- 12.4, 17.6, 22.8. Fence and cliffs beside the forecourt are higher still.
box("SnowbankLip", 36, 50, G, G + 24, 190, 194, "snow")
wedge("Snowbank", 36, 50, 194, 224, G, G + 24, V(0, 0, -1), "snow")
box("Cheek", 34, 36, G, G + 38, 190, 206, "rock")
box("Overhang", 34, 50, G + 32, G + 38, 190, 196, "rock")
local spawnRoad = make("SpawnLocation", "RoadSpawn", V(12, 1, 12), CFrame.new(0, G + 0.5, 232), "conc")
spawnRoad.Neutral, spawnRoad.Duration, spawnRoad.Transparency = true, 0, 0.5
lamp(0, G + 13, 212, 60, 1.6)

area("Forecourt")
wall("Wall", "x", -50, -22, 162, 164, LOW, TOP, "conc")
wall("Wall", "x", 22, 50, 162, 164, LOW, TOP, "conc")
lamp(0, G + 13, 176, 60, 1.4)
-- Two stacked players can get onto a roof and then the wall tops; this keeps them off the road and the snowbank lip.
box("WallTopStop", -134, 60, TOP, TOP + 46, 164, 165, "snow").Transparency = 1

area("Gatehouse")
slab("Floor", -22, 22, 136, 164, LOW, G, "safe")
box("Roof", -22, 22, G + 12, TOP, 136, 164, "safe") -- solid up to the outer wall height, so it is no way out
wall("Wall", "x", -22, 22, 163, 164, G, G + 12, "safe", { { -7, -2, G + 7.5 } })
wall("Wall", "x", -22, 22, 136, 137, G, G + 12, "safe", { { -18, -11, G + 7, G + 3 }, { -7, -2, G + 7.5 } })
wall("Wall", "z", 137, 163, -22, -21, G, G + 12, "safe")
wall("Wall", "z", 137, 163, 21, 22, G, G + 12, "safe", { { 147, 153, G + 6.5 } })
wall("Wall", "z", 137, 163, 2, 3, G, G + 12, "safe", { { 139, 145, G + 7.5 } })
box("Lockers", 5, 15, G, G + 7, 161, 163, "steel")
box("Bench", -20, -17, G, G + 2, 145, 157, "home")
lamp(-9, G + 11.6, 150, 30, 1.2, true)
lamp(12, G + 11.6, 150, 30, 1.1, true)

area("Culvert")
local D = -48
slab("Floor", 22, 64, 146, 154, D - 2, D, "dark")
slab("Floor", 56, 64, 106, 146, D - 2, D, "dark")
wedge("Ramp", 22, 40, 147, 153, D, G, V(-1, 0, 0), "conc")
wedge("Ramp", 57, 63, 106, 124, D, G, V(0, 0, -1), "conc")
wall("Wall", "x", 22, 57, 146, 147, D, G + 6.5, "dark")
wall("Wall", "x", 22, 64, 153, 154, D, G + 6.5, "dark")
wall("Wall", "z", 106, 153, 63, 64, D, G + 6.5, "dark")
wall("Wall", "z", 106, 147, 56, 57, D, G + 6.5, "dark")
slab("Ceiling", 22, 40, 146, 154, G + 6.5, G + 7.5, "dark")
slab("Ceiling", 56, 64, 106, 124, G + 6.5, G + 7.5, "dark")
box("Ceiling", 40, 63, D + 6.5, D + 7.5, 147, 153, "dark")
box("Ceiling", 57, 63, D + 6.5, D + 7.5, 124, 147, "dark")
box("Header", 40, 41, D + 7.5, G + 6.5, 147, 153, "dark")
box("Header", 57, 63, D + 7.5, G + 6.5, 124, 125, "dark")

area("Yard")
slab("Ground", -44, 46, 36, 136, LOW, G, "snow")
slab("Ground", 46, 52, 60, 108, LOW, G, "snow")
wall("Wall", "x", -44, -22, 136, 138, LOW, TOP, "conc")
wall("Wall", "x", 22, 46, 136, 138, LOW, TOP, "conc")
wall("Wall", "z", 36, 62, 44, 46, LOW, TOP, "conc")
wall("Wall", "z", 106, 136, 44, 46, LOW, TOP, "conc")
box("Wall", 46, 52, LOW, TOP, 60, 62, "conc")
box("Wall", 46, 52, LOW, TOP, 106, 108, "conc")
wall("Wall", "x", 18, 44, 34, 36, LOW, TOP, "conc")
for _, z in { 66, 84 } do
	local tank = make("Part", "FuelTank", V(7, 12, 12), CFrame.new(-30, G + 3.5, z) * CFrame.Angles(0, 0, math.pi / 2), "steel")
	tank.Shape = Enum.PartType.Cylinder
end
box("Truck", 24, 32, G, G + 7, 62, 78, "steel")
box("LowWall", -22, -21, G, G + 3.5, 96, 116, "conc")
box("LowWall", -40, -28, G, G + 3.5, 111.5, 112.5, "conc")
box("LowWall", 24, 38, G, G + 3.5, 107.5, 108.5, "conc")
for _, z in { 90, 98, 106 } do
	box("PipeRack", -43, -42, G, G + 9.5, z, z + 1, "steel")
	box("PipeRack", -39, -38, G, G + 9.5, z, z + 1, "steel")
end
box("PipeRack", -43, -38, G + 9.5, G + 11, 88, 109, "steel")
box("PipeRackPanel", -43, -42.5, G, G + 6, 92, 98, "steel")
lamp(-30, G + 13, 100, 50, 1.1)
lamp(30, G + 13, 92, 60, 1.2)

area("StoreShed")
wall("Wall", "x", -10, 12, 103, 104, G, G + 11, "wood", { { -8, 0, G + 9.5 } })
wall("Wall", "x", -10, 12, 80, 81, G, G + 11, "wood", { { 3, 11, G + 9.5 } })
wall("Wall", "z", 81, 103, -10, -9, G, G + 11, "wood")
wall("Wall", "z", 81, 103, 11, 12, G, G + 11, "wood")
box("Roof", -10, 12, G + 11, G + 12, 80, 104, "wood")
box("Crates", -2, 4, G, G + 8, 89, 95, "prop")
closet(-9, 81, G, "e")
lamp(1, G + 10.6, 98, 26, 0.9, true)

area("GeneratorHouse")
slab("Floor", 52, 104, 62, 106, LOW, G, "conc")
box("Roof", 52, 104, G + 20, G + 21, 62, 106, "conc") -- 11 clear above the cabin floor, so she can follow into it
wall("Wall", "z", 62, 106, 52, 53, G, TOP, "conc", { { 64, 75, G + 16, G + 8 }, { 76, 86, G + 9.5 } })
wall("Wall", "z", 62, 106, 103, 104, G, TOP, "conc")
wall("Wall", "x", 53, 103, 62, 63, G, TOP, "conc", { { 57, 65, G + 9.5 } })
wall("Wall", "x", 53, 103, 105, 106, G, TOP, "conc", { { 57, 63, G + 6.5 } })
wall("InnerWall", "x", 53, 103, 90, 91, G, TOP, "conc", { { 57, 63, G + 9.5 }, { 72, 80, G + 9.5 }, { 94, 102, G + 9.5 } })
wall("InnerWall", "z", 91, 105, 67, 68, G, TOP, "conc")
box("Machine", 58, 68, G, G + 7, 75, 81, "steel")
box("Machine", 72, 80, G, G + 7, 75, 81, "steel")
box("Switchgear", 87, 103, G, G + 9, 63, 83, "steel")
wedge("CabinRamp", 69, 87, 63, 68, G, G + 9, V(1, 0, 0), "grate")
wall("CabinWall", "z", 63, 83, 87, 87.5, G + 9, TOP, "steel", { { 63, 68, G + 19 }, { 70, 81, G + 16, G + 12 } })
wall("CabinWall", "x", 87.5, 103, 82.5, 83, G + 9, TOP, "steel", { { 90, 100, G + 16, G + 12 } })
box("Workbench", 84, 92, G, G + 3, 102, 105, "home")
box("FuelDrums", 53, 56, G, G + 5, 92, 98, "prop")
closet(83, 87, G, "n")
closet(68, 101, G, "e")
lamp(72, G + 17.6, 84, 50, 1.4)
lamp(80, G + 15, 98, 30, 1, true)

area("Lane")
slab("Ground", 18, 68, 8, 22, LOW, G, "snow")
slab("Ground", 54, 68, 22, 62, LOW, G, "snow")
wall("Wall", "x", 18, 68, 8, 10, LOW, TOP, "conc")
wall("Wall", "x", 18, 56, 20, 22, LOW, TOP, "conc")
wall("Wall", "z", 22, 62, 54, 56, LOW, TOP, "conc")
wall("Wall", "z", 10, 62, 66, 68, LOW, TOP, "conc")

area("Headworks")
slab("Floor", -18, 18, -8, 36, LOW, G, "conc", { { -10, 10, 2, 22 } })
box("Roof", -18, 18, G + 18, TOP, -8, 36, "conc")
wall("Wall", "x", -18, 18, 35, 36, G, G + 18, "conc", { { -5, 5, G + 9.5 } })
wall("Wall", "x", -18, 18, -8, -7, G, G + 18, "conc")
wall("Wall", "z", -7, 35, -18, -17, G, G + 18, "conc", { { 24, 34, G + 9.5 } })
wall("Wall", "z", -7, 35, 17, 18, G, G + 18, "conc", { { 10, 20, G + 9.5 } })
box("PitRail", -10.5, -10, G, G + 3.5, 1.5, 22.5, "steel")
box("PitRail", 10, 10.5, G, G + 3.5, 1.5, 22.5, "steel")
box("PitRail", -10, 10, G, G + 3.5, 1.5, 2, "steel")
box("PitRail", -3, 10, G, G + 3.5, 22, 22.5, "steel")
box("Winder", -8, 8, G, G + 8, -6, -2, "steel")
box("LampBeam", -12, 12, -40, -39.5, 11.5, 12.5, "steel")
closet(13, 32, G, "n")
lamp(0, G + 17.6, 26, 44, 1.4)

area("NorthGround")
slab("Ground", -80, -18, -8, 36, LOW, G, "snow")
slab("Ground", -80, -44, 36, 50, LOW, G, "snow")
slab("Ground", -26, -18, -20, -8, LOW, G, "snow")
wall("Cliff", "z", -8, 50, -82, -80, LOW, TOP, "rock")
wall("Cliff", "x", -44, -16, -22, -20, LOW, TOP, "rock")
wall("Cliff", "z", -20, -8, -18, -16, LOW, TOP, "rock")
lamp(-34, G + 13, 14, 50, 1.1)

area("SignalsHut")
box("Roof", -80, -48, G + 11, G + 12, 24, 50, "wood")
wall("Wall", "x", -80, -48, 24, 25, G, G + 11, "wood", { { -66, -50, G + 8, G + 3 } })
wall("Wall", "x", -80, -48, 49, 50, G, G + 11, "wood", { { -64, -56, G + 9.5 } })
wall("Wall", "z", 25, 49, -80, -79, G, G + 11, "wood")
wall("Wall", "z", 25, 49, -49, -48, G, G + 11, "wood", { { 28, 36, G + 9.5 } })
wall("Wall", "z", 25, 49, -69, -68, G, G + 11, "wood", { { 40, 47, G + 9.5 } })
box("BroadcastDesk", -64, -54, G, G + 3, 26, 29, "home")
box("RelayRacks", -78, -72, G, G + 8, 26, 30, "steel")
closet(-53, 46, G, "n")
lamp(-60, G + 10.6, 38, 32, 1.2, true)

area("ResidenceGrounds")
slab("Ground", -130, -44, 50, 140, LOW, G, "snow", { { -120, -56, 76, 132 }, { -116, -108, 56, 76 } })
slab("Ground", -130, -66, 140, 152, LOW, G, "snow") -- back garden; x -64 and east stays free for the bunkhouse
wall("Cliff", "z", 48, 154, -132, -130, LOW, TOP, "rock")
wall("Cliff", "x", -66, -44, 140, 142, LOW, TOP, "rock")
wall("Cliff", "z", 142, 154, -66, -64, LOW, TOP, "rock")
wall("SnowFace", "x", -130, -66, 152, 154, LOW, TOP, "snow") -- pale, so a figure in front of it reads dark
wall("Cliff", "x", -130, -82, 48, 50, LOW, TOP, "rock")
wall("Cliff", "z", 138, 142, -44, -42, LOW, TOP, "rock")
wedge("CellarRamp", -116, -108, 56, 76, D, G, V(0, 0, -1), "conc")
wall("CellarWayWall", "z", 56, 76, -117, -116, D, G + 3, "conc")
wall("CellarWayWall", "z", 56, 76, -108, -107, D, G + 3, "conc")
box("LanternPost", -103.2, -102.8, G, G + 9, 150.6, 151, "steel")
lamp(-103, G + 9.2, 150.8, 34, 1.6, true)
lamp(-50, G + 10.4, 103, 34, 1.1, true)

-- Openings in the house keep a margin over her stand-in body (5 wide, 9 high): 7 wide, 10 high or more.
area("Residence")
local U, DOOR = G + 12, G + 10.25 -- upper floor, door heads
slab("Floor", -120, -56, 76, 132, G - 2, G, "wood", { { -118.5, -112.5, 84, 102 } })
wall("Wall", "x", -120, -56, 76, 77, G, G + 11, "home", { { -106, -101, G + 8, G + 3 } })
glass(-106, -101, G + 3, G + 8, 76.3, 76.7)
wall("Wall", "x", -120, -56, 131, 132, G, G + 11, "home", { { -84.5, -76.5, G + 9.5, G + 2.5 } }) -- window 2, open (TEMPORARY)
wall("Wall", "z", 77, 131, -120, -119, G, G + 11, "home", { { 102.8, 109.8, DOOR } })
wall("Wall", "z", 77, 131, -57, -56, G, G + 11, "home", {
	{ 81, 88, G + 8, G + 3 },
	{ 99, 107, DOOR },
	{ 118, 124, G + 9.5, G + 2.5 }, -- window 1, open (TEMPORARY)
})
glass(-56.7, -56.3, G + 3, G + 8, 81, 88)
wall("InnerWall", "x", -119, -57, 110, 112, G, G + 11, "home", {
	{ -109, -102, DOOR }, -- workroom, inner
	{ -91.5, -84.5, DOOR }, -- passage arch
	{ -68, -60, DOOR }, -- hall to parlour, 8 wide (recognition route)
})
wall("InnerWall", "z", 77, 110, -96, -94, G, G + 11, "home", { { 88.5, 95.5, DOOR } })
wall("InnerWall", "z", 77, 110, -84, -82, G, G + 11, "home", { { 82.5, 89.5, DOOR }, { 102.8, 110, DOOR } })
wall("InnerWall", "x", -82, -57, 94, 95, G, G + 11, "home", { { -64, -57, DOOR } })
wall("InnerWall", "z", 112, 131, -94, -92, G, G + 11, "home", { { 117.5, 125.5, DOOR } }) -- workroom, main
box("StairRail", -112.5, -112, G, G + 3.5, 83.5, 102, "home")
box("StairRail", -119, -112.5, G, G + 3.5, 83.5, 84, "home")
wedge("CellarStair", -118.5, -112.5, 84, 102, D, G, V(0, 0, 1), "home")
-- Main stair: foot faces the front door. The last 4 studs underneath are a cupboard.
plate("MainStair", -65.5, G, -82, U, 95, 102.5, "wood")
wedge("MainStairSide", -78, -65.5, 102.5, 102.8, G, G + 9.09, V(-1, 0, 0), "home")
plate("MainStairRail", -65.5, G + 3.5, -82, U + 3.5, 102.5, 102.8, "home", 3.5)
closet(-82, 99.5, G, "s")
box("Piano", -76, -68.5, G, G + 3.3, 127, 131, "steel") -- low: the garden stays in view from the stool
box("PianoStool", -73.5, -71, G, G + 1.8, 124.8, 126, "wood")
box("SetTable", -74, -66, G, G + 3, 83, 89, "wood")
box("Cabinet", -76, -72, G, G + 6, 77, 78.5, "wood")
box("KitchenTable", -108, -102, G, G + 3, 98, 104, "wood")
box("Stove", -119, -115.5, G, G + 4, 77.5, 82, "steel")
box("WorkroomDesk", -109, -103, G, G + 3, 120, 123, "wood")
box("HallTable", -59.5, -57.5, G, G + 3, 107.8, 109.8, "wood")
closet(-100, 77, G, "s")
closet(-82, 77, G, "s")
closet(-79, 112, G, "s")
lamp(-58.5, G + 6, 108.8, 30, 1.2, true)
lamp(-72, G + 10.6, 119, 30, 1, true)
lamp(-104, G + 10.6, 92, 34, 0.9, true)
lamp(-68, G + 10.6, 86, 26, 0.9, true)

-- Partial upper floor, x -95 to -56. Nothing above the workroom (x -119 to -94); the loft beside it is closed.
area("ResidenceUpper")
slab("Floor", -95, -56, 76, 132, G + 11, U, "wood", { { -82, -64.4, 95, 102.5 } }) -- open past the foot, so her head clears the edge
local E = U + 10 -- eaves
wall("Wall", "x", -95, -56, 76, 77, U, E, "home", { { -93.5, -86, E } }) -- to the service stair
wall("Wall", "x", -95, -56, 131, 132, U, E, "home", { { -74, -66, U + 8, U + 3 } })
wall("Wall", "z", 77, 131, -95, -94, U, E, "home")
wall("Wall", "z", 77, 131, -57, -56, U, E, "home", {
	{ 81, 89, U + 8, U + 3 },
	{ 99, 107, U + 8, U + 3 },
	{ 117, 125, U + 8, U + 3 },
})
glass(-74, -66, U + 3, U + 8, 131.3, 131.7)
for _, z in { 81, 99, 117 } do
	glass(-56.7, -56.3, U + 3, U + 8, z, z + 8)
end
wall("InnerWall", "z", 77, 95, -84, -83, U, E, "home", { { 82.5, 89.5, E } })
wall("InnerWall", "x", -83, -57, 94, 95, U, E, "home", { { -64.5, -57, E } })
wall("InnerWall", "x", -94, -57, 110, 111, U, E, "home", { { -81.5, -74, E }, { -64.5, -57, E } })
wall("InnerWall", "z", 111, 131, -84, -83, U, E, "home")
box("LoftCap", -94, -83, E - 1, E, 110, 131, "home")
-- Partitions 13 high where the roof allows it: at 10, one player got on top of them from the railing, out of her reach.
box("InnerWall", -83, -62.5, E, E + 3, 94, 95, "home")
box("InnerWall", -88.5, -62.5, E, E + 3, 110, 111, "home")
box("InnerWall", -84, -83, E, E + 3, 77, 95, "home")
box("InnerWall", -84, -83, E, E + 3, 111, 131, "home")
box("Railing", -82, -64.4, U, U + 3.5, 102.5, 102.8, "home")
box("Railing", -64.4, -64.1, U, U + 3.5, 95, 102.8, "home")
box("Bed", -64.5, -57.5, U, U + 2, 77.5, 84, "soft") -- far from the closet: next to it, one player could hop onto the partitions
box("SewingTable", -81, -76, U, U + 3, 127.5, 130.5, "wood")
box("Armchair", -69, -65.5, U, U + 3, 114, 117.5, "soft")
closet(-83, 77, U, "s")
closet(-61, 128, U, "n")
lamp(-70, U + 11, 89, 26, 0.9, true)
lamp(-70, U + 11, 121, 28, 1, true)
lamp(-88, U + 11, 100, 28, 0.9, true)

-- Enclosed service stair on the north wall: landing at the upper floor, foot at x -68, open to the east. 13 clear under
-- the slope: with 10.8 a 9-high body could not use it.
area("ServiceStair")
slab("Landing", -95, -86, 67.5, 76, U - 1, U, "wood")
plate("Stair", -68, G, -86, U, 68.5, 76, "wood")
wall("Wall", "x", -95, -68, 67.5, 68.5, G, G + 11, "home")
wall("Wall", "x", -86, -68, 67.5, 68.5, G + 11, G + 13.3, "home")
wedge("Wall", -86, -68, 67.5, 68.5, G + 13.3, U + 13.3, V(-1, 0, 0), "home")
box("Wall", -95, -86, G + 11, U + 13.3, 67.5, 68.5, "home")
box("Wall", -95, -94, G, U + 13.3, 68.5, 76, "home")
box("Wall", -86.5, -86, G, U - 1, 68.5, 76, "home")
box("Roof", -95.5, -86, U + 13.3, U + 14.3, 67, 76, "roof")
plate("Roof", -67, G + 13.63, -86, U + 14.3, 67, 76, "roof")
lamp(-90.5, U + 12.4, 72, 24, 0.9, true)

-- Roofs: a pitched main roof, a lean-to over kitchen and workroom, a small front gable, a porch, a chimney.
area("ResidenceRoof")
local RX, SL = -75.5, 0.55 -- ridge line, slope
local RY = E + 1.2 + 19.5 * SL
plate("Roof", -97, RY - 21.5 * SL, RX, RY, 75, 133, "roof")
plate("Roof", -54, RY - 21.5 * SL, RX, RY, 75, 133, "roof")
for _, z in { 76, 131 } do
	wedge("Gable", -95, RX, z, z + 1, E, E + 19.5 * SL, V(1, 0, 0), "home")
	wedge("Gable", RX, -56, z, z + 1, E, E + 19.5 * SL, V(-1, 0, 0), "home")
	wedge("Gable", -120, -95, z, z + 1, U, U + 7.9, V(1, 0, 0), "home")
end
box("Ceiling", -120, -95, G + 11, U, 76, 132, "home") -- closes the workroom and kitchen from above
plate("LeanTo", -121, U + 0.9, -95, U + 9, 75, 133, "roof")
wedge("FrontGable", -57, -56, 95, 103, E, E + 6.5, V(0, 0, 1), "home")
wedge("FrontGable", -57, -56, 103, 111, E, E + 6.5, V(0, 0, -1), "home")
for _, dir in { -1, 1 } do
	local a, b = V(-56.5, E + 0.4, 103 + dir * 9), V(-56.5, E + 7.7, 103)
	make("Part", "Roof", V(5, 1, (b - a).Magnitude), CFrame.lookAt((a + b) / 2, b) * CFrame.new(0, -0.5, 0), "roof")
end
plate("Porch", -56, G + 12.6, -48.5, G + 11.8, 96.5, 109.5, "roof")
for _, z in { 96.8, 108.6 } do
	box("PorchPost", -49.6, -49, G, G + 11, z, z + 0.6, "wood")
end
box("Chimney", -91, -88, E, G + 38, 117, 121, "brick")

area("Cellar")
slab("Floor", -120, -83, 76, 111, D - 2, D, "dark")
wall("Wall", "x", -120, -83, 76, 77, D, G - 2, "dark", { { -116, -108, G - 2 } })
wall("Wall", "x", -120, -83, 110, 111, D, G - 2, "dark")
wall("Wall", "z", 77, 110, -120, -119, D, G - 2, "dark")
wall("Wall", "z", 77, 110, -84, -83, D, G - 2, "dark")
wall("StoreWall", "z", 77, 110, -98, -97, D, G - 2, "dark", { { 99, 106, D + 9.5 } })
closet(-104, 107, D, "n")
lamp(-105, G - 2.4, 94, 30, 0.8, true)

area("MirrorsTerrace")
slab("Ground", -150, -44, -92, -8, T - 2, T, "snow", { { -122, -92, -56, -32 }, { -81, -71, -49, -39 } })
wall("Cliff", "x", -152, -42, -94, -92, T - 2, T + 20, "rock")
wall("Cliff", "z", -92, -8, -152, -150, T - 2, T + 20, "rock")
wall("Cliff", "x", -152, -82, -8, -6, LOW, T + 20, "rock")
wall("Cliff", "z", -92, -20, -44, -42, T - 2, T + 20, "rock")
box("Retaining", -80, -44, LOW, T - 2, -10, -8, "rock")
wedge("HutRamp", -76, -64, -8, 12, G, T, V(0, 0, -1), "snow")
wedge("HeadworksRamp", -44, -26, -20, -8, G, T, V(-1, 0, 0), "snow")
-- Great wall: radius 76, so its focus (half the radius, 38) is the flue mouth at (-76, -44). Chord about 58.
for i = 0, 5 do
	local a = math.rad(-22.4 + 44.8 * (i + 0.5) / 6)
	local at = V(-76 + 77 * math.sin(a), T + 12, -6 - 77 * math.cos(a))
	make("Part", "GreatWall", V(10.3, 24, 2), CFrame.lookAt(at, V(-76, T + 12, -6)), "conc")
end
local dishAt = V(-133, T + 13, -76)
make("Part", "Dish", V(2, 28, 28), CFrame.lookAt(dishAt, V(-76, T + 22, -44)) * CFrame.Angles(0, math.pi / 2, 0), "conc").Shape =
	Enum.PartType.Cylinder
make("Part", "FallenDish", V(2, 16, 16), CFrame.new(-59, T + 3, -27) * CFrame.Angles(0, 0.6, math.rad(40)), "conc").Shape =
	Enum.PartType.Cylinder
closet(-54, -91.5, T, "s")
lamp(-76, T + 10, -44, 60, 1.6, true)

-- Building identity (#080): silhouettes, painted boards, floating names. Everything solid is really solid: no ghost parts. -
area("Identity")
-- Headworks: winding tower
for _, x in { -1, 1 } do
	for _, z in { -1, 1 } do
		beam("TowerLeg", V(9 * x, TOP - 0.5, 12 + 9 * z), V(3 * x, G + 40, 12 + 3 * z), 1.2, "steel")
	end
	beam("TowerBrace", V(6.4 * x, G + 31, 5.6), V(6.4 * x, G + 31, 18.4), 0.8, "steel")
	beam("TowerBrace", V(-6.4, G + 31, 12 + 6.4 * x), V(6.4, G + 31, 12 + 6.4 * x), 0.8, "steel")
	beam("TowerStay", V(3 * x, G + 40, 10), V(5 * x, TOP - 0.5, -6), 1.2, "steel")
end
box("TowerDeck", -4, 4, G + 40, G + 41, 8, 16, "steel")
make("Part", "TowerWheel", V(1, 8, 8), CFrame.new(0, G + 44.5, 12) * CFrame.Angles(0, math.pi / 2, 0), "horn").Shape = Enum.PartType.Cylinder
-- Generator house: exhaust stacks, roof vent
for _, z in { 70, 82 } do
	make("Part", "Stack", V(19, 5, 5), CFrame.new(97, G + 30.5, z) * CFrame.Angles(0, 0, math.pi / 2), "steel").Shape =
		Enum.PartType.Cylinder
	make("Part", "StackCollar", V(1.5, 6.5, 6.5), CFrame.new(97, G + 38.5, z) * CFrame.Angles(0, 0, math.pi / 2), "brick").Shape =
		Enum.PartType.Cylinder
end
box("RoofVent", 58, 84, G + 21, G + 25, 92, 101, "steel")
box("StackBracket", 94, 95, G + 34, G + 35, 72, 80, "steel")
lamp(93, G + 34.5, 76, 30, 1.4)
lamp(0, G + 38.6, 12, 36, 1.8)
lamp(-76, G + 38.3, 28, 24, 1.4, true)
-- Floodlight pole: without it the pitched roof is black on a black sky
box("FloodPole", -46.4, -45.6, G, G + 38, 85.6, 86.4, "steel")
lamp(-46, G + 38.2, 86, 60, 1.8)
-- Signals hut: aerial mast
box("Mast", -76.4, -75.6, G + 12, G + 38, 27.6, 28.4, "steel")
beam("MastArm", V(-76, G + 35, 21), V(-76, G + 35, 35), 0.6, "steel")
beam("MastArm", V(-76, G + 29, 23), V(-76, G + 29, 33), 0.6, "steel")
for _, z in { 21.3, 24.6, 31.4, 34.7 } do
	box("MastInsulator", -76.3, -75.7, G + 35.3, G + 37, z - 0.3, z + 0.3, "horn")
end
board("Residence", -56, -55.8, G + 8.4, G + 10.4, 110, 118, "Right")
board("Gatehouse", -1, 11, G + 8.5, G + 11, 135.8, 136, "Front")
board("Gatehouse", 0, 12, G + 8.5, G + 11, 164, 164.2, "Back")
board("Generator House", 51.8, 52, G + 11, G + 14, 76, 92, "Left")
board("Lift Headworks", -8, 8, G + 11, G + 14, 36, 36.2, "Back")
board("Signals Hut", -78, -66, G + 5, G + 7.5, 50, 50.2, "Back")
board("Signals Hut", -48, -47.8, G + 5, G + 7.5, 37, 48, "Right")
board("Store", 1, 10, G + 5, G + 7.5, 104, 104.2, "Back")
board("Store", -8, 1, G + 5, G + 7.5, 79.8, 80, "Front")
board("Sound Mirrors", -62, -48, G + 2, G + 5, -8, -7.8, "Back")

area("BuildingNames")
for _, n in {
	{ "RESIDENCE", -58, G + 36, 104 },
	{ "GATEHOUSE", 0, G + 23, 150 },
	{ "GENERATOR HOUSE", 60, G + 27, 84 },
	{ "LIFT HEADWORKS", 0, G + 30, 34 },
	{ "SIGNALS HUT", -60, G + 17, 40 },
	{ "STORE SHED", 1, G + 15, 92 },
	{ "SOUND MIRRORS", -76, T + 28, -60 },
} do
	local p = box("Name", n[2] - 0.5, n[2] + 0.5, n[3], n[3] + 1, n[4] - 0.5, n[4] + 0.5, "prop")
	p.Transparency, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = 1, false, false, false, false
	label(p, n[1], "ffffff", 130)
	local g = p.BillboardGui
	g.Size = UDim2.fromOffset(220, 34)
	g.TextLabel.TextSize = 20
end
-- Walk aid, not game code: N shows or hides the floating names in Play. Goes away with this folder.
local toggle = Instance.new("Script")
toggle.Name, toggle.RunContext = "TestNamesKey", Enum.RunContext.Client
toggle.Source = [[
game:GetService("UserInputService").InputBegan:Connect(function(input, typing)
	if input.KeyCode == Enum.KeyCode.N and not typing then
		for _, g in script.Parent:GetDescendants() do
			if g:IsA("BillboardGui") then
				g.Enabled = not g.Enabled
			end
		end
	end
end)
]]
toggle.Parent = group

-- Doors: one attribute per column of the plan's door table (shut / open / rule). No attribute = as before. -------------
-- "rule" = passable here, but the game will need the action on the label. Invert marks TEST parts that only exist while
-- the seal is open.
area("Doors")
local COLUMNS = { "Exploration", "Recognition", "Underground", "Blackout", "Lockdown", "Venting", "Broadcast" }
local WORDS = { s = "shut", o = "open", r = "rule" }
local function door(name, rule, states, x0, x1, y0, y1, z0, z1)
	local p = box(name, x0, x1, y0, y1, z0, z1, "steel")
	p.Color = Color3.fromHex("a04030")
	for i, column in COLUMNS do
		p:SetAttribute(column, WORDS[string.sub(states, i, i)])
	end
	p:SetAttribute("Test", "open")
	if rule then
		label(p, `{name}: {rule}`, "ff9a80", 45)
	end
	return p
end
door("OuterGate", "opens only after the broadcast", "sssssso", -10, 10, G, G + 14, 190.5, 191.5)
door("WorkroomMain", "she unlocks it at recognition", "soooooo", -93.5, -92.5, G, DOOR, 117.5, 125.5)
door("WorkroomInner", "opens from the workroom side", "srroooo", -109, -102, G, DOOR, 110.5, 111.5)
door("Culvert", "bolt on the generator house side", "srroooo", 57, 63, G, G + 6.5, 105.2, 105.8)
door("Lane", "bolt on the headworks side", "srroooo", 17.2, 17.8, G, G + 9.5, 10, 20)
door("Seal", "power + key + card; shut behind the lift [PROPOSAL]", "srsoos-", -10, 10, G - 2, G, 2, 22)
door("RecordsEntry", "terminal circuit; always opens from inside", "ssroooo", 14.5, 15.5, F, -90, -87, -81)
door("RecordsSecond", "exit only; same circuit", "ssroooo", 6.5, 7.5, F, -90.5, -51, -45)
door("GalleryMain", "terminal circuit; always opens from inside", "ssroooo", -62.5, -61.5, F, -90.5, -135.2, -128.8)
door("LandingPassage", "bolt on the workstation side", "ssroooo", -47.5, -46.5, F, -90, -46, -38)
door("CheckpointShutter", "shuts in Lockdown", "ooooso-", -5, 5, F, -88, -110.5, -109.5)
door("DamperLower", "opens in every escape state; not walkable", "sssoooo", -80, -72, -87, -86.5, -48, -40)
door("DamperUpper", "opens in every escape state; not walkable", "sssoooo", -80, -72, -21, -20.5, -48, -40)
door("StairLower", "opens only in Venting", "ssssso-", -100, -94, F, -90, -55.5, -54.5)
door("StairUpper", "opens only in Venting", "ssssso-", -93.5, -92.5, T, T + 9.5, -48, -40)
-- TEST ladder: stands in for the lift, proves nothing about it, removed in B2.
local plank = door("TestLadderPlank", nil, "srsoos-", -8, -6, G - 0.4, G, 20, 22)
local rungs = make("TrussPart", "TestLadderTop", V(2, 8, 2), CFrame.new(-7, G + 1, 19), "horn")
for column, value in plank:GetAttributes() do
	rungs:SetAttribute(column, value)
end
plank:SetAttribute("Invert", true)
rungs:SetAttribute("Invert", true)
label(rungs, "TEST LADDER: stands in for the lift", "ffd060", 60)
-- sizes in 2-stud steps: 61 studs below the seal
make("TrussPart", "TestLadder", V(2, 62, 2), CFrame.new(-7, F + 31, 19), "horn")
-- TEST fillers for the slots around the lift car, so nobody who drops down the shaft gets stuck behind it.
box("TestCatch", -12, -9.9, F, F + 17, 2, 24, "horn").Transparency = 0.6
box("TestCatch", 9.9, 12, F, F + 17, 2, 24, "horn").Transparency = 0.6
box("TestCatch", -9.9, 9.9, F, F + 17, 21.9, 24, "horn").Transparency = 0.6

local function setState(column)
	for _, d in root.Doors:GetChildren() do
		local v = d:GetAttribute(column)
		if v then
			local solid = (v == "shut") ~= (d:GetAttribute("Invert") == true)
			d.Transparency = if solid then 0 else 0.8
			d.CanCollide, d.CanQuery = solid, solid
		end
	end
end
setState("Test")

-- Markers: positions only, no logic. p puzzle, s story, e encounter, k safety --------------------------------------------
area("Markers")
local KIND = { p = { "Puzzle", "6fb7ff" }, s = { "Story", "ffe27a" }, e = { "Encounter", "ff7a7a" }, k = { "Safety", "7dffb0" } }
local MARKERS = {
	-- surface
	{ "s", 0, G + 4, 222, "Station introduction: arrival" },
	{ "e", 0, G + 4, 240, "FINAL ESCAPE: only after the broadcast" },
	{ "p", 10, G + 5, 159, "Staff lockers: flashlight, battery, map, keeper's key" },
	{ "k", -10, G + 3, 156, "Checkpoint: gatehouse (four players)" },
	{ "e", -14.5, G + 5, 138, "Watch point: gatehouse window" },
	{ "p", 88, G + 13, 73, "Generator controls: gauge plate" },
	{ "p", 63, G + 8, 78, "Generator: valves" },
	{ "p", 101, G + 13, 66, "Generator: main breaker" },
	{ "e", 89, G + 14, 78, "Watch point: control cabin" },
	{ "p", 88, G + 4, 100, "Repair investigation: possible hammers" },
	{ "p", -60, G + 4, 27, "Signals: his line, punched tape, tone sender" },
	{ "s", -56, G + 4, 27, "BROADCAST position (finale)" },
	{ "s", -75, G + 9, 28, "Altered official log" },
	{ "e", -58, G + 6, 30, "Watch point: hut window to flue and great wall" },
	{ "p", -72, G + 5, 128, "Piano: duet, two dead hammers" },
	{ "s", -70, G + 5, 130, "Incomplete score" },
	{ "s", -74, G + 7, 78, "Clue spot: photograph in his cabinet" },
	{ "s", -78, U + 3.6, 129, "Clue spot: her songbook" },
	{ "s", -70, G + 4, 86, "Table set for two" },
	{ "s", -58.5, G + 4, 108.8, "Hall lamp (recognition stop 2)" },
	{ "s", -101, D + 3, 80, "Clue spot: repair ticket" },
	{ "s", -88, D + 3, 90, "Possible hammers: cellar store" },
	{ "s", -72, G + 4, 113.5, "Empty music-box case" },
	{ "e", -54, G + 4, 121, "Her window 1: seen here first" },
	{ "e", -97, G + 4, 148.5, "Her far position: garden, seen from the keys" },
	{ "e", -80.5, G + 5, 134, "Her window 2: piano window, break-in point" },
	{ "e", -53, G + 4, 103, "Recognition stop 1: front door" },
	{ "e", -96, G + 4, 121.5, "Recognition stop 3: she unlocks the workroom" },
	{ "e", -80.5, G + 4, 128, "Recognition stop 4: she waits at the window" },
	{ "e", -88, G + 5, 108, "Watch point: passage arch" },
	{ "e", -59, U + 5, 103, "Watch point: gallery window over the yard" },
	{ "e", -70, U + 5, 129, "Watch point: garden from above" },
	{ "s", -107, G + 4, 121.5, "Release card" },
	{ "s", -105, G + 4, 121.5, "Music box" },
	{ "p", 12, G + 4, 28, "Seal levers: power, key, card order" },
	{ "k", 0, G + 3, 30, "Checkpoint: surfacing, descent" },
	{ "s", -76, T + 5, -78, "Clue spot: mirror inscription, warm air, tapping" },
	{ "e", -70, T + 4, -11, "Her finale position: faces the flue" },
	{ "e", -50, T + 4, -14, "Watch point: terrace edge" },
	{ "e", -76, T + 11, -44, "Emergence option A: flue (provisional until C3b)" },
	{ "e", -89, T + 4, -44, "Emergence option B: stair house (provisional)" },
	{ "e", -72, G + 4, 16, "His later route: terrace, ramp, hut" },
	-- underground
	{ "k", 0, F + 4, -8, "Checkpoint: landing" },
	{ "p", -66, F + 6, -91, "Wiring puzzle (exists)" },
	{ "p", 12, F + 5, -130, "Security Terminal: two circuits, three uses" },
	{ "p", 50, F + 4, -62.5, "Archive index and case file: clearance A" },
	{ "k", 45, F + 3, -52, "Checkpoint: archive (four players)" },
	{ "p", -118, F + 4, -121, "Horn bearing 1" },
	{ "p", -106, F + 4, -121, "Horn bearing 2" },
	{ "p", -94, F + 4, -121, "Horn bearing 3: clearance B" },
	{ "k", -98, F + 4, -73, "Silent room: refuge, slow way" },
	{ "s", -72, F + 4, -36, "His desk and the line to the house" },
	{ "s", -72, F + 8, -58.5, "Recorder strip" },
	{ "p", -76, F + 9, -44, "Lower damper above" },
	{ "s", -104, F + 6, -57, "Sign: dampers open with the vault" },
	{ "s", 0, F + 6, -205, "Vault evidence" },
	{ "s", 10, F + 5, -185, "Optional artifact" },
	{ "e", -106, F + 5, -100, "Future Listener route: hall, link, workstation" },
}
for _, m in MARKERS do
	local kind = KIND[m[1]]
	local p = box("Marker_" .. kind[1], m[2] - 0.4, m[2] + 0.4, m[3] - 0.4, m[3] + 0.4, m[4] - 0.4, m[4] + 0.4, "prop")
	p.Color, p.Material = Color3.fromHex(kind[2]), M.Neon
	p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = false, false, false, false
	label(p, m[5], kind[2], 32)
end

root.Parent = workspace
local parts = 0
for _, x in root:GetDescendants() do
	if x:IsA("BasePart") then
		parts += 1
	end
end
return `built: {parts} parts, {lamps} lights, {closets} closets, {#MARKERS} markers, {#store:GetChildren()} originals stored`
