-- #075B reversible mockup of MainCorridor and ServiceTunnel. NOT final art, NOT for M7_WORKING.
-- Only existing uploaded meshes, existing MaterialVariants, primitives and UIGradient surfaces: no new asset.
-- build() puts everything in <Room>.Mockup075B and remembers each graybox property it changes; revert() restores them.
local M = {}
local saved: { [Instance]: { [string]: any } } = {}
local roots = {}
local R = workspace.Facility.Rooms
local V, C, A = Vector3.new, CFrame.new, CFrame.Angles
local Mat = Enum.Material
local group

local function set(i, props)
	local s = saved[i] or {}
	saved[i] = s
	for k, v in props do
		if s[k] == nil then s[k] = i[k] end
		i[k] = v
	end
end
local function hide(i) set(i, { Transparency = 1 }) end
local function fin(p)
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
	p.Parent = group
	return p
end
local function part(name, size, cf, mat, variant, hex)
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame, p.Material, p.MaterialVariant, p.Color = name, size, if typeof(cf) == "Vector3" then C(cf) else cf, mat, variant, Color3.fromHex(hex)
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	return fin(p)
end
local STEEL = { Mat.Metal, "UNS_L7_GalvanisedSteel", "7a7a7a" }
local BARE = { Mat.Metal, "UNS_L7_BareSteel", "484848" }
local STEAM = { Mat.CorrodedMetal, "UNS_L7_ServicePipe", "7d5a42" }
local function paint(hex) return { Mat.Metal, "UNS_L7_PaintedSteel", hex } end
local function rod(name, a, b, d, s)
	local cf = CFrame.lookAt((a + b) / 2, b, if math.abs((b - a).Unit.Y) > 0.99 then Vector3.xAxis else Vector3.yAxis)
	local p = part(name, V((b - a).Magnitude, d, d), cf * A(0, math.pi / 2, 0), s[1], s[2], s[3])
	p.Shape = Enum.PartType.Cylinder
	return p
end
local function run(name, pts, d, s) -- pipe run; balls stand in for the elbow mesh
	for i = 1, #pts - 1 do
		rod(name, pts[i], pts[i + 1], d, s)
		if i > 1 then
			part(name .. "Elbow", V(d, d, d) * 1.04, pts[i], s[1], s[2], s[3]).Shape = Enum.PartType.Ball
		end
	end
end
local K = R.PowerRoom.Kit
local function mesh(model, piece, refPiece, cf, scale, look)
	local src = K[model]
	local ref, p = src[model .. "_" .. refPiece], src[model .. "_" .. piece]
	local rel = ref.CFrame:ToObjectSpace(p.CFrame)
	local n = p:Clone()
	scale = scale or Vector3.one
	n.Size = p.Size * scale
	n.CFrame = cf * C(rel.Position * scale) * rel.Rotation
	if look then
		if look[2] then n.Material, n.MaterialVariant = look[1], look[2] end
		n.Color = Color3.fromHex(look[3])
		local sa = n:FindFirstChildOfClass("SurfaceAppearance")
		if sa then sa.Color = Color3.fromHex(look[3]) end
	end
	return fin(n)
end
local FL = "Flange_-47.6"
local function flange(pos, axis, d, s)
	local cf = if axis == "x" then C(pos) elseif axis == "z" then C(pos) * A(0, math.pi / 2, 0) else C(pos) * A(0, 0, math.pi / 2)
	return mesh(FL, "Flange", "Flange", cf, Vector3.one * d, s)
end
local function gui(pos, normal, w, h, up)
	local p = part("Surface", V(w, h, 0.02), CFrame.lookAt(pos, pos + normal, up or Vector3.yAxis), Mat.SmoothPlastic, "", "000000")
	p.Transparency = 1
	local g = Instance.new("SurfaceGui")
	g.Face, g.SizingMode, g.PixelsPerStud, g.LightInfluence = Enum.NormalId.Front, Enum.SurfaceGuiSizingMode.PixelsPerStud, 20, 1
	g.Parent = p
	return g
end
local function fade(g, x, y, w, h, hex, a0, a1, rot) -- one gradient strip, opacity a0 -> a1
	local f = Instance.new("Frame")
	f.BorderSizePixel, f.BackgroundColor3 = 0, Color3.new(1, 1, 1)
	f.Position, f.Size = UDim2.fromScale(x, y), UDim2.fromScale(w, h)
	local u = Instance.new("UIGradient")
	u.Color = ColorSequence.new(Color3.fromHex(hex))
	u.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1 - a0), NumberSequenceKeypoint.new(0.35, 1 - (a0 * 0.45 + a1 * 0.55)), NumberSequenceKeypoint.new(1, 1 - a1) })
	u.Rotation = rot or 90
	u.Parent = f
	f.Parent = g
end
-- contact darkening where a wall (length len, along dir, inward normal n) meets floor and ceiling
local function contact(mid, n, len, floorY, ceilY, k)
	fade(gui(V(mid.X, floorY + 1.1, mid.Z) + n * 0.045, n, len, 2.2), 0, 0, 1, 1, "060606", 0, 0.42 * k)
	fade(gui(V(mid.X, ceilY - 1.6, mid.Z) + n * 0.045, n, len, 3.2), 0, 0, 1, 1, "050505", 0.38 * k, 0)
	local g = gui(V(mid.X, floorY + 0.02, mid.Z) + n * 0.9, Vector3.yAxis, len, 1.8, n)
	fade(g, 0, 0, 1, 1, "060606", 0, 0.45 * k)
end
local rng
local function streaks(pos, n, w, h, hex, a, count) -- pos = top centre
	local g = gui(pos - V(0, h / 2, 0) + n * 0.05, n, w, h)
	for _ = 1, count do
		local sw = rng:NextNumber(0.008, 0.07)
		fade(g, rng:NextNumber(0, 1 - sw), 0, sw, rng:NextNumber(0.35, 1), hex, a * rng:NextNumber(0.2, 0.8), 0)
	end
end
local function stencil(pos, n, w, h, text, hex, t)
	local g = gui(pos + n * 0.055, n, w, h)
	g.PixelsPerStud = 40
	local l = Instance.new("TextLabel")
	l.Size, l.BackgroundTransparency, l.TextScaled, l.Text = UDim2.fromScale(1, 1), 1, true, text
	l.FontFace = Font.new("rbxasset://fonts/families/RobotoCondensed.json", Enum.FontWeight.Bold)
	l.TextColor3, l.TextTransparency = Color3.fromHex(hex), t or 0.25
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.Parent = g
end
local function haze(a, b, w0, w1, hex, op)
	local p = part("Haze", V(0.1, 0.1, 0.1), C(a), Mat.SmoothPlastic, "", "000000")
	p.Transparency = 1
	local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
	a0.Parent, a1.Parent = p, p
	a1.Position = b - a
	local bm = Instance.new("Beam")
	bm.Attachment0, bm.Attachment1, bm.Width0, bm.Width1, bm.FaceCamera, bm.Segments = a0, a1, w0, w1, true, 1
	bm.Color, bm.LightEmission, bm.LightInfluence = ColorSequence.new(Color3.fromHex(hex)), 1, 0
	bm.Transparency = NumberSequence.new(1 - op, 1)
	bm.Parent = p
end
local function cage(L, cf, s)
	hide(L.Housing) hide(L.Lens)
	mesh("CageLamp_PassageLamp", "Housing", "Housing", cf, Vector3.one * s)
	local lit = L.Lens.Material == Mat.Neon
	local l = mesh("CageLamp_PassageLamp", "Lens", "Housing", cf, Vector3.one * s)
	if not lit then l.Material, l.Color = Mat.Glass, Color3.fromHex("464e54") end
end
local function section(room, name)
	local f = Instance.new("Folder")
	f.Name, f.Parent = name, roots[room]
	group = f
end

local BT = K.Band_N1.Position.Y + K.Band_N1.Size.Y / 2 -- PowerRoom band top: one datum line through the facility
local function band(mid, n, len, hex)
	local size = if math.abs(n.X) > 0.5 then V(0.06, BT + 100, len) else V(len, BT + 100, 0.06)
	part("Band", size, V(mid.X, (BT - 100) / 2, mid.Z) + n * 0.01, Mat.Concrete, "UNS_L2_PaintedBand", hex)
	local ls = if math.abs(n.X) > 0.5 then V(0.1, 0.14, len) else V(len, 0.14, 0.1)
	part("BandLine", ls, V(mid.X, BT + 0.07, mid.Z) + n * 0.01, Mat.Concrete, "UNS_L4_CeilingConcrete", "5a5a5a")
end
local function shell(room, wall, floor, ceil)
	for _, p in R[room].Shell:GetChildren() do
		if p.Name:find("Floor") then set(p, { MaterialVariant = "UNS_L3_WornFloor", Color = Color3.fromHex(floor) })
		elseif p.Name:find("Ceiling") then set(p, { MaterialVariant = "UNS_L4_CeilingConcrete", Color = Color3.fromHex(ceil) })
		else set(p, { MaterialVariant = "UNS_L1_FormworkConcrete", Color = Color3.fromHex(wall) }) end
	end
end

local function corridor()
	local MC = R.MainCorridor
	local P, L = MC.Props, MC.Lights
	local COLD = "c9d9ea"
	section("MainCorridor", "1_Shell")
	shell("MainCorridor", "ffffff", "ffffff", "ffffff")
	for _, d in P.Structure:GetChildren() do set(d, { MaterialVariant = "UNS_L1_FormworkConcrete", Color = Color3.fromHex("e6ecf2") }) end
	for _, x in { -1, 1 } do
		local n = V(-x, 0, 0)
		band(V(6 * x, 0, -42), n, 52, COLD)
		contact(V(6 * x, 0, -42), n, 52, -100, -88, 1)
		for z = -20, -60, -8 do
			part("PierBand", V(1.06, BT + 100, 1.28), V(5.5 * x, (BT - 100) / 2, z), Mat.Concrete, "UNS_L2_PaintedBand", "c0d0e0")
			part("PierLine", V(1.1, 0.14, 1.32), V(5.5 * x, BT + 0.07, z), Mat.Concrete, "UNS_L4_CeilingConcrete", "5a5a5a")
			part("PierCap", V(1.1, 0.35, 1.36), V(5.5 * x, -89.18, z), unpack(BARE))
		end
	end
	for _, w in { { -11, -70, 0, -1, 10 }, { 11, -70, 0, -1, 10 }, { -10.5, -98, 0, 1, 11 }, { 10.5, -98, 0, 1, 11 }, { -14, -93.5, 1, 0, 9 }, { -14, -74.5, 1, 0, 9 }, { 14, -92.5, -1, 0, 11 }, { 14, -75.5, -1, 0, 11 } } do
		local mid, n = V(w[1], 0, w[2]), V(w[3], 0, w[4])
		band(mid, n, w[5], COLD)
		contact(mid, n, w[5], -100, -84, 1)
	end
	section("MainCorridor", "2_Services")
	local J = P.Junction
	set(P.Pipes.PipeLow, { MaterialVariant = STEAM[2], Color = Color3.fromHex(STEAM[3]) })
	set(P.Pipes.PipeHigh, { MaterialVariant = STEEL[2], Color = Color3.fromHex(STEEL[3]) })
	set(P.Pipes.PipeConduit, { MaterialVariant = BARE[2], Color = Color3.fromHex(BARE[3]) })
	for z = -20, -60, -8 do
		part("Trapeze", V(2.1, 0.12, 0.3), V(-4.2, -90.17, z), unpack(BARE))
		rod("TrapezeRod", V(-3.2, -89, z), V(-3.2, -90.2, z), 0.1, BARE)
		part("TrayBar", V(1.7, 0.12, 0.3), V(4.3, -89.62, z), unpack(BARE))
		rod("TrayRod", V(3.5, -89, z), V(3.5, -89.65, z), 0.1, BARE)
	end
	for _, z in { -24, -40, -56, -67.6 } do flange(V(-4.6, -89.7, z), "z", 0.8, STEAM) end
	run("SteamMain", { V(-4.6, -89.7, -67), V(-4.6, -89.7, -70.9), V(-13, -89.7, -70.9), V(-13, -89.7, -76.6), V(-13, -89, -77.6), V(-13, -89, -80.2), V(-16.2, -89, -80.2) }, 0.8, STEAM)
	flange(V(-9, -89.7, -70.9), "x", 0.8, STEAM)
	flange(V(-14.15, -89, -80.2), "x", 0.8, STEAM)
	local function tray(cf, len)
		mesh("TrayMain_0", "Tray", "Tray", cf, V(len / 8, 1, 1))
		mesh("TrayMain_0", "Cables", "Tray", cf, V(len / 8, 1, 1))
	end
	local yaw = A(0, math.pi / 2, 0)
	for i = 0, 5 do tray(C(4.3, -89.4, -16 - 8.8 * (i + 0.5)) * yaw, 8.8) end
	tray(C(4.3, -88.55, -69.3) * yaw * A(0, 0, math.rad(90)), 1.9)
	for i = 0, 2 do tray(C(4.3, -87.6, -69.2 - 9.6 * (i + 0.5)) * yaw, 9.6) end
	for _, z in { -78, -88 } do rod("TrayRod", V(3.6, -84, z), V(3.6, -87.8, z), 0.1, BARE) rod("TrayRod", V(5, -84, z), V(5, -87.8, z), 0.1, BARE) end
	for _, p in J:GetChildren() do
		if p.Name == "CrossPipe" or p.Name == "RecessPipe" then set(p, { MaterialVariant = if p.Material == Mat.Metal then STEEL[2] else STEAM[2], Color = Color3.fromHex(if p.Material == Mat.Metal then STEEL[3] else STEAM[3]) })
		elseif p.Name == "Column" then set(p, { MaterialVariant = "UNS_L1_FormworkConcrete", Color = Color3.fromHex("e6ecf2") })
		elseif p.Name == "ColumnCollar" then set(p, { MaterialVariant = BARE[2], Color = Color3.fromHex("5a5a5a") })
		elseif p.Name:find("Bulkhead") then set(p, { MaterialVariant = "UNS_L7_PaintedSteel", Color = Color3.fromHex("8a3a30") })
		elseif p.Name == "DoorLeafOpen" then set(p, { MaterialVariant = "UNS_L7_PaintedSteel", Color = Color3.fromHex("6a747c") }) end
	end
	section("MainCorridor", "3_Cabinets")
	for _, p in P:GetChildren() do if p.Name:find("^Cabinet") then hide(p) end end
	for _, z in { -24, -56 } do
		local cf = C(5.654, -96.35, z) * A(0, math.pi / 2, 0)
		for _, q in { "Body", "Trim", "Face" } do mesh("Switchgear_1", q, "Body", cf, nil, if q == "Body" then { nil, nil, "8d9bab" } else nil) end
	end
	for _, z in { -24, -40, -56 } do
		for _, dz in { -0.8, 0.8 } do
			rod("Drop", V(5.83, -93, z + dz), V(5.83, -89.4, z + dz), 0.3, STEEL)
			rod("DropIn", V(5.9, -89.4, z + dz), V(4.8, -89.4, z + dz), 0.3, STEEL)
		end
	end
	local g = paint("5c6873") -- bay 3: the open cabinet under the dead tube
	part("OpenBack", V(0.06, 6.5, 3.2), V(5.94, -96.75, -40), unpack(paint("3c444c")))
	for _, s in { -1.57, 1.57 } do part("OpenSide", V(1.06, 6.6, 0.08), V(5.48, -96.7, -40 + s), unpack(g)) end
	for _, y in { -99.9, -93.45 } do part("OpenCap", V(1.06, 0.1, 3.2), V(5.48, y, -40), unpack(g)) end
	part("OpenDoor", V(0.1, 6.3, 3.1), V(4.89, -96.75, -36.8), unpack(g))
	part("OpenDoorStiff", V(0.06, 5.4, 0.14), V(4.83, -96.75, -36.8), unpack(BARE))
	for i, dz in { -0.7, 0, 0.7 } do
		part("Busbar", V(0.08, 4.6, 0.2), V(5.82, -96.2, -40 + dz), Mat.Metal, "UNS_L7_BareSteel", "8a5a38")
		part("Breaker", V(0.34, 0.9, 0.5), V(5.72, -95, -40 + dz), Mat.SmoothPlastic, "", "1c1d1e")
		if i ~= 2 then part("Breaker", V(0.34, 0.9, 0.5), V(5.72, -96.6, -40 + dz), Mat.SmoothPlastic, "", "1c1d1e") end
		run("Lead", { V(5.6, -97.1, -40 + dz), V(5.45, -98.4, -40 + dz * 0.7), V(5.5, -99.8, -40 + dz * 0.3) }, 0.14, { Mat.Rubber, "", if i == 1 then "5a2420" else "1c1d1e" })
	end
	part("Log", V(0.03, 0.9, 0.65), V(4.8, -95.2, -36.6), Mat.SmoothPlastic, "", "8a8474")
	section("MainCorridor", "4_Fixtures")
	for _, n in { "Tube1", "Tube2Dead", "Tube3", "FarEndColdSource" } do
		local t = L[n]
		hide(t.Housing) hide(t.Lens)
		local dead = n == "Tube2Dead"
		local cf = C(t.Housing.Position - V(0, 0.12, 0)) * (if n == "FarEndColdSource" then C() else yaw)
		if dead then cf = C(0, -88.62, -40) * A(math.rad(9), 0, 0) * yaw end
		mesh("Fluorescent_-89", "Housing", "Housing", cf, V(1.55, 1.3, 1.2))
		local l = mesh("Fluorescent_-89", "Lens", "Housing", cf, V(1.55, 1.3, 1.2))
		l.Color = t.Lens.Color
		if dead then l.Material = Mat.Glass rod("Lead", V(0.1, -88, -42.6), V(0, -89, -42.9), 0.07, { Mat.Rubber, "", "1c1d1e" }) end
	end
	cage(L.JunctionCageLamp, C(0, -88.3, -84) * A(-math.pi / 2, 0, 0), 1.9)
	cage(L.ContainmentLamp, C(6.6, -91.9, -97.7) * A(0, math.pi, 0), 1.1)
	haze(V(0, -88, -97), V(0, -99, -92), 5, 11, "7fb8d9", 0.1)
	section("MainCorridor", "5_Signs")
	stencil(V(-6, -93, -32), V(1, 0, 0), 5.6, 0.95, "POWER ROOM  \u{2192}", "b8c4cc")
	stencil(V(-6, -94.05, -32), V(1, 0, 0), 5.6, 0.75, "VAULT CHAMBER  \u{2192}", "b8c4cc", 0.4)
	stencil(V(6, -93, -48), V(-1, 0, 0), 5.6, 0.95, "\u{2192}  FREIGHT ELEVATOR", "b8c4cc", 0.35)
	stencil(V(-14, -93.4, -93.5), V(1, 0, 0), 5.4, 1, "\u{2190}  POWER ROOM", "c8a468")
	streaks(V(-6, -90, -48), V(1, 0, 0), 4.5, 5, "0c0d0e", 0.5, 11)
	streaks(V(6, -89.6, -32), V(-1, 0, 0), 3, 5.5, "0c0d0e", 0.45, 8)
	streaks(V(-9, -89.8, -70), V(0, 0, -1), 2, 5, "2a1a10", 0.5, 8)
end

local function tunnel()
	local ST = R.ServiceTunnel
	local P, L = ST.Props, ST.Lights
	section("ServiceTunnel", "1_Shell")
	shell("ServiceTunnel", "dcdacb", "cfcabb", "d8d4c8")
	local walls = { { V(-61, 0, -127), V(1, 0, 0), 38 }, { V(-53, 0, -123), V(-1, 0, 0), 30 }, { V(-40.5, 0, -146), V(0, 0, 1), 41 }, { V(-36.5, 0, -138), V(0, 0, -1), 33 } }
	for _, w in walls do
		contact(w[1], w[2], w[3], -100, -89, 1.1)
		fade(gui(V(w[1].X, -98, w[1].Z) + w[2] * 0.03, w[2], w[3], 4), 0, 0, 1, 1, "0b0d0a", 0, 0.34) -- tide line
	end
	band(V(-61, 0, -109.7), V(1, 0, 0), 3.6, "e0e0d0") -- the facility paint stops at the first rib
	band(V(-53, 0, -109.7), V(-1, 0, 0), 3.6, "e0e0d0")
	band(V(-22, 0, -146), V(0, 0, 1), 3.2, "e0e0d0")
	band(V(-22, 0, -138), V(0, 0, -1), 3.2, "e0e0d0")
	section("ServiceTunnel", "2_Ribs")
	for _, p in P:GetChildren() do if p.Name == "Bracket" then hide(p) end end
	local function rib(o) -- o: tunnel axis = local Z, centre of floor
		local c = { Mat.Concrete, "UNS_L1_FormworkConcrete", "c2c4be" }
		for _, s in { -1, 1 } do
			part("RibPier", V(0.18, 11, 1.6), o * C(3.91 * s, 5.5, 0), unpack(c))
			part("RibHaunch", V(0.9, 3.3, 1.6), o * C(3.1 * s, 10.1, 0) * A(0, 0, math.rad(45 * s)), unpack(c))
		end
		part("RibCrown", V(8, 0.45, 1.6), o * C(0, 10.82, 0), unpack(c))
	end
	for z = -112, -136, -8 do rib(C(-57, -100, z)) end
	for x = -48, -24, 8 do rib(C(x, -100, -142) * A(0, math.pi / 2, 0)) end
	section("ServiceTunnel", "3_Steam")
	hide(P.PipeA_W) hide(P.PipeB_N)
	set(P.PipeA_E, { MaterialVariant = STEEL[2], Color = Color3.fromHex("6a6a66") })
	set(P.PipeB_S, { MaterialVariant = STEEL[2], Color = Color3.fromHex("6a6a66") })
	part("ReturnElbow", V(0.64, 0.64, 0.64), V(-53.4, -89.7, -138.5), STEEL[1], STEEL[2], "6a6a66").Shape = Enum.PartType.Ball
	run("SteamMain", { V(-60.25, -90.5, -107.6), V(-60.25, -90.5, -145.25), V(-19.6, -90.5, -145.25) }, 1.05, STEAM)
	for _, z in { -108.4, -118, -130, -143.6 } do flange(V(-60.25, -90.5, z), "z", 1.05, STEAM) end
	for _, x in { -58.6, -54.6, -44, -32, -20.4 } do flange(V(x, -90.5, -145.25), "x", 1.05, STEAM) end
	section("ServiceTunnel", "4_BendStation")
	local vb = R.PowerRoom.Composition["7_PipeEnds"]
	for _, q in { "Valve_Body", "Valve_Wheel" } do
		local n = vb[q]:Clone()
		local o = C(vb.Valve_Body.Position)
		n.Size *= 1.25
		n.CFrame = C(-56.6, -90.5, -145.25) * A(0, math.pi, 0) * C((o:ToObjectSpace(vb[q].CFrame)).Position * 1.25) * vb[q].CFrame.Rotation
		if q == "Valve_Wheel" then n.Color = Color3.fromHex("9a4234") end
		fin(n)
	end
	part("GaugeBoard", V(3.4, 2.1, 0.1), V(-58.4, -94.9, -145.94), unpack(paint("5a6058")))
	for i = 0, 2 do
		local x = -59.5 + i * 1.1
		rod("Gauge", V(x, -94.5, -145.95), V(x, -94.5, -145.82), 0.8, { Mat.SmoothPlastic, "", "9a927c" })
		part("Needle", V(0.05, 0.34, 0.02), C(x, -94.42, -145.81) * A(0, 0, math.rad(50 - i * 40)), Mat.SmoothPlastic, "", "201816")
		rod("Impulse", V(x, -93.9, -145.9), V(x, -90.8, -145.9), 0.13, BARE)
	end
	part("PressureLog", V(0.7, 0.95, 0.04), V(-58.4, -95.45, -145.86), Mat.SmoothPlastic, "", "8f8872")
	set(P.BendBox, { MaterialVariant = "UNS_L7_PaintedSteel", Color = Color3.fromHex("6a6e62") })
	hide(P.ValveWheel)
	part("StopPlate", V(0.06, 1.8, 1.8), V(-60.96, -94.5, -139.5), unpack(paint("4a4e48")))
	local w = vb.Valve_Wheel:Clone()
	w.Size *= 1.3
	w.CFrame = C(-60.84, -94.5, -139.5) * A(0, -math.pi / 2, 0) * vb.Valve_Wheel.CFrame.Rotation
	fin(w)
	section("ServiceTunnel", "5_Fixtures")
	cage(L.LampLegA, C(-60.7, -92.3, -122) * A(0, -math.pi / 2, 0), 1.1)
	cage(L.LampBendDead, C(-60.7, -92.3, -142) * A(0, -math.pi / 2, 0), 1.1)
	cage(L.LampLegB, C(-34, -92.3, -145.7) * A(0, math.pi, 0), 1.1)
	cage(L.LampBend, C(-57, -89.3, -142) * A(-math.pi / 2, 0, 0), 1.3)
	haze(V(-57, -89.6, -142), V(-57, -99.5, -142), 1.2, 7, "e8a64a", 0.06)
	section("ServiceTunnel", "6_Water")
	for _, s in { { -61, -118, 3 }, { -61, -130.5, 5 }, { -61, -143.6, 2.6 } } do
		streaks(V(s[1], -91, s[2]), V(1, 0, 0), s[3], 8, "0a0b09", 0.75, 16)
		streaks(V(s[1], -91, s[2]), V(1, 0, 0), s[3] * 0.4, 5, "3a2012", 0.7, 8)
	end
	for _, s in { { -54.8, 3 }, { -44, 4 }, { -28, 5 } } do
		streaks(V(s[1], -91, -146), V(0, 0, 1), s[2], 8, "0a0b09", 0.75, 14)
		streaks(V(s[1], -91, -146), V(0, 0, 1), s[2] * 0.35, 5, "3a2012", 0.7, 7)
	end
	streaks(V(-53, -90, -126), V(-1, 0, 0), 5, 9, "0a0b09", 0.6, 14)
	stencil(V(-53, -94.6, -114), V(-1, 0, 0), 2.8, 0.6, "\u{2192}  POWER ROOM", "a89c80", 0.35)
	stencil(V(-48, -94.6, -146), V(0, 0, 1), 3.4, 0.6, "SECURITY ANTECHAMBER  \u{2192}", "a89c80", 0.35)
end

function M.lights() -- optional lighting proposal: same lights, same count, same shadows
	local a, b = R.MainCorridor.Lights, R.ServiceTunnel.Lights
	local function tune(m, props) set(m:FindFirstChildWhichIsA("Light", true), props) end
	tune(a.FarEndColdSource, { Brightness = 3.4, Range = 34 })
	tune(a.Tube1, { Brightness = 2.4 })
	tune(a.Tube3, { Brightness = 1.6 })
	tune(b.LampLegA, { Brightness = 1.2, Range = 17 })
	tune(b.LampLegB, { Brightness = 1.2, Range = 17 })
	tune(b.LampBend, { Brightness = 2.2, Range = 20 })
end
function M.build()
	M.revert()
	rng = Random.new(75)
	for _, r in { "MainCorridor", "ServiceTunnel" } do
		local f = Instance.new("Folder")
		f.Name = "Mockup075B"
		roots[r] = f
	end
	corridor()
	tunnel()
	local n = {}
	for r, f in roots do
		f.Parent = R[r]
		local p, t = 0, 0
		for _, d in f:GetDescendants() do t += 1 if d:IsA("BasePart") then p += 1 end end
		table.insert(n, `{r} parts {p} instances {t}`)
	end
	return table.concat(n, "; ")
end
function M.revert()
	for i, s in saved do for k, v in s do i[k] = v end end
	table.clear(saved)
	for r in { MainCorridor = 1, ServiceTunnel = 1 } do
		local f = R[r]:FindFirstChild("Mockup075B")
		if f then f:Destroy() end
	end
end
return M
