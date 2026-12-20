--!strict
-- #074 PowerRoom lighting candidate S6 (NOT approved: waits for the owner's artistic gate). Edit mode, command bar or
-- Studio MCP execute_luau, on a place with the #073 composition. Idempotent.
-- REVERT = true restores the approved #073 lights exactly. Changes PowerRoom only: no global Lighting, no script.
-- Lights: 8 of 8 in the room (one new, T2MaintenanceLamp), still 2 shadows. CeilingTubeDim stays under 1.4, because
-- TaskService raises it to 1.4 at power-on.
local REVERT = false
-- Contact shadows need two small alpha textures (soft box, soft edge), not uploaded yet: 0 skips them.
local CONTACT_BOX, CONTACT_EDGE = 0, 0

local V = Vector3.new
local room = workspace.Facility.Rooms.PowerRoom
local lights, kit = room.Lights, room.Kit
for _, old in { lights:FindFirstChild("T2MaintenanceLamp"), room:FindFirstChild("ContactShadows") } do
	old:Destroy()
end

lights.CeilingTubeDim.Lens.SurfaceLight.Brightness = if REVERT then 0.65 else 0.75
local fill = lights.TubeSpillFill.Emitter
fill.Position = if REVERT then V(-55, -87, -91) else V(-55, -90.5, -91)
fill.PointLight.Brightness = if REVERT then 0.35 else 0.7
fill.PointLight.Range = if REVERT then 20 else 22

local function emitter(parent: Instance, cf: CFrame, brightness: number, range: number, angle: number, hex: string)
	local e = Instance.new("Part")
	e.Name, e.Anchored, e.CanCollide, e.CanQuery, e.CanTouch, e.CastShadow = "Emitter", true, false, false, false, false
	e.Transparency, e.Size, e.CFrame = 1, Vector3.one * 0.2, cf
	local s = Instance.new("SpotLight")
	s.Face, s.Brightness, s.Range, s.Angle = Enum.NormalId.Front, brightness, range, angle
	s.Color, s.Shadows = Color3.fromHex(hex), false
	s.Parent = e
	e.Parent = parent
end

-- The passage lamp becomes a wide spot that lights the valve instead of the wall behind it.
local passage = lights.PassageLamp
for _, old in { passage.Lens:FindFirstChildWhichIsA("Light"), passage:FindFirstChild("Emitter") } do
	old:Destroy()
end
if REVERT then
	local p = Instance.new("PointLight")
	p.Brightness, p.Range, p.Color, p.Shadows = 0.8, 12, Color3.fromHex("E8A64A"), false
	p.Parent = passage.Lens
	return "lighting reverted to #073"
end
emitter(passage, CFrame.lookAt(V(-27, -91, -88.1), V(-30.5, -91.5, -80.6)), 1.9, 16, 150, "E8A64A")

-- New maintenance lamp on pilaster N-51: the approved tunnel-door lamp with its mounting stub, shifted.
-- Bottom edge at y -89.7: 0.19 above a walking spectator camera, but a jumping one can touch it, like the door lamp
-- (comp_camera.py).
local lamp = Instance.new("Model")
lamp.Name = "T2MaintenanceLamp"
local shift = V(5.93, 0.6, 0.16) -- the stub ends on the shaft face at z -105.84 (its bounding box is 1 stud deeper)
for _, name in { "CageLamp_TunnelDoorLamp", "Conduit_TunnelLamp" } do
	local src = kit[name]
	for _, p in if src:IsA("BasePart") then { src } else src:GetChildren() do
		local c = p:Clone()
		c.CFrame += shift
		c.Parent = lamp
	end
end
emitter(lamp, CFrame.lookAt(V(-51, -89.25, -104.74), V(-41, -88.75, -101.04)), 2.4, 15, 110, "D6C8B0")
lamp.Parent = lights

if CONTACT_BOX > 0 and CONTACT_EDGE > 0 then
	local folder = Instance.new("Folder")
	folder.Name = "ContactShadows"
	local function patch(id: number, cf: CFrame, w: number, d: number, alpha: number)
		local p = Instance.new("Part")
		p.Name, p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow =
			"Contact", true, false, false, false, false
		p.Transparency, p.Size, p.CFrame = 1, V(w, 0.05, d), cf
		local dc = Instance.new("Decal")
		dc.Face, dc.TextureContent = Enum.NormalId.Top, Content.fromAssetId(id)
		dc.Transparency = 1 - alpha * 0.75
		dc.Parent = p
		p.Parent = folder
	end
	local function box(x: number, z: number) -- under a transformer
		patch(CONTACT_BOX, CFrame.new(x, -99.99, z), 8.4, 5.6, 0.9)
	end
	-- starts on the wall or cabinet line and fades along dir
	local function edge(x: number, z: number, len: number, depth: number, dir: Vector3, alpha: number)
		local from = V(x, -99.99, z)
		patch(CONTACT_EDGE, CFrame.lookAt(from, from + dir) * CFrame.new(0, 0, -depth / 2), len, depth, alpha)
	end
	box(-60, -80)
	box(-48, -100)
	edge(-64.3, -77.55, 7.1, 1.5, -Vector3.zAxis, 0.9)
	edge(-50.3, -77.55, 7.1, 1.5, -Vector3.zAxis, 0.9)
	edge(-68.5, -91, 8.8, 1.7, Vector3.xAxis, 0.8)
	edge(-69.95, -91, 30, 1.4, Vector3.xAxis, 0.5)
	edge(-40.05, -97.5, 17, 1.4, -Vector3.xAxis, 0.5)
	edge(-55, -76.05, 30, 1.4, -Vector3.zAxis, 0.5)
	edge(-65.5, -105.95, 9, 1.4, Vector3.zAxis, 0.5)
	edge(-46.5, -105.95, 13, 1.4, Vector3.zAxis, 0.5)
	folder.Parent = room
end

local n, shadows = 0, 0
for _, d in room:GetDescendants() do
	if d:IsA("Light") then
		n += 1
		shadows += if (d :: any).Shadows then 1 else 0
	end
end
assert(n == 8 and shadows == 2, `light budget: {n} lights, {shadows} shadows`)
return { lights = n, shadows = shadows, contact = room:FindFirstChild("ContactShadows") ~= nil }
