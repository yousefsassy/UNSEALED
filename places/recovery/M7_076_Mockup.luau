-- #076A reversible composition mockup of FreightElevator and SecurityAntechamber. NOT final art, NOT for M7_WORKING.
-- Existing uploaded meshes and MaterialVariants (cloned from the PowerRoom kit and the #075B art), primitives, and CSG
-- unions that stand in for meshes not built yet. No upload, no collider, no prompt, no script, no gameplay value.
-- build() in Edit: new parts go to <Room>.Art076; lamp lenses go to FreightElevator.Lights.Art076 so they join the
-- departure tint. Each graybox value it changes is kept as an attribute B076_<Property>; revert() restores all of them.
-- show(on) toggles graybox and mockup on one client for same-camera captures.
local M = {}
local TAG = "B076_"
local G = game:GetService("GeometryService")
local R = workspace.Facility.Rooms
local FE, SA = R.FreightElevator, R.SecurityAntechamber
local K = R.PowerRoom.Kit
local V, C, A = Vector3.new, CFrame.new, CFrame.Angles
local Mat, PI = Enum.Material, math.pi
local group
local X, Y, Z = Vector3.xAxis, Vector3.yAxis, Vector3.zAxis
local yaw = A(0, PI / 2, 0)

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

-- CSG stand-in for a future mesh. pieces: { size, offset CFrame or Vector3, shape? }; cuts the same, subtracted.
local protos = {}
local function solid(name, pieces, cuts)
	local function make(list)
		local t = {}
		for _, q in list do
			local p = if q[3] == "Wedge" then Instance.new("WedgePart") else Instance.new("Part")
			if q[3] == "Cylinder" then
				p.Shape = Enum.PartType.Cylinder
			end
			p.Anchored, p.Size, p.CFrame = true, q[1], if typeof(q[2]) == "Vector3" then C(q[2]) else q[2]
			table.insert(t, p)
		end
		return t
	end
	local opt = {
		CollisionFidelity = Enum.CollisionFidelity.Box,
		RenderFidelity = Enum.RenderFidelity.Precise,
		SplitApart = false,
	}
	local t = make(pieces)
	local first = table.remove(t, 1)
	local u = if #t > 0 then G:UnionAsync(first, t, opt)[1] else first
	if cuts then
		u = G:SubtractAsync(u, make(cuts), opt)[1]
	end
	if u:IsA("PartOperation") then
		u.UsePartColor = true
	end
	u.Name = name
	protos[name] = u
end
local function put(name, cf, s, shadow, scale)
	local u = protos[name]
	local n = u:Clone()
	local k = scale or Vector3.one
	n.Size = u.Size * k
	n.CFrame = cf * C(u.Position * k) * u.CFrame.Rotation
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
	-- floor outside the car reads as the pit; a ring of steel every 9 studs gives the 60 stud shaft a scale
	solid("Pit", {
		{ V(2.1, 0.03, 22.4), V(-10.95, 0, 12.8) },
		{ V(2.1, 0.03, 22.4), V(10.95, 0, 12.8) },
		{ V(19.8, 0.03, 2), V(0, 0, 23) },
	})
	put("Pit", C(0, -99.985, 0), DARK)
	part("SillGap", V(19.8, 0.03, 0.22), V(0, -99.985, 1.35), DARK)
	part("Sill", V(12, 0.05, 0.5), V(0, -99.975, 1.75), RAIL)
	solid("Ring", {
		{ V(0.5, 0.8, 24), V(-11.75, 0, 12) },
		{ V(0.5, 0.8, 24), V(11.75, 0, 12) },
		{ V(24, 0.8, 0.5), V(0, 0, 23.75) },
		{ V(24, 0.8, 0.3), V(0, 0, 0.15) },
	})
	for _, y in { -78, -69, -60, -51 } do
		put("Ring", C(0, y, 0), LIFT)
	end
	for _, s in { -1, 1 } do
		part("GuideRail", V(0.5, 59, 0.3), V(11.5 * s, -70.5, 12), RAIL)
	end
	solid("UpperDoor", {
		{ V(7.6, 9, 0.16), V(0, 0, 0.08) },
		{ V(0.5, 9.6, 0.4), V(-3.9, 0, 0.2) },
		{ V(0.5, 9.6, 0.4), V(3.9, 0, 0.2) },
		{ V(8.3, 0.6, 0.4), V(0, 4.7, 0.2) },
		{ V(8.8, 0.4, 0.7), V(0, -4.8, 0.35) },
		{ V(0.2, 9, 0.26), V(0, 0, 0.13) },
	})
	put("UpperDoor", C(0, -64.4, 0), SEC)
	solid("Counterweight", {
		{ V(0.25, 59, 0.35), V(-1.9, 0, 0) },
		{ V(0.25, 59, 0.35), V(1.9, 0, 0) },
		{ V(3.4, 7, 0.7), V(0, 12, 0) },
		{ V(0.14, 20, 0.14), V(0, 19.5, 0) },
	})
	put("Counterweight", C(0, -70.5, 23.4), BARE)
	solid("Ropes", {
		{ V(0.13, 41, 0.13), V(-0.5, 0, 0) },
		{ V(0.13, 41, 0.13), V(-0.17, 0, 0) },
		{ V(0.13, 41, 0.13), V(0.17, 0, 0) },
		{ V(0.13, 41, 0.13), V(0.5, 0, 0) },
	})
	put("Ropes", C(0, -61.5, 12), { Mat.Metal, "UNS_L7_BareSteel", "303030" })

	section(FE, "3_Car")
	solid("CarColumn", {
		{ V(0.8, 15.6, 0.14), V(0, 0.1, -0.33) },
		{ V(0.8, 15.6, 0.14), V(0, 0.1, 0.33) },
		{ V(0.16, 15.6, 0.6), V(0, 0.1, 0) },
		{ V(1.14, 0.22, 1.14), V(0, -7.88, 0) },
		{ V(0.84, 0.9, 0.84), V(0, -1, 0) },
		{ V(0.84, 0.9, 0.84), V(0, 3, 0) },
	})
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
	local wires, w, h, step = {}, 8.8, 7.3, 1.3
	for _, s in { -1, 1 } do -- expanded mesh: every wire clipped to the panel
		for o = -(w + h) / 2, (w + h) / 2, step do
			local x0, x1 = math.max(-w / 2, o - h / 2), math.min(w / 2, o + h / 2)
			if x1 - x0 > 0.3 then
				local m = (x0 + x1) / 2
				table.insert(
					wires,
					{ V((x1 - x0) * math.sqrt(2), 0.07, 0.07), C(m, s * (m - o), 0) * A(0, 0, s * PI / 4) }
				)
			end
		end
	end
	solid("MeshPanel", wires)
	local mesh = { Mat.Metal, "UNS_L7_GalvanisedSteel", "5e5e5c" }
	for _, z in { 7.2, 16.8 } do
		put("MeshPanel", C(-9.6, -92.8, z) * yaw, mesh)
		put("MeshPanel", C(9.6, -92.8, z) * yaw, mesh)
	end
	put("MeshPanel", C(-4.8, -92.8, 21.6), mesh)
	put("MeshPanel", C(4.8, -92.8, 21.6), mesh)
	solid("Crosshead", {
		{ V(20, 1, 0.22), V(0, 0, -0.62) },
		{ V(20, 1, 0.22), V(0, 0, 0.62) },
		{ V(2.6, 1.3, 1.5), V(0, 0.1, 0) },
		{ V(1.6, 1.6, 0.3), V(0, 0.9, 0) },
		{ V(1.5, 0.7, 0.8), V(-10.6, 0, 0) },
		{ V(1.5, 0.7, 0.8), V(10.6, 0, 0) },
	})
	put("Crosshead", C(0, -83.4, 12), RUST, true)
	solid("GateHeader", {
		{ V(11.8, 1.1, 0.16), V(0, 0, 0) },
		{ V(11.8, 0.14, 0.6), V(0, 0.5, 0) },
		{ V(11.8, 0.14, 0.6), V(0, -0.5, 0) },
		{ V(11.8, 0.2, 0.14), V(0, -0.72, 0.5) },
	})
	put("GateHeader", C(0, -88.3, 2.4), RUST, true)
	local fold = {}
	for i = 0, 5 do
		table.insert(fold, { V(0.12, 9.4, 0.3), V(i * 0.3, 0, (i % 2) * 0.12) })
	end
	for i = -3, 3 do
		table.insert(fold, { V(1.6, 0.1, 0.08), C(0.75, i * 1.3, 0.2) * A(0, 0, 0.5) })
	end
	solid("FoldedGate", fold)
	put("FoldedGate", C(6.95, -95.2, 2.95), paint("4a4c44"))
	local plate = part("GatePlate", V(5.2, 0.72, 0.05), V(0, -88.42, 2.04), paint(OCHRE)) -- in front of the header flange, which shaded it
	text(plate, Enum.NormalId.Front, { { "FREIGHT LIFT B-2", 0.04, 0.08, 0.92, 0.84 } }, INK)

	section(FE, "4_Control")
	hide(P.LiftControlBox)
	solid("ControlStation", {
		{ V(1.2, 1.7, 0.8), V(0, 0, 0) },
		{ V(1.32, 0.16, 0.92), V(0, 0.84, 0) },
		{ V(1.32, 0.16, 0.92), V(0, -0.84, 0) },
		{ V(0.95, 1.1, 0.12), V(0, -0.1, 0.42) },
		{ V(0.12, 1.5, 1.5), C(0, 0.95, -0.36) * A(0, PI / 2, 0), "Cylinder" },
		{ V(0.5, 3.5, 0.4), V(0, -2.6, -0.1) },
		{ V(1, 0.14, 0.75), V(0, -4.4, 0) },
	}, { { V(0.24, 0.9, 0.4), V(0, 1.3, -0.36) } })
	put("ControlStation", C(-8.2, -95.5, 3.1), paint("5c6152"))
	local lv = P.LiftLever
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
	run(
		"SteamMain",
		{ V(-4.6, -89.7, -15.2), V(-4.6, -89.7, -13), V(-4.6, -87.05, -13), V(-4.6, -87.05, 1), V(-4.6, -40.5, 1) },
		0.8,
		STEAM
	)
	flange(V(-4.6, -89.7, -14), "z", 0.8)
	flange(V(-4.6, -82, 1), "y", 0.8)
	tray(C(4.3, -88.2, -13.7) * yaw * A(0, 0, PI / 2), 2.4)
	tray(C(4.3, -87, -10) * yaw, 7.3)
	tray(C(4.3, -87, -2.8) * yaw, 7.3)
	tray(C(4.3, -75.4, 0.75) * yaw * A(0, 0, PI / 2), 23)
	tray(C(4.3, -52.4, 0.75) * yaw * A(0, 0, PI / 2), 23)
	for _, z in { -10.5, -2.5 } do
		part("Trapeze", V(1.7, 0.12, 0.3), V(4.3, -87.22, z), BARE)
		part("PipeStrap", V(0.3, 1.1, 0.2), V(-4.6, -86.5, z), BARE)
	end

	section(FE, "6_Landing")
	local E = {}
	for _, p in P:GetChildren() do
		if p.Name == "EquipmentCase" then
			hide(p)
			table.insert(E, p)
		end
	end
	solid("Crate", {
		{ V(3.9, 2.5, 2.9), V(0, 0.15, 0) },
		{ V(4, 0.14, 3), V(0, 0.75, 0) },
		{ V(4, 0.14, 3), V(0, 1.43, 0) },
		{ V(4, 0.14, 3), V(0, -1.05, 0) },
		{ V(0.4, 0.35, 3), V(-1.4, -1.33, 0) },
		{ V(0.4, 0.35, 3), V(1.4, -1.33, 0) },
		{ V(0.35, 0.5, 3.04), V(-1.2, 0.7, 0) },
		{ V(0.35, 0.5, 3.04), V(1.2, 0.7, 0) },
		{ V(4.04, 0.3, 0.9), V(0, 0.2, 0) },
	})
	for _, p in E do
		if p.Size.Y ~= 4 then
			put("Crate", p.CFrame, paint(if p.Size.X > 3.5 then "4a4c3c" else "56523f"), true, p.Size / V(4, 3, 3))
		end
	end
	solid("Controller", { -- relay cabinet that runs the lift; doors face -Z
		{ V(2.6, 3.7, 2.94), V(0, 0.15, 0) },
		{ V(2.4, 0.3, 2.7), V(0, -1.85, 0) },
		{ V(1.22, 3.3, 0.1), V(-0.64, 0.15, -1.48) },
		{ V(1.22, 3.3, 0.1), V(0.64, 0.15, -1.48) },
		{ V(0.1, 0.5, 0.1), V(0.12, 0.1, -1.56) },
		{ V(0.8, 0.07, 0.06), V(-0.64, 1.45, -1.54) },
		{ V(0.8, 0.07, 0.06), V(-0.64, 1.3, -1.54) },
		{ V(0.8, 0.07, 0.06), V(-0.64, 1.15, -1.54) },
		{ V(0.8, 0.07, 0.06), V(0.64, 1.45, -1.54) },
		{ V(0.8, 0.07, 0.06), V(0.64, 1.3, -1.54) },
		{ V(0.8, 0.07, 0.06), V(0.64, 1.15, -1.54) },
	})
	put("Controller", C(9.6, -98, -10.5) * yaw, paint("5f6a62"), true)
	rod("Conduit", V(10.2, -96.1, -10.5), V(10.2, -86.8, -10.5), 0.3, GALV)
	rod("Conduit", V(10.2, -86.8, -10.5), V(4.8, -86.8, -10.5), 0.3, GALV)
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
	set(L.CageLamp.Lens.PointLight, { Brightness = 1.2, Range = 26 })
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
	part("DoorJamb", V(0.18, 10.5, 0.7), V(-17.92, -94.75, -146.35), SEC)
	part("DoorHead", V(0.18, 0.8, 9), V(-17.92, -89.6, -142), SEC)

	section(SA, "2_Services")
	run("SteamMain", { V(-20.4, -89.75, -145.25), V(-16.9, -89.75, -145.25), V(-16.9, -89.75, -150.5) }, 0.9, STEAM)
	flange(V(-17.85, -89.75, -145.25), "x", 0.9)
	flange(V(-16.9, -89.75, -149.8), "z", 0.9)
	for i = 0, 2 do
		tray(C(4.3, -87.1, -121.8 - 9.4 * (i + 0.5)) * yaw, 9.4)
	end
	for _, z in { -124, -133, -142 } do
		part("Trapeze", V(1.7, 0.12, 0.3), V(4.3, -87.32, z), BARE)
		rod("TrayRod", V(3.55, -86, z), V(3.55, -87.35, z), 0.1, BARE)
		rod("TrayRod", V(5.05, -86, z), V(5.05, -87.35, z), 0.1, BARE)
	end
	rod("Conduit", V(4.8, -86.6, -127.3), V(17.82, -86.6, -127.3), 0.26, GALV) -- the power feed of the terminal
	rod("Conduit", V(17.82, -86.6, -127.3), V(17.82, -96, -127.3), 0.26, GALV)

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
	solid("ShutterBox", {
		{ V(10, 1.2, 1.5), V(0, 0, 0) },
		{ V(0.3, 1.3, 1.7), V(-4.7, 0, 0) },
		{ V(0.3, 1.3, 1.7), V(4.7, 0, 0) },
		{ V(0.3, 1.3, 1.62), V(0, 0, 0) },
	})
	put("ShutterBox", C(0, -88.6, -110), SEC)
	solid("ShutterCurtain", {
		{ V(8.6, 0.5, 0.1), V(0, 0, 0) },
		{ V(8.6, 0.08, 0.2), V(0, 0.08, 0) },
		{ V(8.6, 0.08, 0.2), V(0, -0.1, 0) },
		{ V(8.6, 0.16, 0.34), V(0, -0.3, 0) },
	})
	put("ShutterCurtain", C(0, -90.2, -110), GALV)
	local sign = part("CheckpointPlate", V(7.6, 0.74, 0.05), C(0, -89.6, -109.47) * A(0, PI, 0), paint("27313a"))
	text(sign, Enum.NormalId.Front, { { "SECURITY ANTECHAMBER", 0.03, 0.1, 0.94, 0.8 } }, "e4e8e8")

	section(SA, "4_Lockers")
	local louvre = {}
	for i = 0, 3 do
		table.insert(louvre, { V(0.9, 0.07, 0.16), V(0, 2.35 - i * 0.16, -0.72) })
		table.insert(louvre, { V(0.9, 0.07, 0.16), V(0, -1.8 - i * 0.16, -0.72) })
	end
	local body = {
		{ V(1.77, 6, 1.36), V(0, 0.2, 0.02) },
		{ V(1.6, 0.45, 1.2), V(0, -3.02, 0.08) },
		{ V(1.77, 0.5, 1.36), C(0, 3.45, 0.02), "Wedge" },
		{ V(1.58, 5.7, 0.08), V(0, 0.2, -0.69) },
		{ V(0.12, 0.6, 0.12), V(0.58, 0.2, -0.76) },
		{ V(0.5, 0.24, 0.1), V(0, 1.45, -0.7) },
	}
	for _, q in louvre do
		table.insert(body, q)
	end
	solid("Locker", body, { -- the shadow gap around the door
		{ V(0.05, 5.8, 0.12), V(-0.81, 0.2, -0.7) },
		{ V(0.05, 5.8, 0.12), V(0.81, 0.2, -0.7) },
		{ V(1.66, 0.05, 0.12), V(0, 3.07, -0.7) },
		{ V(1.66, 0.05, 0.12), V(0, -2.67, -0.7) },
	})
	solid("LockerOpen", {
		{ V(1.77, 6, 1.36), V(0, 0.2, 0.02) },
		{ V(1.6, 0.45, 1.2), V(0, -3.02, 0.08) },
		{ V(1.77, 0.5, 1.36), C(0, 3.45, 0.02), "Wedge" },
	}, { { V(1.6, 4, 1.3), V(0, -0.65, -0.06) }, { V(1.6, 1.35, 1.3), V(0, 2.3, -0.06) } })
	solid("LockerDoor", { { V(1.58, 5.7, 0.07), V(0, 0, 0) }, { V(0.1, 5.3, 0.1), V(0, 0, -0.03) } })
	for _, p in P:GetChildren() do
		if p.Name == "Locker" then
			local cf = CFrame.lookAt(p.Position, p.Position + X)
			local forced = p.Position.Z < -132
			put(if forced then "LockerOpen" else "Locker", cf, paint("5d6b70"))
			if forced then -- its door is folded back over the next locker, flat
				put("LockerDoor", cf * C(1.8, 0.15, -0.84) * A(0, 0, math.rad(1.5)), paint("4e5a5e"))
			end
		end
	end

	section(SA, "5_Booth")
	local B = P.Booth
	look(B.HalfWallSouth, "UNS_L2_PaintedBand", COLD)
	look(B.HalfWallWest, "UNS_L2_PaintedBand", COLD)
	look(B.Mullion, "UNS_L7_PaintedSteel", "55616b")
	solid("BoothFrame", {
		{ V(8, 0.34, 0.44), V(4, 5.05, 0) },
		{ V(0.24, 5, 0.4), V(4, 2.5, 0) },
		{ V(0.24, 5, 0.4), V(7.88, 2.5, 0) },
		{ V(8, 0.18, 0.36), V(4, 1.4, 0) },
	})
	put("BoothFrame", C(10, -96.5, -133.7), SEC)
	solid("BoothLedge", { { V(8.3, 0.16, 0.94), V(3.85, 0, 0) }, { V(0.94, 0.16, 4.2), V(0, 0, 2) } })
	put("BoothLedge", C(10.3, -96.44, -133.7), RAIL)
	hide(B.Desk)
	solid("Desk", {
		{ V(2.6, 0.16, 2.1), V(0, 1.42, 0) },
		{ V(1.1, 2.7, 1.8), V(0.7, -0.05, 0.05) },
		{ V(0.12, 2.8, 1.8), V(-1.2, -0.05, 0.05) },
		{ V(2.4, 1.6, 0.1), V(0, 0.5, 0.85) },
		{ V(0.96, 0.75, 0.06), V(0.7, 0.85, -0.87) },
		{ V(0.96, 0.75, 0.06), V(0.7, 0, -0.87) },
		{ V(0.96, 0.75, 0.06), V(0.7, -0.85, -0.87) },
	})
	put("Desk", CFrame.lookAt(V(16.9, -98.5, -132), V(10, -98.5, -132)), paint("59645f"))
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
	solid("Console", {
		{ V(2.96, 3.6, 1.46), V(0, -0.1, 0) },
		{ V(2.7, 0.3, 1.2), V(0, -1.85, 0.05) },
		{ V(3, 0.34, 0.2), V(0, 1.72, -0.82) },
		{ V(3, 0.24, 0.2), V(0, -0.06, -0.82) },
		{ V(0.36, 1.6, 0.2), V(-1.32, 0.8, -0.82) },
		{ V(0.36, 1.6, 0.2), V(1.32, 0.8, -0.82) },
		{ V(2, 1.7, 0.9), V(0, 0.95, 1) },
		{ V(2.2, 0.75, 0.16), C(-0.35, -0.62, -0.78) * A(-0.12, 0, 0) },
		{ V(1.5, 0.07, 0.1), V(0, -1.2, -0.74) },
		{ V(1.5, 0.07, 0.1), V(0, -1.36, -0.74) },
		{ V(1.5, 0.07, 0.1), V(0, -1.52, -0.74) },
	})
	local tc = CFrame.lookAt(T.Body.Position, T.Body.Position - X)
	put("Console", tc, paint("6b7168"))
	local keys = {}
	for r = 0, 2 do
		for c = 0, 9 do
			table.insert(
				keys,
				{ V(0.15, 0.15, 0.08), C(-1.25 + c * 0.2, -0.44 - r * 0.19, -0.87 + r * 0.02) * A(-0.12, 0, 0) }
			)
		end
	end
	solid("Keys", keys)
	put("Keys", tc, { Mat.SmoothPlastic, "", "26292a" })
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
	set(L.RoomTube.Lens, { CFrame = C(0, -86.25, -136) }) -- centred on the room: it now reaches both sides of the booth wall
	set(L.RoomTube.Housing, { CFrame = C(0, -86.13, -136) })
	tube(C(0, -86.25, -136), 6.3)
	-- the graybox tube ran through the shutter roll and lit neither side of it; in front, it lights the threshold
	set(L.CheckpointTube.Lens, { CFrame = C(0, -88.25, -105) })
	set(L.CheckpointTube.Housing, { CFrame = C(0, -88.13, -105) })
	tube(C(0, -88.25, -105) * yaw, 6)
	fixture(L.VaultArchEmergency, C(0, -87.45, -149.2) * A(0, PI, 0), 1.3)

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
	set(L.RoomTube.Lens.SurfaceLight, { Brightness = 4, Range = 30, Angle = 170 }) -- shorter reach: cold light must not enter the vault
	set(L.CheckpointTube.Lens.SurfaceLight, { Brightness = 2, Range = 24, Angle = 160 })
	set(L.CRTGlow.PointLight, { Brightness = 0.35, Range = 5 }) -- green stays on the terminal
	set(L.TerminalLamp.Lens, { Color = Color3.fromHex("ffcf96") }) -- the one warm, human light in the room
	set(L.TerminalLamp.Lens.SpotLight, { Brightness = 2.4, Color = Color3.fromHex("ffbf7a") })
	for _, d in L.VaultArchEmergency:GetDescendants() do -- as the cold light runs out, the red takes over
		if d:IsA("Light") then
			set(d, { Brightness = 1.3 })
		end
	end
end

function M.revert()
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
function M.build(only)
	M.revert()
	for _, room in { FE, SA } do
		local f = Instance.new("Folder")
		f.Name, f.Parent = "Art076", room
	end
	if only ~= "SA" then
		lift()
	end
	if only ~= "FE" then
		antechamber()
	end
	return M.count()
end
function M.count()
	local out = {}
	for _, room in { FE, SA } do
		local p, i = 0, 0
		for _, root in room:GetDescendants() do
			if root.Name == "Art076" then
				for _, d in root:GetDescendants() do
					i += 1
					p += if d:IsA("BasePart") then 1 else 0
				end
				i += 1
			end
		end
		table.insert(out, `{room.Name}: +{p} parts, +{i} instances`)
	end
	return table.concat(out, "; ")
end
local state, roots
function M.show(on) -- client-side toggle
	if not state then
		state, roots = {}, {}
		for _, room in { FE, SA } do
			for _, d in room:GetDescendants() do
				if d.Name == "Art076" then
					table.insert(roots, { d, d.Parent })
				end
				for k, v in d:GetAttributes() do
					if k:sub(1, #TAG) == TAG then
						local prop = k:sub(#TAG + 1)
						table.insert(state, { d, prop, v, d[prop] })
					end
				end
			end
		end
	end
	for _, s in state do
		s[1][s[2]] = if on then s[4] else s[3]
	end
	for _, r in roots do
		r[1].Parent = if on then r[2] else nil
	end
end
return M
