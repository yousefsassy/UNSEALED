-- #076 FreightElevator and SecurityAntechamber art, production (owner authorised 2026-12-22). Edit mode, command bar or
-- Studio MCP execute_luau, on a place with the approved PowerRoom (#074) and corridors (#075B). Needs access to the owner's
-- private assets (user 9225283024); IDs and hashes: assets/blender/kit/upload_inventory_076B.json.
-- New art lives in <Room>.Art076, lamp lenses in FreightElevator.Lights.Art076 so they join the departure tint. Visual only:
-- no collider, query, touch, light, prompt or script. Graybox parts keep Material and colliders; every value changed on
-- one is kept as an attribute "B076_<Property>" on it.
-- Idempotent: every run reverts first. REVERT = true restores the exact #075B state, attributes included.
-- Reads PowerRoom.Kit and the two Art075B folders as clone sources and never changes them.
local REVERT = script ~= nil and script:GetAttribute("Revert") == true -- or set true by hand

local AssetService = game:GetService("AssetService")
local TAG = "B076_"
local R = workspace.Facility.Rooms
local FE, SA = R.FreightElevator, R.SecurityAntechamber
local K = R.PowerRoom.Kit
local V, C, A = Vector3.new, CFrame.new, CFrame.Angles
local Mat, PI = Enum.Material, math.pi
local group
local X, Y, Z = Vector3.xAxis, Vector3.yAxis, Vector3.zAxis
local yaw = A(0, PI / 2, 0)

local MESH = { -- mesh asset, centre of the mesh from its pivot
	CarColumn = { 80427688772167, V(-0, -0.03, 0) },
	Crosshead = { 110958529627522, V(-0, 0.3975, 0) },
	GateHeader = { 137615510777583, V(-0, -0.1275, 0.045) },
	FoldedGate = { 119216718599814, V(-0, 0.0425, -0.0463) },
	MeshPanel = { 82128099199167, V(-0, 0, -0.015) },
	ControlStation = { 130376114213372, V(-0, -1.63, 0.2) },
	ControlHardware = { 72840174280770, V(-0, -1.425, 0.4525) },
	RelayCabinet = { 136736447962464, V(-0, 0.055, -0.0675) },
	ShaftSteel = { 77280442572189, V(-0, 0, -0.25) },
	UpperDoor = { 93758776523994, V(-0, -0.525, -0.35) },
	Counterweight = { 105130985175723, V(-0, 0, 0) },
	Ropes = { 109022256783162, V(-0, 0, 0) },
	PitCover = { 106656052332198, V(-0, 0, 12.8) },
	Crate = { 127306299877127, V(-0, -0.025, -0.0125) },
	Locker = { 112149392002002, V(-0, 0.235, -0.0479) },
	LockerOpen = { 110609841896599, V(0.8302, 0.235, -0.0902) },
	LockerTrim = { 133471525947892, V(0.1764, 0.15, -0.1625) },
	BoothFrame = { 134346399657608, V(-0, 2.59, 0) },
	BoothPanel = { 91691961805588, V(-0, 1.74, -0.07) },
	Desk = { 119640421592222, V(-0, 0.0075, 0) },
	Console = { 99647928966734, V(-0, -0.005, 0.1725) },
	ConsoleKeys = { 79887578754631, V(-0.115, 0.02, -0.87) },
	ShutterBox = { 95467181153848, V(-0, 0, 0) },
	ShutterCurtain = { 114797618403386, V(-0, -0.111, 0) },
	ShutterGuide = { 135478140645409, V(-0.065, 0, 0) },
}

local GALV = { Mat.Metal, "UNS_L7_GalvanisedSteel", "7a7a7a" }
local BARE = { Mat.Metal, "UNS_L7_BareSteel", "484848" }
local RAIL = { Mat.Metal, "UNS_L7_BareSteel", "8c8c8c" }
local STEAM = { Mat.CorrodedMetal, "UNS_L9_AgedSteamPipe", "ffffff" }
local LINE = { Mat.Concrete, "UNS_L4_CeilingConcrete", "5a5a5a" }
local DARK = { Mat.SmoothPlastic, "", "0b0c0d" }
local PAPER = { Mat.SmoothPlastic, "", "8f8a78" }
local function paint(hex)
	return { Mat.Metal, "UNS_L7_PaintedSteel", hex }
end
local LIFT = paint("5b5a4e") -- fixed shaft steel: old machine grey, slightly warm
local RUST = { Mat.CorrodedMetal, "UNS_L6_DarkRust", "ffe6d2" } -- everything that travels: the car keeps its rusted identity
local OCHRE, INK = "a8793a", "14140f" -- the approved amber sign plate, dulled
local SEC = paint("66727c") -- security steel: cold institutional grey-blue
-- darker than the walls: Level 8 lights painted steel far harder than Level 21, and lighter paint went white there
local FRAME, BOOTH = paint("4c5761"), paint("465159")

local function set(i, props)
	for k, v in props do
		if i:GetAttribute(TAG .. k) == nil then
			i:SetAttribute(TAG .. k, if typeof(v) == "EnumItem" then i[k].Name else i[k])
		end
		i[k] = v
	end
end
local function hide(i)
	set(i, { Transparency = 1 })
end
local function look(i, variant, hex)
	set(i, { MaterialVariant = variant, Color = Color3.fromHex(hex) })
end
local function fin(p, shadow)
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, shadow == true
	p.Parent = group
	return p
end
local function dress(p, s)
	p.Material, p.MaterialVariant, p.Color = s[1], s[2], Color3.fromHex(s[3])
end
local function part(name, size, cf, s, shadow)
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame = name, size, if typeof(cf) == "Vector3" then C(cf) else cf
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	dress(p, s)
	return fin(p, shadow)
end
local function rod(name, a, b, d, s)
	local cf = CFrame.lookAt((a + b) / 2, b, if math.abs((b - a).Unit.Y) > 0.99 then X else Y)
	local p = part(name, V((b - a).Magnitude, d, d), cf * yaw, s)
	p.Shape = Enum.PartType.Cylinder
	return p
end

local templates: { [string]: MeshPart } = {}
local function put(name, cf, s, shadow, scale)
	local m, k = MESH[name], scale or Vector3.one
	if not templates[name] then
		templates[name] = AssetService:CreateMeshPartAsync(Content.fromAssetId(m[1]), {
			CollisionFidelity = Enum.CollisionFidelity.Box, -- visual only: never collides or queries
			RenderFidelity = Enum.RenderFidelity.Automatic,
		})
	end
	local n = templates[name]:Clone()
	n.Name, n.Size, n.CFrame = name, n.Size * k, cf * C(m[2] * k)
	dress(n, s)
	return fin(n, shadow)
end

-- existing uploaded meshes
local function kit(model, piece, refPiece, cf, scale, s)
	local src = K[model]
	local ref, p = src[model .. "_" .. refPiece], src[model .. "_" .. piece]
	local rel = ref.CFrame:ToObjectSpace(p.CFrame)
	local n, k = p:Clone(), scale or Vector3.one
	n.Size, n.CFrame = p.Size * k, cf * C(rel.Position * k) * rel.Rotation
	if s then
		dress(n, s)
	end
	return fin(n)
end
local function art75(name)
	return R.MainCorridor.Art075B:FindFirstChild(name, true) or R.ServiceTunnel.Art075B:FindFirstChild(name, true)
end
local function detail(key, pos, n, w, h, fade, up)
	local p = art75(key):Clone()
	p.Size = V(w or p.Size.X, h or p.Size.Y, p.Size.Z)
	p.CFrame = CFrame.lookAt(pos + n * 0.02, pos + n, up or Y)
	p.Transparency = fade or 0
	for k in p:GetAttributes() do
		p:SetAttribute(k, nil)
	end
	return fin(p)
end
local function flange(pos, axis, d)
	kit(
		"Flange_-47.6",
		"Flange",
		"Flange",
		if axis == "z" then C(pos) * yaw elseif axis == "y" then C(pos) * A(0, 0, PI / 2) else C(pos),
		Vector3.one * d,
		STEAM
	)
end
local function run(name, pts, d, s) -- square corners only, welded elbow mesh
	local k, from = d / 0.9, pts[1]
	for i = 2, #pts do
		local dir, to = (pts[i] - pts[i - 1]).Unit, pts[i]
		if i < #pts then
			local nxt = (pts[i + 1] - pts[i]).Unit
			to = pts[i] - dir * 1.35 * k
			local cf = CFrame.fromMatrix(to, -dir, nxt:Cross(-dir), nxt)
			local e = art75("Elbow90"):Clone()
			e.Size = V(1.839, 0.9554, 1.839) * k
			e.CFrame = cf * C(V(-0.9195, 0, 0.4305) * k)
			dress(e, s)
			fin(e)
			rod(name, from, to, d, s)
			from = pts[i] + nxt * 1.35 * k
		else
			rod(name, from, to, d, s)
		end
	end
end
local function tray(cf, len)
	kit("TrayMain_0", "Tray", "Tray", cf, V(len / 8, 1, 1))
	kit("TrayMain_0", "Cables", "Tray", cf, V(len / 8, 1, 1))
end
local TRAY = -87.4 -- the uploaded hanger reaches the 14 stud ceilings from here
local function hanger(x, z)
	kit("TrayHanger_-42", "Hanger", "Hanger", C(x, TRAY + 0.4875, z) * yaw)
end
local function fixture(m, cf, k, lensGroup) -- caged lamp over a graybox lamp; the light itself is not touched
	hide(m.Housing)
	hide(m.Lens)
	kit("CageLamp_PassageLamp", "Housing", "Housing", cf, Vector3.one * k)
	local l = kit("CageLamp_PassageLamp", "Lens", "Housing", cf, Vector3.one * k)
	l.Color = m.Lens.Color
	if lensGroup then
		l.Parent = lensGroup
	end
end
local BT = K.Band_N1.Position.Y + K.Band_N1.Size.Y / 2 -- one datum line through the facility
local function band(mid, n, len, hex)
	local along = math.abs(n.X) > 0.5
	part(
		"Band",
		if along then V(0.06, BT + 100, len) else V(len, BT + 100, 0.06),
		V(mid.X, (BT - 100) / 2, mid.Z) + n * 0.01,
		{ Mat.Concrete, "UNS_L2_PaintedBand", hex }
	)
	part(
		"BandLine",
		if along then V(0.1, 0.14, len) else V(len, 0.14, 0.1),
		V(mid.X, BT + 0.07, mid.Z) + n * 0.01,
		LINE
	)
end
local function text(p, face, lines, hex, density) -- lines: { text, x, y, w, h, align }
	local g = Instance.new("SurfaceGui")
	g.Face, g.SizingMode, g.PixelsPerStud, g.LightInfluence =
		face, Enum.SurfaceGuiSizingMode.PixelsPerStud, density or 60, 1
	for _, q in lines do
		local l = Instance.new(if q[1] == "" then "Frame" else "TextLabel")
		l.Position, l.Size = UDim2.fromScale(q[2], q[3]), UDim2.fromScale(q[4], q[5])
		if q[1] == "" then
			l.BackgroundColor3, l.BorderSizePixel, l.BackgroundTransparency = Color3.fromHex(hex), 0, 0.35
		else
			l.BackgroundTransparency, l.TextScaled, l.Text = 1, true, q[1]
			l.FontFace = Font.new("rbxasset://fonts/families/RobotoCondensed.json", Enum.FontWeight.Bold)
			l.TextColor3, l.TextTransparency = Color3.fromHex(hex), 0.12
			l.TextXAlignment = Enum.TextXAlignment[q[6] or "Center"]
		end
		l.Parent = g
	end
	g.Parent = p
	return g
end
local function rules(t, x, y0, w, n, step) -- blank ruled lines
	for i = 0, n - 1 do
		table.insert(t, { "", x, y0 + i * step, w, 0.006 })
	end
	return t
end
local function section(room, name)
	local f = Instance.new("Folder")
	f.Name, f.Parent = name, room.Art076
	group = f
end
local function shell(room, wall, wallHex, floorHex, ceilHex)
	for _, p in room.Shell:GetChildren() do
		if p.Material == Mat.Slate then
			look(p, "UNS_L3_WornFloor", floorHex)
		elseif p.Name:find("Ceiling") or p.Name:find("Cap") then
			look(p, "UNS_L4_CeilingConcrete", ceilHex)
		elseif p.Material == Mat.Concrete then
			look(p, wall, wallHex)
		end
	end
end

local function lift()
	local P, L = FE.Props, FE.Lights
	local lens = Instance.new("Folder")
	lens.Name, lens.Parent = "Art076", L

	section(FE, "1_Shell")
	shell(FE, "UNS_L1_FormworkConcrete", "ffffff", "ffffff", "ffffff")
	for _, n in { "WallWestShaft", "WallEastShaft", "WallSouthShaft", "ShaftHeader" } do
		look(FE.Shell[n], "UNS_L1D_DampConcrete", "d8dce0")
	end
	set(FE.Shell.ShaftFloor, { Color = Color3.fromHex("36383a") })
	band(V(-12, 0, -7), X, 14, "c9d9ea")
	band(V(12, 0, -7), -X, 14, "c9d9ea")
	band(V(-8.5, 0, -14), Z, 7, "c9d9ea")
	band(V(8.5, 0, -14), Z, 7, "c9d9ea")
	for _, p in P:GetChildren() do -- stripes only where the gate opening is
		if p.Name == "HazardStripe" then
			if math.abs(p.Position.X) > 7 then
				hide(p)
			elseif p.Color.R > 0.5 then
				set(p, { Color = Color3.fromHex("7d6236") })
			end
		end
	end

	section(FE, "2_Shaft")
	-- floor outside the car reads as the pit; steel every 9 studs gives the 60 stud shaft a scale
	put("PitCover", C(0, -99.985, 0), DARK)
	part("SillGap", V(19.8, 0.03, 0.22), V(0, -99.985, 1.35), DARK)
	part("Sill", V(12, 0.05, 0.5), V(0, -99.975, 1.75), RAIL)
	put("ShaftSteel", C(-12, -64.5, 12) * A(0, -PI / 2, 0), LIFT) -- one flush frame per wall, never one mesh around the shaft
	put("ShaftSteel", C(12, -64.5, 12) * yaw, LIFT)
	put("ShaftSteel", C(0, -64.5, 24), LIFT)
	put("ShaftSteel", C(0, -64.5, 0) * A(0, PI, 0), LIFT, false, V(1, 1, 0.6))
	for _, s in { -1, 1 } do
		part("GuideRail", V(0.5, 59, 0.3), V(11.5 * s, -70.5, 12), RAIL)
	end
	put("UpperDoor", C(0, -64.4, 0) * A(0, PI, 0), SEC)
	put("Counterweight", C(0, -70.5, 23.4), BARE)
	put("Ropes", C(0, -61.8, 12), { Mat.Metal, "UNS_L7_BareSteel", "303030" })

	section(FE, "3_Car")
	for _, p in P.Cage:GetChildren() do
		if p.Name == "Post" then
			hide(p)
			put(
				"CarColumn",
				C(p.Position)
					* (if math.abs(p.Position.X) > 9 and p.Position.Z > 3 and p.Position.Z < 21 then yaw else C()),
				RUST,
				true
			)
		elseif p.Name:find("Kick") then
			set(p, { Color = Color3.fromHex("40423f") })
		elseif p.Name:find("Rail") or p.Name:find("Brace") or p.Name:find("TopBeam") then
			look(p, "UNS_L6_DarkRust", RUST[3])
		elseif p.Name == "GateFold" then
			hide(p)
		elseif p.Name == "Chain" then -- they hung from nothing: now each carries a corner of the car
			set(p, {
				CFrame = C(math.sign(p.Position.X) * 9.6, -62, if p.Position.Z < 12 then 2.4 else 21.6),
				MaterialVariant = "UNS_L6_DarkRust",
				Color = Color3.fromHex("8a8078"),
			})
		end
	end
	local mesh = { Mat.Metal, "UNS_L7_GalvanisedSteel", "5e5e5c" }
	for _, z in { 7.2, 16.8 } do
		put("MeshPanel", C(-9.6, -92.8, z) * yaw, mesh)
		put("MeshPanel", C(9.6, -92.8, z) * A(0, -PI / 2, 0), mesh)
	end
	put("MeshPanel", C(-4.8, -92.8, 21.6) * A(0, PI, 0), mesh)
	put("MeshPanel", C(4.8, -92.8, 21.6) * A(0, PI, 0), mesh)
	put("Crosshead", C(0, -83.4, 12), RUST, true)
	put("GateHeader", C(0, -88.3, 2.4), RUST, true)
	put("FoldedGate", C(7.7, -95.2, 2.95) * A(0, PI, 0), paint("4a4c44"))
	local plate = part("GatePlate", V(5.2, 0.72, 0.05), V(0, -88.42, 2.04), paint(OCHRE)) -- in front of the header flange, which shaded it
	text(plate, Enum.NormalId.Front, { { "FREIGHT LIFT B-2", 0.04, 0.08, 0.92, 0.84 } }, INK)

	section(FE, "4_Control")
	hide(P.LiftControlBox)
	local station = C(-8.2, -95.5, 3.1) * A(0, PI, 0)
	put("ControlStation", station, paint("5c6152"))
	put("ControlHardware", station, RAIL)
	local lv = P.LiftLever
	set(lv, { Color = Color3.fromHex("a8261c") })
	-- pale back panel between the gate columns, clear of the quadrant: the lever is read as a silhouette against it
	part("LeverBackPanel", V(2.5, 2.1, 0.08), V(-7.95, -94.25, 1.64), paint("8d8b7c"))
	part("LeverKnob", V(0.36, 0.36, 0.36), lv.CFrame * C(0, 0.68, 0), { Mat.SmoothPlastic, "", "1a1a1a" }).Shape =
		Enum.PartType.Ball
	rod("Conduit", V(-8.65, -94.6, 2.72), V(-8.65, -84.8, 2.72), 0.18, GALV)
	local rec = part("InspectionRecord", V(0.72, 1, 0.04), C(-6.3, -95.1, 2.84) * A(0, PI, 0), PAPER)
	text(
		rec,
		Enum.NormalId.Front,
		rules({ { "INSPECTION RECORD", 0.06, 0.04, 0.88, 0.1 } }, 0.08, 0.24, 0.84, 9, 0.078),
		"24231f",
		120
	)

	section(FE, "5_Services") -- steam and power both arrive through the shaft
	-- the riser is chased into the wall, 0.19 proud, and the run hugs the ceiling: clear of the camera of a jumping player
	run(
		"SteamMain",
		{ V(-4.6, -89.7, -14.21), V(-4.6, -86.45, -14.21), V(-4.6, -86.45, 1), V(-4.6, -40.5, 1) },
		0.8,
		STEAM
	)
	flange(V(-4.6, -89.7, -14.04), "z", 0.8)
	flange(V(-4.6, -82, 1), "y", 0.8)
	tray(C(4.3, -88.4, -13.7) * yaw * A(0, 0, PI / 2), 2)
	tray(C(4.3, TRAY, -10) * yaw, 7.3)
	tray(C(4.3, TRAY, -2.8) * yaw, 7.3)
	tray(C(4.3, -75.65, 0.75) * yaw * A(0, 0, PI / 2), 23.5)
	tray(C(4.3, -52.4, 0.75) * yaw * A(0, 0, PI / 2), 23)
	for _, z in { -10.5, -2.5 } do
		hanger(4.3, z)
		part("PipeStrap", V(0.3, 0.95, 0.2), V(-4.6, -86.45, z), BARE)
	end

	section(FE, "6_Landing")
	local E = {}
	for _, p in P:GetChildren() do
		if p.Name == "EquipmentCase" then
			hide(p)
			table.insert(E, p)
		end
	end
	for _, p in E do
		if p.Size.Y ~= 4 then
			put(
				"Crate",
				p.CFrame * A(0, PI, 0),
				paint(if p.Size.X > 3.5 then "4a4c3c" else "56523f"),
				true,
				p.Size / V(4, 3, 3)
			)
		end
	end
	put("RelayCabinet", C(9.6, -98, -10.5) * yaw, paint("5f6a62"), true)
	rod("Conduit", V(10.2, -96.1, -10.5), V(10.2, -87.2, -10.5), 0.3, GALV)
	rod("Conduit", V(10.2, -87.2, -10.5), V(4.8, -87.2, -10.5), 0.3, GALV)
	look(P.LiftSign, "", OCHRE)
	set(P.LiftSign:FindFirstChildWhichIsA("TextLabel", true), { Text = "FREIGHT LIFT B-2\nMAX 4000 KG" })
	fixture(L.WorkLamp, C(0, -86.15, -6) * A(-PI / 2, 0, 0), 1.9, lens)
	-- the car lamp lit only the folded gate; under the crosshead it lights the whole car, the lever from the
	-- operator's side, and makes the car the lit end of the corridor
	set(L.CageLamp.Lens, { CFrame = C(0, -87.3, 12) })
	set(L.CageLamp.Housing, { CFrame = C(0, -87, 12) })
	fixture(L.CageLamp, C(0, -87, 12) * A(-PI / 2, 0, 0), 1.3, lens)
	rod("LampRod", V(0, -84, 12), V(0, -87, 12), 0.16, GALV)
	fixture(L.BeaconWest, C(-11.95, -89, 1.5) * A(0, -PI / 2, 0), 1, lens)
	fixture(L.BeaconEast, C(11.95, -89, 1.5) * yaw, 1, lens)
	detail("floor_tracks", V(0, -100, -7), Y, 12, 5, 0.1, X)
	detail("contact_strip", V(-12, -99.25, -7), X, 14, 1.5, 0.15)
	detail("contact_strip", V(12, -99.25, -7), -X, 14, 1.5, 0.15)
	detail("leak_run", V(-12, -90, 9), X, 3, 14, 0.1)
	detail("leak_run", V(12, -90, 17), -X, 3, 14, 0.1)

	-- lighting proposal: same five lights, same shadows
	set(L.ShaftLight.Lens.SpotLight, { Brightness = 3, Angle = 110 })
	set(L.CageLamp.Lens.PointLight, { Brightness = 1.5, Range = 26 })
	set(L.WorkLamp.Lens.SpotLight, { Angle = 175 }) -- same lamp, same shadow: the pool reaches both landing walls
end

local function antechamber()
	local P, L = SA.Props, SA.Lights
	local COLD = "bfd0e4"
	section(SA, "1_Shell")
	shell(SA, "UNS_L1_FormworkConcrete", "f0f6ff", "a4acb4", "ffffff")
	for _, b in
		{
			{ -5, -110, X, 20 },
			{ 5, -110, -X, 20 },
			{ -11.5, -122, -Z, 13 },
			{ 11.5, -122, -Z, 13 },
			{ -18, -148, X, 4 },
			{ -18, -129, X, 14 },
			{ 18, -136, -X, 28 },
		}
	do
		band(V(b[1], 0, b[2]), b[3], b[4], COLD)
	end
	-- two parts, not one L-shaped piece: its hull filled the doorway and pulled the spectator camera in
	part("DoorJamb", V(0.18, 10.5, 0.7), V(-17.92, -94.75, -146.35), FRAME)
	part("DoorHead", V(0.18, 0.8, 9), V(-17.92, -89.6, -142), FRAME)

	section(SA, "2_Services")
	run("SteamMain", { V(-20.4, -89.75, -145.25), V(-16.9, -89.75, -145.25), V(-16.9, -89.75, -150.5) }, 0.9, STEAM)
	flange(V(-17.85, -89.75, -145.25), "x", 0.9)
	flange(V(-16.9, -89.75, -149.8), "z", 0.9)
	for i = 0, 2 do
		tray(C(4.3, TRAY, -121.8 - 9.4 * (i + 0.5)) * yaw, 9.4)
	end
	for _, z in { -124, -133, -142 } do
		hanger(4.3, z)
	end
	rod("Conduit", V(4.8, -87.2, -127.3), V(17.82, -87.2, -127.3), 0.26, GALV) -- the power feed of the terminal
	rod("Conduit", V(17.82, -87.2, -127.3), V(17.82, -96, -127.3), 0.26, GALV)

	section(SA, "3_Shutter")
	hide(P.ShutterRoll)
	for _, p in P:GetChildren() do
		if p.Name:find("^Shutter") and p.Name ~= "ShutterRoll" then
			look(p, "UNS_L7_PaintedSteel", "55616b")
		elseif p.Name == "HazardPost" then
			set(p, { Color = Color3.fromHex("8a6c38") })
		elseif p.Name:find("^Arch") then
			look(p, "UNS_L7_PaintedSteel", "7e2c24")
		elseif p.Name == "HazardStripe" and p.Color.R > 0.5 then
			set(p, { Color = Color3.fromHex("7d6236") })
		elseif p.Name == "Locker" then
			hide(p)
		end
	end
	put("ShutterBox", C(0, -88.6, -110), FRAME)
	put("ShutterCurtain", C(0, -90.2, -110), GALV)
	put("ShutterGuide", C(-4.6, -95, -110) * A(0, PI, 0), FRAME)
	put("ShutterGuide", C(4.6, -95, -110), FRAME)
	local sign = part("CheckpointPlate", V(7.6, 0.74, 0.05), C(0, -89.6, -109.47) * A(0, PI, 0), paint("27313a"))
	text(sign, Enum.NormalId.Front, { { "SECURITY ANTECHAMBER", 0.03, 0.1, 0.94, 0.8 } }, "e4e8e8")

	section(SA, "4_Lockers")
	for z, hex in { [-125] = "46524c", [-126.9] = "434f49", [-128.8] = "46524c", [-130.7] = "495650" } do
		put("Locker", C(-17.3, -96.75, z) * A(0, -PI / 2, 0), paint(hex))
	end
	put("LockerOpen", C(-17.3, -96.75, -132.6) * A(0, -PI / 2, 0), paint("46524c"))
	put("LockerTrim", C(-17.3, -96.75, -128.8) * A(0, -PI / 2, 0), RAIL)

	section(SA, "5_Booth")
	local B = P.Booth
	look(B.HalfWallSouth, "UNS_L2_PaintedBand", COLD)
	look(B.HalfWallWest, "UNS_L2_PaintedBand", COLD)
	look(B.Mullion, "UNS_L7_PaintedSteel", "55616b")
	put("BoothFrame", C(14, -96.5, -133.7), BOOTH)
	put("BoothPanel", C(12, -100, -134), BOOTH)
	put("BoothPanel", C(16, -100, -134), BOOTH)
	put("BoothPanel", C(10, -100, -131.7) * yaw, BOOTH)
	part("BoothLedge", V(8.3, 0.16, 0.94), V(14.15, -96.44, -133.7), RAIL) -- two straight parts: an L would fill the booth
	part("BoothLedge", V(0.94, 0.16, 3.73), V(10.3, -96.44, -131.365), RAIL)
	hide(B.Desk)
	put("Desk", CFrame.lookAt(V(16.9, -98.5, -132), V(10, -98.5, -132)), paint("48524d"))
	local log =
		part("ShiftLog", V(1.5, 0.05, 1), CFrame.lookAt(V(16.55, -96.97, -132.1), V(17.55, -96.97, -132.2)), PAPER)
	text(
		log,
		Enum.NormalId.Top,
		rules({
			{ "SHIFT LOG", 0.04, 0.04, 0.42, 0.13, "Left" },
			{ "TIME", 0.04, 0.2, 0.13, 0.08, "Left" },
			{ "ID", 0.2, 0.2, 0.1, 0.08, "Left" },
			{ "INITIALS", 0.31, 0.2, 0.17, 0.08, "Left" },
			{ "", 0.497, 0, 0.006, 1 },
			{ "", 0.18, 0.2, 0.004, 0.76 },
			{ "", 0.295, 0.2, 0.004, 0.76 },
		}, 0.04, 0.32, 0.43, 8, 0.085),
		"24231f",
		120
	)
	rod("Pencil", V(16.3, -96.93, -131.7), V(16.65, -96.93, -131.95), 0.05, { Mat.SmoothPlastic, "", "7a5a20" })
	rod("LampArm", V(17.95, -94.15, -128.1), V(17.55, -94.15, -128.1), 0.16, GALV)
	rod("Mug", V(17.4, -96.98, -131.2), V(17.4, -96.64, -131.2), 0.3, { Mat.SmoothPlastic, "", "9a9c98" })

	section(SA, "6_Terminal")
	local T = P.SecurityTerminal
	hide(T.Body)
	local tc = CFrame.lookAt(T.Body.Position, T.Body.Position - X)
	put("Console", tc, paint("50564e"))
	local keys = {}
	for r = 0, 2 do
		for c = 0, 9 do
			table.insert(
				keys,
				{ V(0.15, 0.15, 0.08), C(-1.25 + c * 0.2, -0.44 - r * 0.19, -0.87 + r * 0.02) * A(-0.12, 0, 0) }
			)
		end
	end
	put("ConsoleKeys", tc, { Mat.SmoothPlastic, "", "26292a" })
	set(T.Screen, { Color = Color3.fromHex("0f3d1c"), Transparency = 0 })
	local g = text(T.Screen, Enum.NormalId.Front, {
		{ "SECURITY ANTECHAMBER", 0.08, 0.1, 0.84, 0.17, "Left" },
		{ "", 0.08, 0.3, 0.84, 0.012 },
		{ "", 0.08, 0.42, 0.045, 0.11 },
	}, "5be36b", 80)
	g.Name, g.LightInfluence = "Art076", 0

	section(SA, "7_Fixtures")
	hide(L.RoomTube.Housing)
	hide(L.RoomTube.Lens)
	hide(L.CheckpointTube.Housing)
	hide(L.CheckpointTube.Lens)
	local function tube(cf, len)
		kit("Fluorescent_-89", "Housing", "Housing", cf, V(len / 4.04, 1.3, 1.2))
		kit("Fluorescent_-89", "Lens", "Housing", cf, V(len / 4.04, 1.3, 1.2)).Color = Color3.fromHex("98b6c6")
	end
	-- the lamp hangs on the vault side of the booth and its (hidden) source is tilted 24 degrees back into the room: the
	-- walls, lockers and booth front are lit instead of grazed, and no cold light reaches the vault floor
	set(L.RoomTube.Lens, { CFrame = C(0, -86.25, -139.5) * A(math.rad(-24), 0, 0) })
	set(L.RoomTube.Housing, { CFrame = C(0, -86.13, -139.5) })
	tube(C(0, -86.25, -139.5), 6.3)
	-- the graybox tube ran through the shutter roll and lit neither side of it; in front, it lights the threshold
	set(L.CheckpointTube.Lens, { CFrame = C(0, -88.25, -105) })
	set(L.CheckpointTube.Housing, { CFrame = C(0, -88.13, -105) })
	tube(C(0, -88.25, -105) * yaw, 6)
	fixture(L.VaultArchEmergency, C(0, -87.45, -149.2) * A(0, PI, 0), 1.3)
	-- its source sat in the wall plane; 3.5 studs out, the red washes the arch wall the cold light leaves dark
	set(L.VaultArchEmergency.Lens, { CFrame = L.VaultArchEmergency.Lens.CFrame + V(0, 0, 3.5) })

	section(SA, "8_Details")
	for _, z in { -106, -118, -132, -143 } do
		detail("floor_tracks", V(0, -100, z), Y, 11, 4, 0.15, X)
	end
	for _, x in { -4.2, 4.2 } do -- one walking lane, shutter to vault
		part("Lane", V(0.16, 0.02, 36.4), V(x, -99.99, -130), { Mat.SmoothPlastic, "", "3e4447" })
	end
	for _, b in
		{
			{ -5, -110, X, 20 },
			{ 5, -110, -X, 20 },
			{ -11.5, -122, -Z, 13 },
			{ 11.5, -122, -Z, 13 },
			{ 18, -142, -X, 16 },
		}
	do
		detail("contact_strip", V(b[1], -99.25, b[2]), b[3], b[4], 1.5, 0.2)
	end
	detail("leak_run", V(-18, -94, -148), X, 2, 8, 0.2)

	-- lighting proposal: same five lights, same shadows
	set(L.RoomTube.Lens.SurfaceLight, { Brightness = 6, Range = 38, Angle = 155 })
	set(L.CheckpointTube.Lens.SurfaceLight, { Brightness = 1.2, Range = 24, Angle = 160 })
	set(L.CRTGlow.PointLight, { Brightness = 0.35, Range = 5 }) -- green stays on the terminal
	set(L.TerminalLamp.Lens, { Color = Color3.fromHex("ffcf96") }) -- the one warm, human light in the room
	set(L.TerminalLamp.Lens.SpotLight, { Brightness = 3, Color = Color3.fromHex("ffbf7a") })
	for _, d in L.VaultArchEmergency:GetDescendants() do -- as the cold light runs out, the red takes over
		if d:IsA("Light") then
			set(d, { Brightness = 1.3 })
		end
	end
end

local function revert()
	for _, room in { FE, SA } do
		for _, d in room:GetDescendants() do
			if d.Name == "Art076" then
				d:Destroy()
			end
		end
		for _, d in room:GetDescendants() do
			for k, v in d:GetAttributes() do
				if k:sub(1, #TAG) == TAG then
					d[k:sub(#TAG + 1)] = v
					d:SetAttribute(k, nil)
				end
			end
		end
	end
end
revert()
if REVERT then
	return "reverted"
end
for _, room in { FE, SA } do
	local f = Instance.new("Folder")
	f.Name, f.Parent = "Art076", room
end
lift()
antechamber()
local out = {}
for _, room in { FE, SA } do
	local parts, instances = 0, 0
	for _, root in room:GetDescendants() do
		if root.Name == "Art076" and root:IsA("Folder") then
			instances += 1
			for _, d in root:GetDescendants() do
				instances += 1
				parts += if d:IsA("BasePart") then 1 else 0
			end
		end
	end
	table.insert(out, `{room.Name} parts {parts} instances {instances}`)
end
return table.concat(out, "; ")
