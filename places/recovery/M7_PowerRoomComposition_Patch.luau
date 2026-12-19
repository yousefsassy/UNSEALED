--!strict
-- #073 PowerRoom composition, production (approved by the planning director 2026-12-19). Edit mode, command bar or
-- Studio MCP execute_luau, on a place with the #072 materials (M7_PowerRoomMaterials_Patch.luau v3). Needs access to
-- the owner's private meshes (user 9225283024).
-- Everything lives in one folder, PowerRoom.Composition: primitives, clones of uploaded kit meshes and six new meshes
-- (valve, feed cables). Visual only: no collider, query, touch, light, prompt or script. Idempotent.
-- REVERT = true removes the folder and shows the graybox valve disc again: the exact #073 "BEFORE" state.
-- Camera rule: nothing a walking player or spectator camera can reach. Up to head height, at most 0.196 off a collider
-- (docs/M7_P3_PROPOSAL.md 14.5); deeper pieces sit above y -89.6. Check: assets/blender/scripts/comp_camera.py.
local REVERT = false

local AssetService = game:GetService("AssetService")
local room = workspace.Facility.Rooms.PowerRoom
local kit, props = room.Kit, room.Props
local old = room:FindFirstChild("Composition")
if old then
	old:Destroy()
end
props.ValveWheel.Transparency = if REVERT then 0 else 1
if REVERT then
	return "composition removed"
end

local root = Instance.new("Folder")
root.Name = "Composition"
local group: Instance = root
local function section(name: string)
	local f = Instance.new("Folder")
	f.Name = name
	f.Parent = root
	group = f
end

local function finish(p: BasePart)
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
	p.Parent = group
end

local function part(name: string, size: Vector3, cf: CFrame, mat: Enum.Material, variant: string, hex: string): Part
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame, p.Material, p.MaterialVariant, p.Color = name, size, cf, mat, variant, Color3.fromHex(hex)
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	finish(p)
	return p
end

local function at(x: number, y: number, z: number): CFrame
	return CFrame.new(x, y, z)
end

local function rod(name: string, a: Vector3, b: Vector3, d: number, mat: Enum.Material, variant: string, hex: string)
	local cf = CFrame.lookAt((a + b) / 2, b, if math.abs((b - a).Unit.Y) > 0.99 then Vector3.xAxis else Vector3.yAxis)
	local p = part(name, Vector3.new((b - a).Magnitude, d, d), cf * CFrame.Angles(0, math.pi / 2, 0), mat, variant, hex)
	p.Shape = Enum.PartType.Cylinder
end

local function clone(model: string, child: string?, cf: CFrame, scale: number?): ()
	-- cf moves the group of meshes by its mean position, so Tray and Cables keep their relative offset
	local src = assert(kit:FindFirstChild(model), model) :: Model
	local ref = (if child then src:FindFirstChild(child) else src:FindFirstChildWhichIsA("BasePart")) :: BasePart
	for _, c in src:GetChildren() do
		if c:IsA("BasePart") and (not child or c == ref) then
			local n = c:Clone()
			n.CFrame = cf * ref.CFrame:ToObjectSpace(c.CFrame)
			if scale then
				n.Size = c.Size * scale
			end
			finish(n)
		end
	end
end

local function mesh(
	name: string,
	id: number,
	size: Vector3,
	pos: Vector3,
	mat: Enum.Material,
	variant: string,
	hex: string
)
	local p = AssetService:CreateMeshPartAsync(Content.fromAssetId(id), {
		CollisionFidelity = Enum.CollisionFidelity.Box, -- visual only: never collides or queries
		RenderFidelity = Enum.RenderFidelity.Automatic,
	})
	p.Name, p.Size, p.CFrame = name, size, CFrame.new(pos)
	p.Material, p.MaterialVariant, p.Color = mat, variant, Color3.fromHex(hex)
	finish(p)
end

local M = Enum.Material
local L1, L4, GALV, STEEL =
	"UNS_L1_FormworkConcrete", "UNS_L4_CeilingConcrete", "UNS_L7_GalvanisedSteel", "UNS_L7_BareSteel"

section("1_CeilingBeams") -- the pilaster corbels finally carry something; main beams N-S, secondaries E-W
for _, x in { -51, -63 } do
	part("BeamMain", Vector3.new(1.1, 1, 30), at(x, -84.5, -91), M.Concrete, L1, "FFFFFF")
end
for _, b in { { -40, -50.45, -100 }, { -40, -50.45, -91 }, { -70, -63.55, -84.5 }, { -70, -63.55, -97.5 } } do
	part(
		"BeamSec",
		Vector3.new(math.abs(b[2] - b[1]), 0.7, 0.8),
		at((b[1] + b[2]) / 2, -84.35, b[3]),
		M.Concrete,
		L1,
		"FFFFFF"
	)
end

section("2_WallBase") -- skirting and the thin dark line over the painted band
for _, w in
	{ -- wall runs: from, to, inward normal
		{ Vector3.new(-70, 0, -106), Vector3.new(-61.35, 0, -106), Vector3.zAxis },
		{ Vector3.new(-52.65, 0, -106), Vector3.new(-40, 0, -106), Vector3.zAxis },
		{ Vector3.new(-40, 0, -106), Vector3.new(-40, 0, -89.35), -Vector3.xAxis },
		{ Vector3.new(-40, 0, -78.65), Vector3.new(-40, 0, -76), -Vector3.xAxis },
		{ Vector3.new(-70, 0, -76), Vector3.new(-40, 0, -76), -Vector3.zAxis },
		{ Vector3.new(-70, 0, -106), Vector3.new(-70, 0, -76), Vector3.xAxis },
	}
do
	local mid, len, n = (w[1] + w[2]) / 2, (w[2] - w[1]).Magnitude, w[3]
	local along = (w[2] - w[1]).Unit
	local function strip(name: string, y: number, h: number, depth: number)
		local size = Vector3.new(
			math.abs(along.X) * len + math.abs(n.X) * depth,
			h,
			math.abs(along.Z) * len + math.abs(n.Z) * depth
		)
		part(name, size, CFrame.new(mid + n * depth / 2 + Vector3.yAxis * y), M.Concrete, L4, "FFFFFF")
	end
	strip("Skirting", -99.8, 0.4, 0.12)
	strip("BandLine", -95.94, 0.14, 0.07)
end

section("3_DoorFrames") -- steel linings within 0.15 of the jambs: foreground frame, no loss of opening
local FRAME, PAINT = "5A6258", "UNS_L7_PaintedSteel"
for _, z in { -88.93, -79.07 } do
	part("E_Jamb", Vector3.new(2.1, 10, 0.14), at(-39, -95, z), M.Metal, PAINT, FRAME)
end
part("E_Head", Vector3.new(2.1, 0.14, 10), at(-39, -90.07, -84), M.Metal, PAINT, FRAME)
for _, z in { -89.17, -78.83 } do
	part("E_Arch", Vector3.new(0.12, 10.35, 0.36), at(-40.06, -94.82, z), M.Metal, PAINT, FRAME)
end
part("E_ArchHead", Vector3.new(0.12, 0.36, 10.7), at(-40.06, -89.82, -84), M.Metal, PAINT, FRAME)
part("E_Threshold", Vector3.new(2, 0.03, 9.7), at(-39, -99.985, -84), M.Metal, STEEL, "484848")
for _, x in { -60.93, -53.07 } do
	part("N_Jamb", Vector3.new(0.14, 10, 2.1), at(x, -95, -107), M.Metal, PAINT, FRAME)
end
part("N_Head", Vector3.new(8, 0.14, 2.1), at(-57, -90.07, -107), M.Metal, PAINT, FRAME)
for _, x in { -61.17, -52.83 } do
	part("N_Arch", Vector3.new(0.36, 10.35, 0.12), at(x, -94.82, -105.94), M.Metal, PAINT, FRAME)
end
part("N_ArchHead", Vector3.new(8.7, 0.36, 0.12), at(-57, -89.82, -105.94), M.Metal, PAINT, FRAME)
part("N_Threshold", Vector3.new(7.7, 0.03, 2), at(-57, -99.985, -107), M.Metal, STEEL, "484848")

section("4_TransformerFeeds") -- T1 is wired to the south tray; T2's job was left one tray length short
local turn = CFrame.Angles(0, -math.pi / 2, 0)
local across = CFrame.Angles(0, math.pi / 2, 0)
clone("TrayNorth_1", nil, at(-60, -85.4, -79.35) * turn)
clone("TrayHanger_North", nil, at(-60, -84.91, -80.9) * across)
mesh(
	"T1_Cables",
	71098784459713,
	Vector3.new(2.6089, 7.8015, 2.0745),
	Vector3.new(-60, -88.9256, -80.9284),
	M.Rubber,
	"",
	"33363A"
)
mesh("T1_Lugs", 105009083243051, Vector3.new(2.63, 0.3, 0.23), Vector3.new(-60, -92.8, -80.3), M.Metal, STEEL, "484848")
-- T2: tray run, then a hanger with no tray on it; the feeds are slung over that hanger, their ends taped off above bare
-- bushings; the missing tray length rests on its edge against the radiator, inside T2's own collider footprint
clone("TrayNorth_1", nil, at(-46.1, -85.4, -93.6) * turn)
clone("TrayHanger_North", nil, at(-46.1, -84.91, -95) * across)
clone("TrayHanger_North", nil, at(-46.1, -84.91, -98.2) * across)
mesh(
	"T2_Cables",
	113148569686295,
	Vector3.new(1.5372, 4.2537, 5.3527),
	Vector3.new(-46.4621, -87.2969, -97.1565),
	M.Rubber,
	"",
	"33363A"
)
mesh(
	"T2_TapedEnds",
	81809071669068,
	Vector3.new(1.0017, 1.0907, 1.0474),
	Vector3.new(-46.7811, -88.9807, -99.3493),
	M.SmoothPlastic,
	"",
	"57534A"
)
clone("TrayNorth_1", "TrayNorth_1_Tray", at(-49.965, -99.385, -99.2) * CFrame.Angles(0, 0, math.rad(86)) * turn)

section("5_FloorMarking") -- worn keep-clear lines, only at the two interactive objectives
local wear = Random.new(73) -- fixed seed: the same scuffs every time
local function line(x1: number, z1: number, x2: number, z2: number)
	local a, b = Vector3.new(x1, -99.985, z1), Vector3.new(x2, -99.985, z2)
	local len, dir, t = (b - a).Magnitude, (b - a).Unit, 0
	while t < len do -- dashes of different fade; about one in six is walked away
		local d = math.min(wear:NextNumber(0.45, 1.5), len - t)
		local fade, gone = wear:NextNumber(0.5, 0.82), wear:NextNumber() < 0.17
		if not gone and d > 0.15 then
			local w = wear:NextNumber(0.17, 0.24)
			local size = Vector3.new(if dir.X ~= 0 then d else w, 0.02, if dir.Z ~= 0 then d else w)
			part("KeepClear", size, CFrame.new(a + dir * (t + d / 2)), M.Concrete, "", "7C6A3A").Transparency = fade
		end
		t += d + wear:NextNumber(0, 0.12)
	end
end
line(-68.6, -95.6, -65.2, -95.6) -- JB-2
line(-65.2, -95.6, -65.2, -86.4)
line(-68.6, -86.4, -65.2, -86.4)
line(-68.4, -77.8, -68.4, -80.8) -- SG-1 and the main breaker
line(-68.4, -80.8, -63.6, -80.8)

section("6_EastWallBoard") -- lighting distribution board: the fluorescents and the passage lamp get a source
part("Board", Vector3.new(0.14, 2.4, 1.8), at(-40.07, -94.2, -93.8), M.Metal, "UNS_L7_PaintedSteel", "4A5548")
part("BoardDoor", Vector3.new(0.02, 2.1, 1.5), at(-40.15, -94.2, -93.8), M.Metal, "UNS_L7_PaintedSteel", "566253")
clone("JunctionBox", "JunctionBox_Warning", at(-40.17, -93.9, -93.8) * across)
for _, z in { -94.25, -93.35 } do
	rod("Conduit", Vector3.new(-40.065, -93, z), Vector3.new(-40.065, -84, z), 0.25, M.Metal, GALV, "7A7A7A")
end

section("7_PipeEnds") -- flanges where pipes meet walls, and a valve that belongs to its pipe
clone("Flange_WallW", nil, at(-40.14, -87.6, -105.05))
clone("Flange_WallW", nil, at(-37.78, -89, -80.2), 0.8)
clone("Flange_WallW", nil, at(-16.22, -89, -80.2), 0.8)
-- the valve sits in line on the overhead pipe, above every walking camera; its branch runs down tight to the wall
local PIPE = "6E675E"
mesh(
	"Valve_Body",
	139999519222255,
	Vector3.new(1.58, 1.24, 2.03),
	Vector3.new(-30, -89, -80.595),
	M.Metal,
	STEEL,
	"565656"
)
mesh(
	"Valve_Wheel",
	137473690442731,
	Vector3.new(1.04, 1.0139, 0.14),
	Vector3.new(-30, -89, -81.44),
	M.Metal,
	"UNS_L7_PaintedSteel",
	"6A3A32"
)
rod("Tee", Vector3.new(-31.95, -89, -80.2), Vector3.new(-31.45, -89, -80.2), 0.96, M.Metal, STEEL, "565656")
rod("Branch", Vector3.new(-31.7, -89, -80.2), Vector3.new(-31.7, -89, -79.0), 0.25, M.Metal, GALV, PIPE)
rod("Riser", Vector3.new(-31.7, -88.88, -79.065), Vector3.new(-31.7, -100, -79.065), 0.25, M.Metal, GALV, PIPE)
for _, y in { -91.2, -94.6, -98 } do
	part("RiserClamp", Vector3.new(0.62, 0.13, 0.19), at(-31.7, y, -79.095), M.Metal, STEEL, "484848")
end
rod("FloorCollar", Vector3.new(-31.7, -99.94, -79.3), Vector3.new(-31.7, -100, -79.3), 0.58, M.Metal, STEEL, "484848")

root.Parent = room
local count = {}
for _, f in root:GetChildren() do
	count[f.Name] = #f:GetChildren()
end
return count
