--!strict
-- #074 candidate S6 and its helpers, as tested. Client, Play session, after M7_074_LightingHarness.luau (H = _G.H).
-- Experiment only, superseded by M7_PowerRoomLighting_Patch.luau: the T2 lamp here hangs 1 stud off its pilaster.
local H: any = _G.H
local AS = game:GetService("AssetService")
local V = Vector3.new
game:GetService("UserInputService").MouseIconEnabled = false
H.powered = false -- true after a real power-on: the code then owns the tube (1.4)
local P = "PowerRoom.Lights."
local function emitter(cf: CFrame, l: any)
	local e = Instance.new("Part")
	e.Anchored, e.CanCollide, e.CanQuery, e.CanTouch, e.CastShadow = true, false, false, false, false
	e.Transparency, e.Size, e.CFrame = 1, Vector3.one * 0.2, cf
	local s = Instance.new("SpotLight")
	s.Face, s.Brightness, s.Range, s.Angle = Enum.NormalId.Front, l.b, l.r, l.a
	s.Color, s.Shadows = Color3.fromHex(l.c), l.sh or false
	s.Parent = e
	H.add(e, workspace)
end
-- Maintenance lamp on pilaster N-51: a clone of the approved tunnel-door lamp, shifted; the light is the emitter.
local function t2lamp(l: any)
	local off = CFrame.new(5.93, 0.35, 1.2)
	for _, src in { H.light(P .. "TunnelDoorLamp"), H.light("PowerRoom.Kit.CageLamp_TunnelDoorLamp") } do
		local c = src:Clone()
		for _, d in c:GetDescendants() do
			if d:IsA("Light") then
				d:Destroy()
			end
		end
		for _, d in if c:IsA("BasePart") then { c } else c:GetDescendants() do
			if d:IsA("BasePart") then
				d.CFrame = off * d.CFrame
			end
		end
		H.add(c, workspace)
	end
	emitter(CFrame.lookAt(V(-51, -89.5, -103.7), V(-41, -89, -100)), l)
end
-- Contact shadows: two runtime alpha textures (EditableImage, black RGB). Production needs two small uploads.
local function img(fn: (number, number) -> number)
	local n = 128
	local e = AS:CreateEditableImage({ Size = Vector2.new(n, n) })
	local b = buffer.create(n * n * 4)
	for y = 0, n - 1 do
		for x = 0, n - 1 do
			local a = math.floor(math.clamp(fn((x + 0.5) / n, (y + 0.5) / n), 0, 1) * 255 + 0.5)
			buffer.writeu32(b, (y * n + x) * 4, bit32.lshift(a, 24))
		end
	end
	e:WritePixelsBuffer(Vector2.zero, Vector2.new(n, n), b)
	return Content.fromObject(e)
end
local function ss(t: number)
	t = math.clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end
local boxImg = img(function(u, v)
	local dx, dy = math.max(0, math.abs(u - 0.5) - 0.22) / 0.28, math.max(0, math.abs(v - 0.5) - 0.22) / 0.28
	return ss(1 - math.sqrt(dx * dx + dy * dy))
end)
local edgeImg = img(function(u, v)
	return (1 - v) ^ 2.2 * ss(math.min(u, 1 - u) / 0.06)
end)
local function patch(image: any, cf: CFrame, w: number, d: number, alpha: number)
	local p = Instance.new("Part")
	p.Name, p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = "Contact", true, false, false, false, false
	p.Transparency, p.Size, p.CFrame = 1, V(w, 0.05, d), cf
	local dc = Instance.new("Decal") :: any
	dc.Face, dc.TextureContent, dc.Transparency, dc.Parent = Enum.NormalId.Top, image, 1 - alpha, p
	H.add(p, workspace)
end
local function contact(k: number)
	local function box(x, z, w, d, t)
		patch(boxImg, CFrame.new(x, -99.99, z), w, d, t * k)
	end
	local function edge(x, z, len, depth, dir, t) -- starts on the wall or cabinet line, fades along dir
		patch(edgeImg, CFrame.lookAt(V(x, -99.99, z), V(x, -99.99, z) + dir) * CFrame.new(0, 0, -depth / 2), len, depth, t * k)
	end
	box(-60, -80, 8.4, 5.6, 0.9)
	box(-48, -100, 8.4, 5.6, 0.9)
	edge(-64.3, -77.55, 7.1, 1.5, -Vector3.zAxis, 0.9)
	edge(-50.3, -77.55, 7.1, 1.5, -Vector3.zAxis, 0.9)
	edge(-68.5, -91, 8.8, 1.7, Vector3.xAxis, 0.8)
	edge(-69.95, -91, 30, 1.4, Vector3.xAxis, 0.5)
	edge(-40.05, -97.5, 17, 1.4, -Vector3.xAxis, 0.5)
	edge(-55, -76.05, 30, 1.4, -Vector3.zAxis, 0.5)
	edge(-65.5, -105.95, 9, 1.4, Vector3.zAxis, 0.5)
	edge(-46.5, -105.95, 13, 1.4, Vector3.zAxis, 0.5)
end
H.variants.S6 = function()
	if not H.powered then
		H.set(H.light(P .. "CeilingTubeDim.Lens.SurfaceLight"), { Brightness = 0.75 }) -- was 0.65
	end
	H.set(H.light(P .. "TubeSpillFill.Emitter"), { Position = V(-55, -90.5, -91) }) -- was y -87
	H.set(H.light(P .. "TubeSpillFill.Emitter.PointLight"), { Brightness = 0.7, Range = 22 }) -- was 0.35 / 20
	t2lamp({ b = 2.4, r = 15, a = 110, c = "D6C8B0" }) -- new, 8th light, no shadow
	H.set(H.light(P .. "PassageLamp.Lens.PointLight"), { Enabled = false }) -- was 0.8 / 12; becomes the spot below
	emitter(CFrame.lookAt(V(-27, -91, -88.1), V(-30.5, -91.5, -80.6)), { b = 1.9, r = 16, a = 150, c = "E8A64A" })
	contact(0.75)
end
return "variants ready"
