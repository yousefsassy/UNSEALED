-- M8-B2: what the functional chapter adds to the place (plan docs/M8_B2_PLAN_083.md). Edit mode, Command Bar or Studio
-- MCP, on a UNSEALED_M8_WORKING*.rbxl file only. Run it after M8_Blockout.luau, and again after every rerun of that.
-- Everything new is in Workspace.M8Chapter. It never touches Workspace.Facility or ServerStorage.M8Originals.
-- Idempotent: every run starts from scratch. Attribute Revert = true on this script (or REVERT) only removes it.
local REVERT = script ~= nil and script:GetAttribute("Revert") == true -- or set true by hand

assert(game.PlaceId == 0 and string.find(game.Name, "UNSEALED_M8_WORKING", 1, true), "M8_B2: wrong place")
local blockout = workspace:FindFirstChild("M8Blockout")
assert(blockout, "M8_B2: run M8_Blockout.luau first")

local old = workspace:FindFirstChild("M8Chapter")
if old then
	old:Destroy()
end
blockout.Road.RoadSpawn.Enabled = REVERT -- the Road pad below replaces it; the slab stays as the arrival step
if REVERT then
	return "reverted"
end

local chapter = Instance.new("Folder")
chapter.Name = "M8Chapter"

local function folder(name)
	local new = Instance.new("Folder")
	new.Name = name
	new.Parent = chapter
	return new
end

local function hidden(class, name, size, at, parent)
	local part = Instance.new(class)
	part.Name = name
	part.Size = size
	part.CFrame = at
	part.Anchored = true
	part.Transparency = 1
	part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow = false, false, false, false
	part.TopSurface, part.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	part.Parent = parent
	return part
end

-- Checkpoint pads: Config/Chapter names them, RoundService enables exactly one. The top face is the floor. Placed on
-- floor that is clear for a whole body everywhere on the pad. yaw 0 looks north (-Z).
local pads = folder("Checkpoints")
local function pad(name, x, floor, z, sx, sz, yaw)
	local at = CFrame.new(x, floor - 0.5, z) * CFrame.Angles(0, math.rad(yaw), 0)
	local new = hidden("SpawnLocation", name, Vector3.new(sx, 1, sz), at, pads)
	new.Neutral, new.AllowTeamChangeOnTouch, new.Duration = true, false, 0
	new.Enabled = name == "Road"
end
pad("Road", 0, -35, 232, 12, 12, 0)
pad("Gatehouse", -7, -36, 153, 10, 10, 0)
pad("Landing", 1.5, -100, -5, 8, 6, 0)
pad("Archive", 45, -100, -53.5, 14, 7, 0)
pad("Headworks", 0, -36, 28.5, 14, 3, 180)
pad("StairHouse", -88, -28, -44, 3, 6, 0)

-- Checkpoint zones, named by checkpoint id: secured once everyone living is inside. The other checkpoints come with a
-- fact (Config/Chapter "With").
local zones = folder("Zones")
local function zone(name, x0, x1, y0, y1, z0, z1)
	local size = Vector3.new(x1 - x0, y1 - y0, z1 - z0)
	hidden("Part", name, size, CFrame.new((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2), zones)
end
zone("gatehouse", -21, 21, -36, -24, 137, 163)
zone("archive", 26, 64, -100, -88, -92, -44)

-- Inner sides of the one-way doors (SiteService): whoever stands here may walk out. Each starts at the panel's inner face.
local inner = folder("Inside")
local function inside(name, x0, x1, y0, y1, z0, z1)
	local size = Vector3.new(x1 - x0, y1 - y0, z1 - z0)
	hidden("Part", name, size, CFrame.new((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2), inner)
end
inside("WorkroomInner", -109, -102, -36, -25.75, 111.5, 120)
inside("RecordsEntry", 15.5, 32, -100, -90, -87, -81)
inside("RecordsSecond", 7.5, 32, -100, -90, -51, -45)
inside("GalleryMain", -80, -62.5, -100, -90, -135.2, -128.8)

-- Prompts, one part per chapter fact and named after it (src/server/Step.luau). Steps are real B2 mechanics, StandIns go
-- away one by one in C1 and C2. at: the point on the wall or desk; toward: where the player stands, for the prop's face.
local steps, standIns = folder("Steps"), folder("StandIns")
local function step(parent, name, at, toward, action, object, hold)
	local flat = Vector3.new(toward.X, at.Y, toward.Z)
	local prop = Instance.new("Part")
	prop.Name = name
	prop.Size = Vector3.new(0.9, 0.9, 0.4)
	prop.CFrame = CFrame.lookAt(at, flat)
	prop.Anchored, prop.CanCollide, prop.CanTouch, prop.CastShadow = true, false, false, false
	prop.Color = Color3.fromHex(if parent == standIns then "6fb7ff" else "e8a64a")
	prop.Material = Enum.Material.Metal
	prop.TopSurface, prop.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	local point = Instance.new("Attachment")
	point.Position = Vector3.new(0, 0, -0.25)
	point.Parent = prop
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText, prompt.ObjectText = action, object
	prompt.HoldDuration = hold
	prompt.MaxActivationDistance = 8
	prompt.RequiresLineOfSight = true
	prompt.Parent = point
	prop.Parent = parent
	return prop
end
local V = Vector3.new
step(steps, "stationPower", V(101, -23, 63.6), V(101, 0, 68), "Engage", "STATION GENERATOR", 1)
step(steps, "sealReleased", V(12, -32, 34.8), V(9, 0, 30), "Pull", "SEAL LEVERS", 1)
step(steps, "culvertBolt", V(55.5, -32, 104.8), V(55.5, 0, 101), "Draw", "CULVERT BOLT", 0.5)
step(steps, "laneBolt", V(16.8, -32, 21.6), V(13, 0, 21.6), "Draw", "LANE BOLT", 0.5)
step(steps, "landingBolt", V(-48.2, -96, -36.6), V(-52, 0, -36.6), "Draw", "PASSAGE BOLT", 0.5)
step(standIns, "map", V(8, -31, 160.9), V(8, 0, 157), "Take", "STATION MAP", 0)
step(standIns, "keepersKey", V(12, -31, 160.9), V(12, 0, 157), "Take", "KEEPER'S KEY", 0)
step(standIns, "hisCall", V(-61, -32.5, 28), V(-61, 0, 31.5), "Play", "HIS CALL", 1)
step(standIns, "hammers", V(-88, -46, 77.3), V(-88, 0, 81), "Take", "PIANO HAMMERS", 0)
step(standIns, "clueTicket", V(-101, -45, 77.3), V(-101, 0, 81), "Read", "REPAIR TICKET", 0)
step(standIns, "clueInscription", V(-76, -23, -81.7), V(-76, 0, -77), "Read", "INSCRIPTION", 0)
step(standIns, "cluePhotograph", V(-74, -29.5, 78.2), V(-74, 0, 81), "Read", "PHOTOGRAPH", 0)
step(standIns, "clueSongbook", V(-78, -20.5, 128), V(-78, 0, 125), "Read", "SONGBOOK", 0)
step(standIns, "duet", V(-72, -32.2, 127.4), V(-72, 0, 123.5), "Play", "PIANO", 1.5)
step(standIns, "card", V(-107.5, -32.5, 121), V(-107.5, 0, 117.5), "Take", "RELEASE CARD", 0)
step(standIns, "musicBox", V(-104.5, -32.5, 121), V(-104.5, 0, 117.5), "Take", "MUSIC BOX", 0)
step(standIns, "clearanceA", V(50, -96.5, -61.5), V(50, 0, -58), "Read", "CASE FILE", 1)
step(standIns, "clearanceB", V(-94, -95.5, -121.7), V(-94, 0, -118), "Listen", "HORN 3", 1)

-- Personal gear (EquipmentService): the flashlight and one battery per spot for each player. Pile: the hidden model of a
-- dead player's spares; its owner's body would hide the prompt, and the server checks sight itself.
local gear = folder("Gear")
step(gear, "Flashlight", V(10, -31, 160.9), V(10, 0, 157), "Take", "FLASHLIGHT", 0)
step(gear, "BatteryGatehouse", V(14, -31, 160.9), V(14, 0, 157), "Take", "BATTERY", 0)
step(gear, "BatteryWorkshop", V(88, -32.5, 102.4), V(88, 0, 99), "Take", "BATTERY", 0)
step(gear, "BatteryHut", V(-63.4, -32.5, 28), V(-63.4, 0, 31.5), "Take", "BATTERY", 0)
step(gear, "BatteryCellar", V(-94.5, -46, 77.3), V(-94.5, 0, 81), "Take", "BATTERY", 0)
step(gear, "BatteryArchive", V(53, -96.5, -61.5), V(53, 0, -58), "Take", "BATTERY", 0)
step(gear, "BatteryWorkstation", V(-58, -96.5, -54.5), V(-58, 0, -51), "Take", "BATTERY", 0)
local pile = step(gear, "Pile", V(0, -200, 0), V(0, 0, -1), "Take", "SPARE BATTERIES", 0)
pile.Transparency = 1
local pilePrompt = pile:FindFirstChildWhichIsA("ProximityPrompt", true)
pilePrompt.Enabled, pilePrompt.RequiresLineOfSight = false, false

-- The way out (TransportService, RoundService). Exit: the road outside the outer gate. Stairwell: the maintenance stair,
-- which is neither above nor below ground yet.
local function volume(name, x0, x1, y0, y1, z0, z1)
	local size = V(x1 - x0, y1 - y0, z1 - z0)
	hidden("Part", name, size, CFrame.new((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2), chapter)
end
volume("Exit", -52, 52, -37, -16, 195, 246)
volume("Stairwell", -122, -92, -101, -14, -56, -32)

-- The Listener may not enter the landing (his safe zone) and refuses every path through it. Once the landing passage is
-- open, his shortest way west leads there, so his paths must prefer the long way. Label and cost as on ColumnNavVolume.
local safe = workspace.Facility.Rooms.FreightElevator.PrimaryPart
local around = hidden(
	"Part",
	"ListenerAvoid",
	Vector3.new(safe.Size.X, 0.2, safe.Size.Z),
	safe.CFrame * CFrame.new(0, -safe.Size.Y / 2, 0),
	chapter
)
around.CanQuery = true -- the navigation mesh ignores a modifier on a part that cannot be queried (measured)
local modifier = Instance.new("PathfindingModifier")
modifier.Label = "ListenerAvoid"
modifier.Parent = around

-- The evidence case (EvidenceService): one part, a stand in the vault cell beside the accepted pedestal, the transmitter
-- on the hut's desk, and the places the case rests at.
local evidence = folder("Evidence")
local function box(parent, name, size, at, color, material, solid)
	local part = Instance.new("Part")
	part.Name, part.Size, part.CFrame, part.Anchored = name, size, at, true
	part.Color, part.Material = Color3.fromHex(color), material
	part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow = solid, solid, false, false
	part.TopSurface, part.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	part.Parent = parent
	return part
end
local function promptOn(part, offset, action, object, hold)
	local point = Instance.new("Attachment")
	point.Position = offset
	point.Parent = part
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText, prompt.ObjectText, prompt.HoldDuration = action, object, hold
	prompt.MaxActivationDistance = 8
	prompt.Parent = point
	return prompt
end
box(evidence, "Stand", V(2.2, 2, 1.6), CFrame.new(-5, -99, -210), "2f3336", Enum.Material.Metal, true)
local spots = Instance.new("Folder")
spots.Name = "Spots"
spots.Parent = evidence
hidden("Part", "Vault", V(0.2, 0.2, 0.2), CFrame.new(-5, -98, -210), spots)
hidden("Part", "Machine", V(0.2, 0.2, 0.2), CFrame.new(-56.6, -32.4, 27.2), spots)
hidden("Part", "Beside", V(0.2, 0.2, 0.2), CFrame.new(-54.9, -33, 28.2), spots)
local case = box(evidence, "Case", V(1.5, 1, 0.5), CFrame.new(-5, -97.5, -210), "b08a3c", Enum.Material.Metal, false)
case.CanQuery, case.Massless = false, true
-- The carrier's dead body lies beside a dropped case and would hide the prompt; the server checks sight itself.
promptOn(case, V(0, 0, 0), "Take", "THE EVIDENCE", 0.5).RequiresLineOfSight = false
local weld = Instance.new("WeldConstraint")
weld.Part1 = case
weld.Parent = case
local machine =
	box(evidence, "Machine", V(2.4, 0.6, 1.6), CFrame.new(-56.6, -32.7, 27.2), "4a4f52", Enum.Material.Metal, false)
promptOn(machine, V(0, 0.6, 0.9), "Insert the evidence", "TRANSMITTER", 1)

-- The paired lift car (TransportService, Config/Lift). The accepted car below stays as it is and gets closed sides, which
-- also end the squeeze between its rails, and a gate. Upper is a copy of its look exactly 64 studs higher, open to the
-- south, with its own floor and lever. Shrouds hide the world during a ride. TransportService shows and hides them.
local RAISE = V(0, 64, 0)
local lift = folder("Lift")
local room = workspace.Facility.Rooms.FreightElevator
local METAL, DARK = Enum.Material.Metal, "0b0c0d"
local function group(parent, name)
	local new = Instance.new("Folder")
	new.Name = name
	new.Parent = parent
	return new
end
local function wall(parent, name, x, y, z, sx, sy, sz)
	hidden("Part", name, V(sx, sy, sz), CFrame.new(x, y, z), parent).CanCollide = true
end
local function shell(name, y)
	local car = group(lift, name)
	local body = group(car, "Body")
	wall(body, "West", -9.6, y + 8, 12, 0.8, 16, 20)
	wall(body, "East", 9.6, y + 8, 12, 0.8, 16, 20)
	wall(body, "SouthEast", 4.8, y + 8, 21.6, 9.6, 16, 0.8)
	wall(body, "NorthWest", -7.95, y + 8, 2.4, 3.3, 16, 0.8)
	wall(body, "NorthEast", 7.95, y + 8, 2.4, 3.3, 16, 0.8)
	local gate = group(car, "Gate")
	local shroud = group(car, "Shroud")
	box(shroud, "West", V(0.2, 16, 21), CFrame.new(-10.4, y + 8, 12), DARK, Enum.Material.SmoothPlastic, false)
	box(shroud, "East", V(0.2, 16, 21), CFrame.new(10.4, y + 8, 12), DARK, Enum.Material.SmoothPlastic, false)
	box(shroud, "South", V(21, 16, 0.2), CFrame.new(0, y + 8, 22.3), DARK, Enum.Material.SmoothPlastic, false)
	box(shroud, "North", V(21, 16, 0.1), CFrame.new(0, y + 8, 1.5), DARK, Enum.Material.SmoothPlastic, false)
	box(shroud, "Top", V(21, 0.1, 21), CFrame.new(0, y + 15.95, 12), DARK, Enum.Material.SmoothPlastic, false)
	return body, gate
end
-- Slats in front of a solid plate: a gate that is plainly shut.
local function gatePlate(gate, x, y, z, width, height)
	box(gate, "Plate", V(width, height, 0.2), CFrame.new(x, y + height / 2, z), "3d4144", METAL, true)
	for n = 0, math.floor(width / 1.2) do
		local at = CFrame.new(x - width / 2 + 0.1 + n * (width - 0.2) / math.floor(width / 1.2), y + height / 2, z)
		box(gate, "Slat", V(0.25, height, 0.36), at, "5b6266", METAL, false)
	end
end
local lowerBody, lowerGate = shell("Lower", -100)
wall(lowerBody, "SouthWest", -4.8, -92, 21.6, 9.6, 16, 0.8)
gatePlate(lowerGate, 0, -100, 2.4, 11.8, 11)
local body, gate = shell("Upper", -36)
wall(gate, "Doorway", -4.8, -28, 21.6, 9.6, 16, 0.8)
wall(body, "NorthClosed", 0, -28, 2.4, 12.6, 16, 0.8) -- the accepted opening; upstairs the wall behind it is a drop
gatePlate(body, 0, -36, 2.4, 11.8, 11)
box(body, "Floor", V(20, 1, 20), CFrame.new(0, -36.5, 12), "2b2e30", Enum.Material.DiamondPlate, true)

-- parent: the gate, for what closes the south-west doorway during a ride; otherwise the body.
local function raise(item, size, at, parent)
	local copy = item:Clone()
	for _, part in copy:GetDescendants() do
		if part:IsA("ProximityPrompt") then
			part:Destroy()
		end
	end
	copy.CFrame = (if at then item.CFrame.Rotation + at else item.CFrame) + RAISE
	copy.Size = size or item.Size
	copy.CanCollide, copy.CanQuery, copy.CanTouch = false, false, false
	copy.Parent = parent or body
	return copy
end
local art = room.Art076
for _, item in art["3_Car"]:GetChildren() do
	if item.Name ~= "Crosshead" then -- it does not fit under the headworks roof
		local doorway = item.Name == "MeshPanel" and item.Position.Z > 21 and item.Position.X < 0
		raise(item, nil, nil, if doorway then gate else body)
	end
end
for _, item in art["4_Control"]:GetChildren() do
	raise(item)
end
for _, item in room.Props.Cage:GetChildren() do
	if item.Name == "KickSouth" or item.Name == "RailSouth" then
		raise(item, V(9.6, item.Size.Y, item.Size.Z), V(4.8, item.Position.Y, item.Position.Z))
		raise(item, V(9.6, item.Size.Y, item.Size.Z), V(-4.8, item.Position.Y, item.Position.Z), gate)
	elseif item.Name ~= "Chain" and item.Transparency < 1 then
		raise(item)
	end
end
for _, item in art["6_Landing"]:GetChildren() do
	if (item.Name == "LampRod" or item.Name == "CageLamp_PassageLamp_Housing") and item.Position.Z > 10 then
		raise(item)
	end
end
for _, item in room.Lights.Art076:GetChildren() do
	if item:IsA("BasePart") and item.Position.Z > 10 then
		raise(item)
	end
end
for _, item in room.Lights.CageLamp:GetDescendants() do
	if item:IsA("BasePart") and item:FindFirstChildWhichIsA("Light", true) then
		raise(item)
	end
end
local lever = raise(room.Props.LiftLever)
lever.Name, lever.CanQuery = "Lever", true
local below = room.Props.LiftLever:FindFirstChildWhichIsA("ProximityPrompt", true)
local above = below:Clone()
above.Parent = lever:FindFirstChildWhichIsA("Attachment", true)

-- B1's walking aids: the lift replaces the ladder, the car's sides replace the catch blocks. M8_Blockout.luau brings
-- them back.
for _, item in blockout.Doors:GetChildren() do
	if string.find(item.Name, "^TestLadder") or item.Name == "TestCatch" then
		item:Destroy()
	end
end

chapter.Parent = workspace
return `M8Chapter: {#pads:GetChildren()} pads, {#zones:GetChildren()} zones, {#inner:GetChildren()} inner sides, `
	.. `{#steps:GetChildren()} steps, {#standIns:GetChildren()} stand-ins, {#gear:GetChildren() - 1} supplies, `
	.. `{#lift:GetDescendants()} lift instances`
