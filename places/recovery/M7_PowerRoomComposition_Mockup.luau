--!strict
-- #073 PowerRoom composition MOCKUP. NOT APPROVED, NOT IN M7_WORKING: run only on a disposable copy
-- (places/UNSEALED_M7_P3_COMPOSITION_EXPERIMENT.rbxl), Edit mode, through Studio MCP execute_luau or the command bar.
-- Everything lives in one folder, PowerRoom.MOCKUP_073: primitives plus clones of already uploaded kit meshes, no new
-- asset, no light, no collider. REVERT = true removes the folder and shows the original valve disc again.
local REVERT = false

local room = workspace.Facility.Rooms.PowerRoom
local kit, props = room.Kit, room.Props
local old = room:FindFirstChild("MOCKUP_073")
if old then
	old:Destroy()
end
props.ValveWheel.Transparency = if REVERT then 0 else 1
if REVERT then
	return "mockup removed"
end

local root = Instance.new("Folder")
root.Name = "MOCKUP_073"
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

section("4_TransformerFeeds") -- T1 wired to the south tray; T2's new tray stops one length short, cables hang unterminated
local function cable(a: Vector3, b: Vector3, c: Vector3, d: Vector3)
	local last = a
	for i = 1, 8 do
		local t = i / 8
		local p = a * (1 - t) ^ 3 + b * 3 * t * (1 - t) ^ 2 + c * 3 * t ^ 2 * (1 - t) + d * t ^ 3
		rod("Cable", last, p, 0.17, M.Rubber, "", "33363A")
		last = p
	end
end
local turn = CFrame.Angles(0, -math.pi / 2, 0)
clone("TrayNorth_1", nil, at(-60, -85.4, -79.35) * turn)
clone("TrayHanger_North", nil, at(-60, -84.91, -80.9) * CFrame.Angles(0, math.pi / 2, 0))
for i = -1, 1 do
	local foot = Vector3.new(-60 + i * 1.2, -92.95, -80.3)
	local top = Vector3.new(-60 + i * 0.32, -85.4, -80.6)
	cable(foot, foot + Vector3.new(i * 0.25, 2.6, 0), top - Vector3.new(0, 3.2, 0), top)
end
clone("TrayNorth_1", nil, at(-46.1, -85.4, -93.6) * turn)
clone("TrayHanger_North", nil, at(-46.1, -84.91, -95) * CFrame.Angles(0, math.pi / 2, 0))
for i = -1, 1 do
	local top = Vector3.new(-46.1 + i * 0.3, -85.3, -95.2)
	local tip = Vector3.new(-46.5 + i * 0.55, -90.6 - i * 0.45, -97.2 - i * 0.35)
	cable(top, top + Vector3.new(0, 0.1, -1.6), tip + Vector3.new(0, 2.8, -0.2), tip)
	rod("TapedEnd", tip + Vector3.yAxis * 0.1, tip - Vector3.yAxis * 0.35, 0.21, M.SmoothPlastic, "", "57534A")
end
-- the missing length leans against the E wall, ready to hang
clone(
	"TrayNorth_1",
	"TrayNorth_1_Tray",
	at(-40.42, -98.02, -97.4)
		* turn
		* CFrame.Angles(math.rad(-8), 0, 0)
		* CFrame.Angles(0, 0, math.pi / 2)
		* CFrame.Angles(math.pi / 2, 0, 0)
)

section("5_FloorMarking") -- worn keep-clear lines, only at the two interactive objectives
local function line(x1: number, z1: number, x2: number, z2: number)
	local size = Vector3.new(math.max(math.abs(x2 - x1), 0.25), 0.02, math.max(math.abs(z2 - z1), 0.25))
	part("KeepClear", size, at((x1 + x2) / 2, -99.985, (z1 + z2) / 2), M.Concrete, "", "7C6A3A").Transparency = 0.5
end
line(-68.6, -95.6, -65.4, -95.6) -- JB-2, with two worn gaps
line(-65.2, -95.7, -65.2, -92.6)
line(-65.2, -92, -65.2, -87.4)
line(-65.2, -86.9, -65.2, -86.3)
line(-68.6, -86.4, -65.4, -86.4)
line(-68.4, -77.8, -68.4, -80.6) -- SG-1 and the main breaker
line(-68.5, -80.8, -65.8, -80.8)
line(-65.3, -80.8, -63.6, -80.8)

section("6_EastWallBoard") -- lighting distribution board: the fluorescents and the passage lamp get a source
part("Board", Vector3.new(0.19, 2.4, 1.8), at(-40.095, -94.2, -93.8), M.Metal, "UNS_L7_PaintedSteel", "4A5548")
part("BoardDoor", Vector3.new(0.02, 2.1, 1.5), at(-40.2, -94.2, -93.8), M.Metal, "UNS_L7_PaintedSteel", "566253")
clone("JunctionBox", "JunctionBox_Warning", at(-40.215, -93.9, -93.8) * CFrame.Angles(0, math.pi / 2, 0))
for _, z in { -94.25, -93.35 } do
	rod("Conduit", Vector3.new(-40.16, -93, z), Vector3.new(-40.16, -84, z), 0.3, M.Metal, GALV, "7A7A7A")
end

section("7_PipeEnds") -- flanges where pipes meet walls, and a valve that belongs to its pipe
clone("Flange_WallW", nil, at(-40.14, -87.6, -105.05))
clone("Flange_WallW", nil, at(-37.78, -89, -80.2), 0.8)
clone("Flange_WallW", nil, at(-16.22, -89, -80.2), 0.8)
local PIPE = "6E675E"
rod("Branch", Vector3.new(-30, -89, -80.2), Vector3.new(-30, -89, -79.25), 0.36, M.Metal, GALV, PIPE)
rod("Riser", Vector3.new(-30, -88.82, -79.25), Vector3.new(-30, -100, -79.25), 0.36, M.Metal, GALV, PIPE)
for _, y in { -93.5, -94.5 } do
	clone("Flange_WallW", nil, at(-30, y, -79.25) * CFrame.Angles(0, 0, math.pi / 2), 0.42)
end
part("ValveBody", Vector3.new(0.55, 0.8, 0.5), at(-30, -94, -79.27), M.Metal, STEEL, "484848")
rod("Stem", Vector3.new(-30, -94, -79.4), Vector3.new(-30, -94, -79.95), 0.14, M.Metal, STEEL, "484848")
local hub = Vector3.new(-30, -94, -79.85)
for i = 0, 15 do
	local a, b = i * math.pi / 8, (i + 1) * math.pi / 8
	local p, q =
		hub + Vector3.new(math.cos(a), math.sin(a), 0) * 0.68, hub + Vector3.new(math.cos(b), math.sin(b), 0) * 0.68
	rod("Rim", p, q + (q - p).Unit * 0.03, 0.15, M.Metal, "UNS_L7_PaintedSteel", "6A3A32")
	if i % 4 == 2 then
		rod(
			"Spoke",
			hub,
			hub + Vector3.new(math.cos(a), math.sin(a), 0) * 0.66,
			0.1,
			M.Metal,
			"UNS_L7_PaintedSteel",
			"6A3A32"
		)
	end
end
rod("Hub", hub - Vector3.zAxis * 0.1, hub + Vector3.zAxis * 0.1, 0.3, M.Metal, STEEL, "484848")

root.Parent = room
local count = {}
for _, f in root:GetChildren() do
	count[f.Name] = #f:GetChildren()
end
return count
