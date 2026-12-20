--!strict
-- #075B MainCorridor and ServiceTunnel art, production (owner authorised 2026-12-20). Edit mode, command bar or Studio
-- MCP execute_luau, on a place with the approved PowerRoom (#074) and #075A scripts. Needs access to the owner's
-- private assets (user 9225283024); IDs: assets/blender/kit/upload_inventory_075B.json.
-- New art lives in <Room>.Art075B (visual only: no collider, query, touch, light, prompt or script). Graybox parts keep
-- Material, Size, CFrame and colliders; only MaterialVariant, Color, Transparency, light values and the two column
-- SurfaceGuis change, and each original value is kept as an attribute "B075_<Property>" on the changed instance.
-- Idempotent: every run reverts first. REVERT = true restores the exact #075A state, attributes included.
-- Reads PowerRoom.Kit and PowerRoom.Composition as clone sources and never changes them.
local REVERT = false
local APPLY = { MainCorridor = true, ServiceTunnel = true } -- rooms to build; the revert always covers both

local AssetService = game:GetService("AssetService")
local MaterialService = game:GetService("MaterialService")
local R = workspace.Facility.Rooms
local V, C, A = Vector3.new, CFrame.new, CFrame.Angles
local Mat = Enum.Material
local PI = math.pi
local TAG = "B075_"

-- MaterialVariant: name, BaseMaterial, StudsPerTile, pattern, colour, normal, roughness
-- Damp concrete tiles at 11 (the tunnel wall height): at 8 the next tile's stains start again as stubs at the floor.
-- It uses the L1 roughness: its own map (103844102055372) turns each stain into a bright, square-topped highlight at a lamp.
local VARIANTS = {
	{
		"UNS_L1D_DampConcrete",
		Mat.Concrete,
		11,
		Enum.MaterialPattern.Regular,
		100560557366155,
		123585560952215,
		97288152846907,
	},
	{
		"UNS_L9_AgedSteamPipe",
		Mat.CorrodedMetal,
		4,
		Enum.MaterialPattern.Organic,
		93292782925811,
		139766883003237,
		123977213273937,
	},
}
local ATLAS_COLOR, ATLAS_ROUGH = 103090999938625, 87009713963576
-- GUI copy of the column signs and arrow, same pixels (mat_field.py GUI_CROPS; rects: gui_crops.json)
local SIGNS_GUI = 92869386357802
local MESH = {
	Elbow90 = 122207314184096,
	Elbow45 = 87028364236825,
	CabShell = 122018137786906,
	CabGear = 72529061735567,
	CabBare = 104253766433080,
	CabDoor = 101183348189016,
	GaugeBoard = 118395670871902,
	GaugeBare = 131996076223596,
	GaugeFace = 73054820974944,
	arrow = 122711808435670,
	contact_strip = 135737498985475,
	damp_base = 120694322836380,
	floor_spot = 77599149813470,
	floor_tracks = 133111115855994,
	leak_joint = 84716735073539,
	leak_run = 77556811451395,
	rust_run = 94724645898945,
	sign_freight_elevator = 95364326238708,
	sign_power_room = 137272125237211,
	sign_security_antechamber = 140293168671615,
	sign_vault_chamber = 86673962995776,
}

local function uri(id: number): string
	return "rbxassetid://" .. id
end

-- revert first, always
for _, name in { "MainCorridor", "ServiceTunnel" } do
	local room = R[name]
	local old = room:FindFirstChild("Art075B")
	if old then
		old:Destroy()
	end
	for _, d in room:GetDescendants() do
		for k, v in d:GetAttributes() do
			if k:sub(1, #TAG) == TAG then
				(d :: any)[k:sub(#TAG + 1)] = v
				d:SetAttribute(k, nil)
			end
		end
	end
end
for _, v in VARIANTS do
	local mv = MaterialService:FindFirstChild(v[1] :: string)
	if mv then
		mv:Destroy()
	end
end
if REVERT then
	return "reverted"
end
for _, v: any in VARIANTS do
	local mv = Instance.new("MaterialVariant")
	mv.Name, mv.BaseMaterial, mv.StudsPerTile, mv.MaterialPattern = v[1], v[2], v[3], v[4]
	mv.ColorMap, mv.NormalMap, mv.RoughnessMap = uri(v[5]), uri(v[6]), uri(v[7])
	mv.Parent = MaterialService
end

local group: Instance
local roots: { [string]: Folder } = {}

local function section(room: string, name: string)
	local f = Instance.new("Folder")
	f.Name, f.Parent = name, roots[room]
	group = f
end

local function set(i: any, props: { [string]: any })
	for k, v in props do
		if i:GetAttribute(TAG .. k) == nil then
			i:SetAttribute(TAG .. k, i[k])
		end
		i[k] = v
	end
end

local function hide(i: Instance)
	set(i, { Transparency = 1 })
end

local function fin(p: BasePart): BasePart
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
	p.Parent = group
	return p
end

type Look = { any } -- material, variant, colour
local GALV: Look = { Mat.Metal, "UNS_L7_GalvanisedSteel", "7a7a7a" }
local BARE: Look = { Mat.Metal, "UNS_L7_BareSteel", "484848" }
local STEAM: Look = { Mat.CorrodedMetal, "UNS_L9_AgedSteamPipe", "ffffff" }
local PIER: Look = { Mat.Concrete, "UNS_L1_FormworkConcrete", "c2c4be" }
local LINE: Look = { Mat.Concrete, "UNS_L4_CeilingConcrete", "5a5a5a" }
local function paint(hex: string): Look
	return { Mat.Metal, "UNS_L7_PaintedSteel", hex }
end

local function part(name: string, size: Vector3, cf: any, s: Look): Part
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame = name, size, if typeof(cf) == "Vector3" then C(cf) else cf
	p.Material, p.MaterialVariant, p.Color = s[1], s[2], Color3.fromHex(s[3])
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	return fin(p) :: Part
end

local function rod(name: string, a: Vector3, b: Vector3, d: number, s: Look)
	local cf = CFrame.lookAt((a + b) / 2, b, if math.abs((b - a).Unit.Y) > 0.99 then Vector3.xAxis else Vector3.yAxis)
	part(name, V((b - a).Magnitude, d, d), cf * A(0, PI / 2, 0), s).Shape = Enum.PartType.Cylinder
end

local templates: { [number]: MeshPart } = {}
local function newMesh(key: string): MeshPart
	local id = MESH[key]
	if not templates[id] then
		templates[id] = AssetService:CreateMeshPartAsync(Content.fromAssetId(id), {
			CollisionFidelity = Enum.CollisionFidelity.Box, -- visual only: never collides or queries
			RenderFidelity = Enum.RenderFidelity.Automatic,
		})
	end
	local p = templates[id]:Clone()
	p.Name = key
	return p
end

local function solid(key: string, cf: CFrame, centre: Vector3, scale: number, s: Look): BasePart
	local p = newMesh(key)
	p.Size *= scale
	p.CFrame = cf * C(centre * scale)
	p.Material, p.MaterialVariant, p.Color = s[1], s[2], Color3.fromHex(s[3])
	return fin(p)
end

-- flat atlas detail on a surface with normal n, 0.02 off it. fade = part transparency on top of the texture's own alpha
local function detail(
	key: string,
	pos: Vector3,
	n: Vector3,
	w: number?,
	h: number?,
	fade: number?,
	tint: string?,
	roll: number?,
	up: Vector3?
)
	local p = newMesh(key)
	p.Size = V(w or p.Size.X, h or p.Size.Y, p.Size.Z)
	p.CFrame = CFrame.lookAt(pos + n * 0.02, pos + n, up or Vector3.yAxis) * A(0, 0, roll or 0)
	p.Transparency = fade or 0
	local sa = Instance.new("SurfaceAppearance")
	sa.AlphaMode = Enum.AlphaMode.Transparency
	sa.Color = Color3.fromHex(tint or "ffffff")
	sa.ColorMap, sa.RoughnessMap = uri(ATLAS_COLOR), uri(ATLAS_ROUGH)
	sa.Parent = p
	fin(p)
end

-- pipe run with the welded elbow mesh (0.9 studs wide at scale 1) at each 90 or 45 degree corner
local function run(name: string, pts: { Vector3 }, d: number, s: Look)
	local k = d / 0.9
	local from = pts[1]
	for i = 2, #pts do
		local dir = (pts[i] - pts[i - 1]).Unit
		local to = pts[i]
		if i < #pts then
			local nxt = (pts[i + 1] - pts[i]).Unit
			local square = dir:Dot(nxt) < 0.1
			local t = 1.35 * k * (if square then 1 else math.tan(PI / 8))
			local side = (nxt - dir * nxt:Dot(dir)).Unit
			to = pts[i] - dir * t
			local cf = CFrame.fromMatrix(to, -dir, side:Cross(-dir), side) -- the mesh enters along its -X and turns to its +Z
			if square then
				solid("Elbow90", cf, V(-0.9195, 0, 0.4305), k, s)
			else
				solid("Elbow45", cf, V(-0.6382, 0, 0.1165), k, s)
			end
			if (to - from).Magnitude > 0.05 then
				rod(name, from, to, d, s)
			end
			from = pts[i] + nxt * t
		elseif (to - from).Magnitude > 0.05 then
			rod(name, from, to, d, s)
		end
	end
end

local K, COMP = R.PowerRoom.Kit, R.PowerRoom.Composition
local function kit(model: string, piece: string, refPiece: string, cf: CFrame, scale: Vector3?, s: Look?): BasePart
	local src = K[model]
	local ref, p = src[model .. "_" .. refPiece], src[model .. "_" .. piece]
	local rel = ref.CFrame:ToObjectSpace(p.CFrame)
	local n = p:Clone()
	local k = scale or Vector3.one
	n.Size = p.Size * k
	n.CFrame = cf * C(rel.Position * k) * rel.Rotation
	if s then
		if s[2] then
			n.Material, n.MaterialVariant = s[1], s[2]
		end
		n.Color = Color3.fromHex(s[3])
		local sa = n:FindFirstChildOfClass("SurfaceAppearance")
		if sa then
			sa.Color = Color3.fromHex(s[3])
		end
	end
	return fin(n)
end

local function flange(pos: Vector3, axis: string, d: number, s: Look)
	kit(
		"Flange_-47.6",
		"Flange",
		"Flange",
		if axis == "z" then C(pos) * A(0, PI / 2, 0) else C(pos),
		Vector3.one * d,
		s
	)
end

local function cage(L: any, cf: CFrame, s: number)
	hide(L.Housing)
	hide(L.Lens)
	kit("CageLamp_PassageLamp", "Housing", "Housing", cf, Vector3.one * s)
	local lens = kit("CageLamp_PassageLamp", "Lens", "Housing", cf, Vector3.one * s)
	if L.Lens.Material == Mat.Neon then
		lens.Color = L.Lens.Color
	else
		lens.Material, lens.Color = Mat.SmoothPlastic, Color3.fromHex("2c2e2c") -- dead lamp
	end
end

-- the PowerRoom datum: painted band to 4 studs and a dark line above it, same height in every room
local BT = K.Band_N1.Position.Y + K.Band_N1.Size.Y / 2
local function band(mid: Vector3, n: Vector3, len: number, hex: string)
	local along = math.abs(n.X) > 0.5
	local y = (BT - 100) / 2
	part(
		"Band",
		if along then V(0.06, BT + 100, len) else V(len, BT + 100, 0.06),
		V(mid.X, y, mid.Z) + n * 0.01,
		{ Mat.Concrete, "UNS_L2_PaintedBand", hex }
	)
	part(
		"BandLine",
		if along then V(0.1, 0.14, len) else V(len, 0.14, 0.1),
		V(mid.X, BT + 0.07, mid.Z) + n * 0.01,
		LINE
	)
end

local function shell(room: string, wall: string, wallHex: string, floorHex: string, ceilHex: string)
	for _, p in R[room].Shell:GetChildren() do
		if p.Name:find("Floor") then
			set(p, { MaterialVariant = "UNS_L3_WornFloor", Color = Color3.fromHex(floorHex) })
		elseif p.Name:find("Ceiling") then
			set(p, { MaterialVariant = "UNS_L4_CeilingConcrete", Color = Color3.fromHex(ceilHex) })
		else
			set(p, { MaterialVariant = wall, Color = Color3.fromHex(wallHex) })
		end
	end
end

local function recolour(p: Instance, variant: string, hex: string)
	set(p, { MaterialVariant = variant, Color = Color3.fromHex(hex) })
end
local function tune(m: Instance, props: { [string]: number })
	set(assert(m:FindFirstChildWhichIsA("Light", true)), props)
end

local EAST, WEST, NORTH, SOUTH, UP = V(1, 0, 0), V(-1, 0, 0), V(0, 0, -1), V(0, 0, 1), Vector3.yAxis
local yaw = A(0, PI / 2, 0)

local function corridor()
	local MC: any = R.MainCorridor
	local P, L = MC.Props, MC.Lights
	local J = P.Junction
	local COLD = "c9d9ea"
	section("MainCorridor", "1_Shell")
	shell("MainCorridor", "UNS_L1_FormworkConcrete", "ffffff", "ffffff", "ffffff")
	for _, d in P.Structure:GetChildren() do
		recolour(d, "UNS_L1_FormworkConcrete", "e6ecf2")
	end
	for _, x in { -1, 1 } do
		band(V(6 * x, 0, -42), V(-x, 0, 0), 52, COLD)
		for z = -20, -60, -8 do
			part(
				"PierBand",
				V(1.06, BT + 100, 1.28),
				V(5.5 * x, (BT - 100) / 2, z),
				{ Mat.Concrete, "UNS_L2_PaintedBand", "c0d0e0" }
			)
			part("PierLine", V(1.1, 0.14, 1.32), V(5.5 * x, BT + 0.07, z), LINE)
		end
	end
	for _, w: any in
		{
			{ V(-10, 0, -70), NORTH, 8 },
			{ V(10, 0, -70), NORTH, 8 },
			{ V(-9.5, 0, -98), SOUTH, 9 },
			{ V(9.5, 0, -98), SOUTH, 9 },
			{ V(-14, 0, -93.5), EAST, 9 },
			{ V(-14, 0, -74.5), EAST, 9 },
			{ V(14, 0, -92.5), WEST, 11 },
			{ V(14, 0, -75.5), WEST, 11 },
		}
	do
		band(w[1], w[2], w[3], COLD)
	end

	section("MainCorridor", "2_Services")
	recolour(P.Pipes.PipeLow, STEAM[2], STEAM[3])
	recolour(P.Pipes.PipeHigh, GALV[2], GALV[3])
	recolour(P.Pipes.PipeConduit, BARE[2], BARE[3])
	for z = -20, -60, -8 do
		part("Trapeze", V(2.1, 0.12, 0.3), V(-4.2, -90.17, z), BARE) -- both brackets grow out of the pilaster
		part("TrayBar", V(1.7, 0.12, 0.3), V(4.3, -89.62, z), BARE)
	end
	for _, z in { -24, -40, -56, -67.6 } do
		flange(V(-4.6, -89.7, z), "z", 0.8, STEAM)
	end
	run("SteamMain", {
		V(-4.6, -89.7, -68),
		V(-4.6, -89.7, -71.3),
		V(-13, -89.7, -71.3),
		V(-13, -89.7, -76),
		V(-13, -89, -76.7),
		V(-13, -89, -80.2),
		V(-16, -89, -80.2),
	}, 0.8, STEAM)
	flange(V(-9, -89.7, -71.3), "x", 0.8, STEAM)
	flange(V(-14.15, -89, -80.2), "x", 0.8, STEAM)
	local function tray(cf: CFrame, len: number)
		kit("TrayMain_0", "Tray", "Tray", cf, V(len / 8, 1, 1))
		kit("TrayMain_0", "Cables", "Tray", cf, V(len / 8, 1, 1))
	end
	for i = 0, 5 do -- z -16 to -71.2, under the junction lintel
		tray(C(4.3, -89.4, -16 - 9.2 * (i + 0.5)) * yaw, 9.2)
	end
	tray(C(4.3, -88.5, -71.2) * yaw * A(0, 0, PI / 2), 1.9)
	for i = 0, 2 do -- to the wall above the vault route
		tray(C(4.3, -87.6, -71.1 - 8.97 * (i + 0.5)) * yaw, 8.97)
	end
	for _, z in { -78, -88 } do
		rod("TrayRod", V(3.6, -84, z), V(3.6, -87.8, z), 0.1, BARE)
		rod("TrayRod", V(5, -84, z), V(5, -87.8, z), 0.1, BARE)
	end
	for _, p in J:GetChildren() do
		if p.Name == "CrossPipe" or p.Name == "RecessPipe" then
			local s = if p.Material == Mat.Metal then GALV else STEAM
			recolour(p, s[2], s[3])
		elseif p.Name == "Column" then
			recolour(p, "UNS_L1_FormworkConcrete", "e6ecf2")
		elseif p.Name == "ColumnCollar" then
			recolour(p, BARE[2], "5a5a5a")
		elseif p.Name:find("Bulkhead") then
			recolour(p, "UNS_L7_PaintedSteel", "6e3028")
		elseif p.Name == "DoorLeafOpen" then
			recolour(p, "UNS_L7_PaintedSteel", "49525a")
		end
	end
	local FRAME = paint("3a4248") -- the open leaf: framed steel door, hinges on the doorway side
	for _, z in { -78.77, -74.23 } do
		part("LeafStile", V(0.08, 9, 0.45), V(-13.56, -95.5, z), FRAME)
	end
	for _, y in { -91.22, -95.2, -99.78 } do
		part("LeafRail", V(0.08, 0.45, 4.1), V(-13.56, y, -76.5), FRAME)
	end
	local IRON: Look = { Mat.Metal, "UNS_L7_BareSteel", "6a6a6a" }
	for _, y in { -92.6, -98.4 } do
		rod("LeafHinge", V(-13.56, y - 0.45, -78.98), V(-13.56, y + 0.45, -78.98), 0.24, IRON)
	end
	rod("LeafPull", V(-13.46, -95.95, -74.6), V(-13.46, -94.45, -74.6), 0.12, IRON)

	section("MainCorridor", "3_Cabinets")
	for _, p in P:GetChildren() do
		if p.Name:find("^Cabinet") then
			hide(p)
		end
	end
	for _, z in { -24, -56 } do
		local cf = C(5.654, -96.35, z) * yaw
		kit("Switchgear_1", "Body", "Body", cf, nil, { nil, nil, "8d9bab" })
		kit("Switchgear_1", "Trim", "Body", cf)
		kit("Switchgear_1", "Face", "Body", cf, nil, { nil, nil, "7d7a6e" }) -- dials must stay darker than the Listener
	end
	local open = C(6, -100, -40) * yaw -- the stripped cabinet under the dead tube, door folded flat on the pilaster
	solid("CabShell", open, V(0, 3.25, -0.5), 1, paint("5c6873"))
	solid("CabGear", open, V(0.0183, 3.8952, -0.385), 1, { Mat.SmoothPlastic, "", "1c1d1e" })
	solid("CabBare", open, V(-0.1767, 3.8, -0.536), 1, BARE)
	solid("CabDoor", open, V(-3.2, 3.32, -1.095), 1, paint("5c6873"))
	for _, z in { -24, -40, -56 } do
		for _, dz in { -0.8, 0.8 } do
			rod("Drop", V(5.91, -93.4, z + dz), V(5.91, -89.4, z + dz), 0.18, GALV)
			rod("DropIn", V(5.98, -89.4, z + dz), V(4.85, -89.4, z + dz), 0.18, GALV)
		end
	end

	section("MainCorridor", "4_Fixtures")
	for _, n in { "Tube1", "Tube2Dead", "Tube3", "FarEndColdSource" } do
		local t = L[n]
		hide(t.Housing)
		hide(t.Lens)
		local dead = n == "Tube2Dead"
		local cf = C(t.Housing.Position - V(0, 0.12, 0)) * (if n == "FarEndColdSource" then C() else yaw)
		if dead then
			cf = C(0, -88.62, -40) * A(math.rad(9), 0, 0) * yaw -- hangs from one end
			rod("Lead", V(0.1, -88, -42.6), V(0, -89, -42.9), 0.07, { Mat.Rubber, "", "1c1d1e" })
		end
		kit("Fluorescent_-89", "Housing", "Housing", cf, V(1.55, 1.3, 1.2))
		local lens = kit("Fluorescent_-89", "Lens", "Housing", cf, V(1.55, 1.3, 1.2))
		lens.Color = t.Lens.Color
		if dead then
			lens.Material = Mat.Glass
		end
	end
	cage(L.JunctionCageLamp, C(0, -88.3, -84) * A(-PI / 2, 0, 0), 1.9)
	cage(L.ContainmentLamp, C(6.6, -91.9, -97.7) * A(0, PI, 0), 1.1)

	section("MainCorridor", "5_Details")
	local INK, WORN = "ffffff", 0 -- the atlas ink is mid grey: full tint keeps it readable between the tubes
	detail("sign_power_room", V(-6, -93, -32.6), EAST, nil, nil, WORN, INK)
	detail("arrow", V(-6, -93, -34.75), EAST, nil, nil, WORN, INK)
	detail("sign_vault_chamber", V(-6, -94.75, -32.6), EAST, nil, nil, WORN, INK)
	detail("arrow", V(-6, -94.75, -34.75), EAST, nil, nil, WORN, INK)
	detail("sign_freight_elevator", V(6, -93, -46.5), WEST, nil, nil, WORN, INK)
	detail("arrow", V(6, -94.4, -45.5), WEST, nil, nil, WORN, INK)
	detail("sign_vault_chamber", V(-8.9, -93.6, -98), SOUTH, nil, nil, WORN, INK)
	detail("arrow", V(-6.6, -93.6, -98), SOUTH, nil, nil, WORN, INK)
	-- The two column signs keep their place and meaning. On a SurfaceGui, not the mesh detail: the grey ink has to stay
	-- readable on the shaded column. LightInfluence 0.7 matches the graybox text there at Level 21 (luma 54 to 52).
	-- Its own small image: a GUI image is held uncompressed and whole, so the 1024 atlas here cost 5.1 MB.
	for _, p in J:GetChildren() do
		if p.Name == "Stencil" then
			set(p:FindFirstChildOfClass("SurfaceGui"), { Enabled = false })
			local vault = p.Position.X > 0
			local board = part("ColumnSign", V(2.7, 2.48, 0.05), V(p.Position.X, -93.727, p.Position.Z), PIER)
			board.Transparency = 1
			local gui = Instance.new("SurfaceGui")
			gui.Face, gui.LightInfluence = Enum.NormalId.Back, 0.7
			gui.SizingMode, gui.PixelsPerStud = Enum.SurfaceGuiSizingMode.PixelsPerStud, 100
			local function image(name: string, offset: Vector2, rect: Vector2, size: UDim2, y: number, roll: number)
				local i = Instance.new("ImageLabel")
				i.Name, i.BackgroundTransparency, i.Image = name, 1, uri(SIGNS_GUI)
				i.ImageRectOffset, i.ImageRectSize, i.ImageColor3 = offset, rect, Color3.fromHex("fff2d9")
				i.AnchorPoint, i.Position = Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, y)
				i.Size, i.Rotation, i.Parent = size, roll, gui
			end
			local sign = if vault then Vector2.new(8, 176) else Vector2.new(8, 8)
			image("Sign", sign, Vector2.new(288, 152), UDim2.fromOffset(270, 142), 0, 0)
			image(
				"Arrow",
				Vector2.new(312, 176),
				Vector2.new(96, 80),
				UDim2.fromOffset(100, 83),
				165,
				if vault then -90 else 180
			)
			gui.Parent = board
		end
	end
	local function grime(pos: Vector3, n: Vector3, len: number)
		detail("contact_strip", pos, n, len, 1.5, 0.15)
	end
	for _, z in { -24, -32, -40, -48, -56 } do
		grime(V(-6, -99.25, z), EAST, 6.8)
	end
	for _, z in { -32, -48 } do
		grime(V(6, -99.25, z), WEST, 6.8)
	end
	grime(V(-9.5, -99.25, -98), SOUTH, 9)
	grime(V(9.5, -99.25, -98), SOUTH, 9)
	grime(V(-14, -99.25, -93.5), EAST, 9)
	grime(V(14, -99.25, -92.5), WEST, 11)
	grime(V(14, -99.25, -75.5), WEST, 11)
	detail("contact_strip", V(-13.51, -99.25, -76.5), EAST, 5, 1.5, 0.1)
	detail("floor_tracks", V(0.6, -100, -30), UP, 14, 3.4, 0.1, nil, nil, EAST) -- cart traffic from the lift to the hub
	detail("floor_tracks", V(-0.5, -100, -50), UP, 16, 3.4, 0.1, nil, nil, WEST)
	detail("floor_tracks", V(0, -100, -74), UP, 16, 3.6, 0.1, nil, nil, EAST)
	detail("floor_spot", V(-4.3, -100, -47.5), UP, nil, nil, 0.2, nil, nil, EAST)
	local LEAK = 0.45
	detail("leak_joint", V(-6, -92.2, -47.5), EAST, nil, nil, LEAK)
	detail("rust_run", V(-6, -91.6, -57), EAST, nil, nil, LEAK)
	detail("leak_run", V(6, -92.4, -30.6), WEST, nil, nil, LEAK)
	detail("leak_run", V(-9.4, -93.6, -70), NORTH, nil, nil, LEAK)
	detail("rust_run", V(-14, -92, -90.4), EAST, nil, nil, LEAK)

	tune(L.Tube1, { Brightness = 2.4 })
	tune(L.Tube3, { Brightness = 1.6 })
	tune(L.FarEndColdSource, { Brightness = 2.6, Range = 30 })
end

local function tunnel()
	local ST: any = R.ServiceTunnel
	local P, L = ST.Props, ST.Lights
	section("ServiceTunnel", "1_Shell")
	shell("ServiceTunnel", "UNS_L1D_DampConcrete", "dcdacb", "cfcabb", "d8d4c8")
	local WARM = "e0e0d0"
	band(V(-61, 0, -109.6), EAST, 3.2, WARM) -- the facility paint stops at the first rib
	band(V(-53, 0, -109.6), WEST, 3.2, WARM)
	band(V(-21.6, 0, -146), SOUTH, 3.2, WARM)
	band(V(-21.6, 0, -138), NORTH, 3.2, WARM)

	section("ServiceTunnel", "2_Ribs")
	for _, p in P:GetChildren() do
		if p.Name == "Bracket" then
			hide(p)
		end
	end
	local function rib(o: CFrame) -- tunnel axis = local Z, origin = floor centre
		for _, s in { -1, 1 } do
			part("RibPier", V(0.18, 11, 1.6), o * C(3.91 * s, 5.5, 0), PIER)
			local w = Instance.new("WedgePart") -- solid gusset; both pipes pass fully inside it
			w.Name, w.Size = "RibHaunch", V(1.6, 2, 2.4)
			w.CFrame = o * CFrame.fromMatrix(V(2.8 * s, 10, 0), V(0, 0, s), V(0, -1, 0), V(s, 0, 0))
			w.Material, w.MaterialVariant, w.Color = PIER[1], PIER[2], Color3.fromHex(PIER[3])
			fin(w)
		end
		part("RibCrown", V(8, 0.45, 1.6), o * C(0, 10.82, 0), PIER)
	end
	for z = -112, -136, -8 do
		rib(C(-57, -100, z))
	end
	for x = -48, -24, 8 do
		rib(C(x, -100, -142) * yaw)
	end

	section("ServiceTunnel", "3_Steam")
	hide(P.PipeA_W)
	hide(P.PipeB_N)
	recolour(P.PipeA_E, GALV[2], "6a6a66")
	recolour(P.PipeB_S, GALV[2], "6a6a66")
	part("ReturnElbow", V(0.64, 0.64, 0.64), V(-53.5, -89.7, -138.5), { GALV[1], GALV[2], "6a6a66" }).Shape =
		Enum.PartType.Ball
	run("SteamMain", { V(-60.25, -89.75, -107.95), V(-60.25, -89.75, -145.25), V(-20.1, -89.75, -145.25) }, 0.9, STEAM)
	for _, z in { -108.4, -118, -130, -143.5 } do
		flange(V(-60.25, -89.75, z), "z", 0.9, STEAM)
	end
	for _, x in { -54.6, -44, -36, -20.5 } do
		flange(V(x, -89.75, -145.25), "x", 0.9, STEAM)
	end

	section("ServiceTunnel", "4_BendStation")
	local vb = COMP["7_PipeEnds"]
	local o = C(vb.Valve_Body.Position)
	for _, q in { "Valve_Body", "Valve_Wheel" } do
		local n = vb[q]:Clone()
		local rel = o:ToObjectSpace(vb[q].CFrame)
		n.Size *= 1.1
		n.CFrame = C(-56.6, -89.75, -145.25) * A(0, PI, 0) * C(rel.Position * 1.1) * rel.Rotation
		n.Color = Color3.fromHex("343434")
		if q == "Valve_Wheel" then
			n.Color = Color3.fromHex("5a2a24")
		end
		fin(n)
	end
	local board = C(-59.55, -94.6, -146) * A(0, PI, 0) -- left of the Listener's sightline; faces kept dark
	solid("GaugeBoard", board, V(0, 0, -0.075), 1, paint("3e433d"))
	solid("GaugeBare", board, V(0, 1.7411, -0.2443), 1, BARE)
	local face = solid("GaugeFace", board, V(0, -0.09, -0.145), 1, { Mat.SmoothPlastic, "", "1d1f1e" })
	local sa = Instance.new("SurfaceAppearance")
	sa.ColorMap, sa.RoughnessMap = uri(ATLAS_COLOR), uri(ATLAS_ROUGH)
	sa.Parent = face
	recolour(P.BendBox, "UNS_L7_PaintedSteel", "43463f")
	hide(P.ValveWheel) -- the real valve now sits on the main

	section("ServiceTunnel", "5_Fixtures")
	cage(L.LampLegA, C(-60.7, -92.3, -122) * A(0, -PI / 2, 0), 1.1)
	cage(L.LampBendDead, C(-60.7, -92.3, -142) * A(0, -PI / 2, 0), 1.1)
	cage(L.LampLegB, C(-34, -92.3, -145.7) * A(0, PI, 0), 1.1)
	cage(L.LampBend, C(-57, -89.3, -142) * A(-PI / 2, 0, 0), 1.3)

	section("ServiceTunnel", "6_Details")
	local INK, WORN = "e4d8bc", 0.1
	detail("sign_power_room", V(-53, -93.6, -115.4), WEST, 2.8, 1.478, WORN, INK)
	detail("arrow", V(-53, -93.6, -113.4), WEST, nil, nil, WORN, INK)
	detail("sign_security_antechamber", V(-44.6, -93.6, -146), SOUTH, nil, nil, WORN, INK)
	detail("arrow", V(-41.9, -93.6, -146), SOUTH, nil, nil, WORN, INK)
	local function damp(x: number, z: number, n: Vector3, len: number)
		detail("damp_base", V(x, -98.85, z), n, len, 2.3, 0.1)
	end
	for _, z in { -116, -124, -132 } do
		damp(-61, z, EAST, 6.4)
		damp(-53, z, WEST, 6.4)
	end
	damp(-61, -141.4, EAST, 9.2)
	damp(-54.9, -146, SOUTH, 12.2)
	for _, x in { -44, -36, -28 } do
		damp(x, -146, SOUTH, 6.4)
		damp(x, -138, NORTH, 6.4)
	end
	local LEAK = 0.4
	detail("leak_joint", V(-61, -94.2, -117.6), EAST, nil, nil, LEAK)
	detail("leak_joint", V(-61, -94.2, -130.6), EAST, nil, nil, LEAK)
	detail("rust_run", V(-61, -92.2, -130), EAST, nil, nil, LEAK)
	detail("leak_run", V(-53, -93.8, -126), WEST, nil, nil, LEAK)
	detail("leak_run", V(-54.6, -94.2, -146), SOUTH, nil, nil, LEAK)
	detail("rust_run", V(-36.2, -92.2, -146), SOUTH, nil, nil, LEAK)
	detail("leak_joint", V(-29, -94.2, -146), SOUTH, nil, nil, LEAK)
	detail("floor_spot", V(-59, -100, -130), UP, nil, nil, 0.2)
	detail("floor_spot", V(-54.6, -100, -143.8), UP, nil, nil, 0.2, nil, nil, EAST)
	detail("floor_spot", V(-55, -100, -125.5), UP, 3.4, 4.6, 0.1, nil, nil, WEST)
	detail("floor_spot", V(-46, -100, -143.6), UP, 3.4, 4.6, 0.1, nil, nil, SOUTH)
	detail("floor_spot", V(-31, -100, -140.6), UP, 3.2, 4.4, 0.1, nil, nil, EAST)
	detail("floor_tracks", V(-57, -100, -124), UP, 14, 3, 0.1, nil, nil, EAST)
	detail("floor_tracks", V(-40, -100, -142), UP, 14, 3, 0.1, nil, nil, SOUTH)

	tune(L.LampLegA, { Brightness = 1.2, Range = 17 })
	tune(L.LampLegB, { Brightness = 1.2, Range = 17 })
	tune(L.LampBend, { Brightness = 2.2, Range = 20 })
end

local out = {}
for name, build in { MainCorridor = corridor, ServiceTunnel = tunnel } do
	if (APPLY :: any)[name] then
		local f = Instance.new("Folder")
		f.Name = "Art075B"
		roots[name] = f
		build()
		f.Parent = R[name]
		local parts = 0
		for _, d in f:GetDescendants() do
			if d:IsA("BasePart") then
				parts += 1
			end
		end
		table.insert(out, `{name} parts {parts} instances {#f:GetDescendants() + 1}`)
	end
end
return table.concat(out, "; ")
