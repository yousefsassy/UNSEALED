--!strict
-- M3 electrical task objects (Studio-owned). Run once in Edit mode on a place restored from
-- UNSEALED_M2_AFTER_FIXED.rbxl / UNSEALED_M3_BEFORE.rbxl. Refuses to run twice.
--   1. JunctionBoxWall.Panel: PromptAttachment + ProximityPrompt (Open / JUNCTION BOX JB-2).
--   2. The 6 BreakerLamp parts renamed to read left to right from the approach (facing -X, left = +Z):
--      TerminalLamp1..5 (z -88.5 .. -92.5), CircuitLamp (z -93.5).
--   3. New Props.MainBreaker on the Switchgear at x -66: Plate (Hinge, PromptAttachment + prompt), Handle,
--      ReadyLamp (+ ReadyGlow PointLight, off). Handle and ReadyLamp have CanQuery off so they never block the
--      prompt's line of sight.
local props = workspace:FindFirstChild("Facility") and (workspace :: any).Facility.Rooms.PowerRoom.Props
assert(props, "Workspace.Facility.Rooms.PowerRoom.Props missing")
assert(not props:FindFirstChild("MainBreaker"), "M3 patch already applied")
local box = props.JunctionBoxWall

local panel = box.Panel
local att = Instance.new("Attachment")
att.Name = "PromptAttachment"
att.Parent = panel
att.WorldPosition = Vector3.new(-68.95, -95.5, -91)
local pp = Instance.new("ProximityPrompt")
pp.ActionText = "Open"
pp.ObjectText = "JUNCTION BOX JB-2"
pp.MaxActivationDistance = 8
pp.HoldDuration = 0
pp.RequiresLineOfSight = true
pp.KeyboardKeyCode = Enum.KeyCode.E
pp.Parent = att

local lamps = {}
for _, c in box:GetChildren() do
	if c.Name == "BreakerLamp" then
		table.insert(lamps, c)
	end
end
assert(#lamps == 6, "expected 6 BreakerLamp")
table.sort(lamps, function(a, b)
	return a.Position.Z > b.Position.Z
end)
for i = 1, 5 do
	lamps[i].Name = "TerminalLamp" .. i
end
lamps[6].Name = "CircuitLamp"

local function part(name: string, size: Vector3, cf: CFrame, material: Enum.Material, color: Color3): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cf
	p.Material = material
	p.Color = color
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CastShadow = false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	return p
end

local model = Instance.new("Model")
model.Name = "MainBreaker"
local plate = part(
	"Plate",
	Vector3.new(1.2, 1.8, 0.2),
	CFrame.new(-66.6, -96, -77.5),
	Enum.Material.Metal,
	Color3.fromRGB(27, 30, 33)
)
plate.Parent = model
local hinge = Instance.new("Attachment")
hinge.Name = "Hinge"
hinge.Parent = plate
hinge.WorldPosition = Vector3.new(-66.6, -96, -77.6)
local length = 1.2
-- Lever down (off): pointing down and out of the cabinet. TaskService swings it up on power.
local handle = part(
	"Handle",
	Vector3.new(0.25, length, 0.25),
	CFrame.new(hinge.WorldPosition) * CFrame.Angles(-(math.pi - 0.5), 0, 0) * CFrame.new(0, length / 2, 0),
	Enum.Material.Metal,
	Color3.fromRGB(120, 24, 20)
)
handle.CanQuery = false
handle.Parent = model
local lamp = part(
	"ReadyLamp",
	Vector3.new(0.25, 0.25, 0.1),
	CFrame.new(-66.6, -94.85, -77.65),
	Enum.Material.Neon,
	Color3.fromHex("E0201C")
)
lamp.CanQuery = false
lamp.Parent = model
local glow = Instance.new("PointLight")
glow.Name = "ReadyGlow"
glow.Range = 5
glow.Brightness = 0.8
glow.Shadows = false
glow.Color = Color3.fromHex("E8A64A")
glow.Enabled = false
glow.Parent = lamp
local patt = Instance.new("Attachment")
patt.Name = "PromptAttachment"
patt.Parent = plate
patt.WorldPosition = Vector3.new(-66.6, -95.4, -77.7) -- above the lever's down pose
local bp = Instance.new("ProximityPrompt")
bp.ActionText = "Engage"
bp.ObjectText = "MAIN BREAKER"
bp.MaxActivationDistance = 8
bp.HoldDuration = 0.5
bp.RequiresLineOfSight = true
bp.KeyboardKeyCode = Enum.KeyCode.E
bp.Parent = patt
model.PrimaryPart = plate
model.Parent = props
print("[M3 patch] electrical task objects applied")
