--!strict
-- #074 PowerRoom lighting, approved for M7_WORKING. Edit mode, command bar or Studio MCP execute_luau, on a place with
-- the #073 composition. Idempotent. REVERT = true restores the approved #073 state exactly.
-- Changes the PowerRoom lights and one global value, Lighting.Grade.Contrast (all six rooms). No script: the flashlight
-- and the powered tube brightness live in src/shared/Config (Flashlight, ElectricalTask).
-- Lights: 8 of 8 in the room (one new, T2MaintenanceLamp), still 2 shadows. CeilingTubeDim stays dim, because
-- TaskService raises it to ElectricalTask.TubeBrightness at power-on.
local REVERT = false
-- Contact shadows are deferred (owner); their placement code is in this file at commit 196e8b1.

local V = Vector3.new
local room = workspace.Facility.Rooms.PowerRoom
local lights, kit = room.Lights, room.Kit
local lastLamp = lights:FindFirstChild("T2MaintenanceLamp")
if lastLamp then
	lastLamp:Destroy()
end

game:GetService("Lighting").Grade.Contrast = if REVERT then 0.1 else 0.05
lights.CeilingTubeDim.Lens.SurfaceLight.Brightness = 0.65 -- as in #073: 0.75 weakened the power-on jump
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

local n, shadows = 0, 0
for _, d in room:GetDescendants() do
	if d:IsA("Light") then
		n += 1
		shadows += if (d :: any).Shadows then 1 else 0
	end
end
assert(n == 8 and shadows == 2, `light budget: {n} lights, {shadows} shadows`)
return { lights = n, shadows = shadows }
