-- M8-C1a: what the ordinary night adds to the place (docs/M8_C1A_PLAN_088.md, docs/m8_c1a/ACCEPTANCE_NOTES_088B.md).
-- Edit mode, Command Bar or Studio MCP, on a UNSEALED_M8_WORKING*.rbxl file only. Run it after M8_Blockout.luau, and again
-- after every rerun of that (the lamp references point into it).
-- Everything is in ServerStorage.M8Night. Workspace is never touched: HouseService copies the folder into the world, and
-- dims the lamps, only on a server that starts with the Mourner on. So with her off the world is the B2 place.
-- Placeholder shapes, no final art. Idempotent: every run starts from scratch. REVERT = true only removes the folder.
local REVERT = false

local blockout = workspace:FindFirstChild("M8Blockout")
assert(game.PlaceId == 0 and blockout and workspace:FindFirstChild("M8Chapter"), "M8_C1A: wrong place")
assert(string.find(game.Name, "UNSEALED", 1, true), "M8_C1A: wrong place") -- Rojo may rename the open place to UNSEALED

local storage = game:GetService("ServerStorage")
local old = storage:FindFirstChild("M8Night")
if old then
	old:Destroy()
end
if REVERT then
	return "reverted"
end

local G, U, D, T, R = -36, -24, -48, -28, -100 -- ground floor, upper floor, cellar, terrace, underground
local WOOD, DARK = Color3.fromRGB(74, 60, 48), Color3.fromRGB(66, 62, 66)

local night = Instance.new("Folder")
night.Name = "M8Night"

local function folder(name, parent)
	local new = Instance.new("Folder")
	new.Name = name
	new.Parent = parent or night
	return new
end

local function part(name, size, at, parent, look)
	local new = Instance.new("Part")
	new.Name = name
	new.Size = size
	new.CFrame = at
	new.Anchored = true
	new.CanTouch = false
	new.TopSurface, new.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	new.Material = Enum.Material.Wood
	new.Color = WOOD
	for key, value in look or {} do
		new[key] = value
	end
	new.Parent = parent
	return new
end

local GHOST = { Transparency = 1, CanCollide = false, CanQuery = false, CastShadow = false }
local SHOW = { CanCollide = false, CanQuery = false }

local function prompt(parent, at, action, object, reach)
	local point = Instance.new("Attachment")
	point.Name = "Point"
	point.Position = at
	point.Parent = parent
	local new = Instance.new("ProximityPrompt")
	new.ActionText, new.ObjectText = action, object
	new.MaxActivationDistance = reach
	new.RequiresLineOfSight = false -- checked on the server
	new.KeyboardKeyCode, new.GamepadKeyCode = Enum.KeyCode.E, Enum.KeyCode.ButtonX
	new.Parent = point
end

-- Front door: opening x -57..-56, z 99..107, 10.25 high. Blocker is the door as collision, sight and strikes know it: there
-- when shut, gone in every other state. The leaves are only a picture and end flat against the inner wall.
local door = Instance.new("Model")
door.Name = "FrontDoor"
door.Parent = night
local height = 10.25
local blocker = part("Blocker", Vector3.new(0.4, height, 8), CFrame.new(-56.5, G + height / 2, 103), door)
local pass = Instance.new("PathfindingModifier")
pass.PassThrough = true -- a shut door never breaks her route: she opens it
pass.Parent = blocker
prompt(blocker, Vector3.new(0, -1, 0), "OPEN", "FRONT DOOR", 9)
for name, side in { LeafNorth = -1, LeafSouth = 1 } do
	-- Hinge at the opening's edge, on the wall's inner face. The leaf reaches from there to the middle.
	local hinge = CFrame.new(-57.15, G + height / 2, 103 + side * 4)
	local leaf = part(name, Vector3.new(0.25, height - 0.1, 3.96), hinge * CFrame.new(0, 0, -side * 2), door, SHOW)
	leaf:SetAttribute("Hinge", hinge)
	leaf:SetAttribute("Side", side)
end
door.PrimaryPart = blocker

-- Closets: low corner, floor, the way they open. All 4 x 3 outside (docs/m8_b1/REVISION_080). Inside: a box as wide as the
-- rail, its front face the plane of the door, looking out.
local closets = folder("Closets")
local OUT = { s = Vector3.new(0, 0, 1), n = Vector3.new(0, 0, -1), e = Vector3.new(1, 0, 0) }
local DEEP, WALL, TALL = 3, 0.3, 8
local function closet(name, x, z, floor, way, wide)
	local out = OUT[way]
	local across = if way == "e" then Vector3.new(DEEP, 0, wide) else Vector3.new(wide, 0, DEEP)
	local centre = Vector3.new(x + across.X / 2, floor + TALL / 2, z + across.Z / 2)
	local front = CFrame.lookAlong(centre + out * DEEP / 2, out)
	local model = Instance.new("Model")
	model.Name = name
	model.Parent = closets
	local inside = part("Inside", Vector3.new(wide - 2 * WALL, TALL - 2 * WALL, DEEP - WALL), front, model, GHOST)
	inside.CFrame = front * CFrame.new(0, 0, inside.Size.Z / 2)
	for panel, side in { Left = -1, Right = 1 } do
		-- Seen from inside, looking out: Left is at the left hand. In front of the shell, so they can slide aside.
		local at = front * CFrame.new(side * wide / 4, -0.1, -0.1)
		part(panel, Vector3.new(wide / 2, TALL - 0.3, 0.2), at, model):SetAttribute("Shut", at)
	end
	-- What others see of whoever is in there: as wide as she judges it (Config/Mourner Coats.Body), moved by the server.
	local figure = part("Figure", Vector3.new(1.1, 3.6, 0.9), inside.CFrame, model, GHOST)
	figure.Color = Color3.fromRGB(60, 66, 74)
	part("Face", Vector3.new(0.9, 1, 0.9), inside.CFrame, model, GHOST).Color = Color3.fromRGB(150, 128, 112)
	prompt(inside, Vector3.new(0, -0.6, -inside.Size.Z / 2 - 0.2), "HIDE", "CLOSET", 6)
	model.PrimaryPart = inside
	return model
end
closet("Stairs", -82, 99.5, G, "s", 4)
closet("Kitchen", -100, 77, G, "s", 4)
closet("Dining", -82, 77, G, "s", 4)
closet("Parlour", -79, 112, G, "s", 4)
closet("Bedroom", -83, 77, U, "s", 4)
closet("Memory", -61, 128, U, "n", 4)
closet("Cellar", -104, 107, D, "n", 4)
closet("Shed", -9, 81, G, "e", 4)
closet("PlantNorth", 83, 87, G, "n", 4)
closet("PlantEast", 68, 101, G, "e", 4)
closet("Headworks", 13, 32, G, "n", 4)
closet("Hut", -53, 46, G, "n", 4)
closet("Terrace", -54, -91.5, T, "s", 4)
closet("HornHall", -86, -95, R, "n", 4)
closet("Workstation", -52, -66, R, "s", 4)

-- The wide wardrobe for comparison: a separate test corner on the open ground north of the house, not in it (#088B). It
-- brings its own shell.
local x0, z0 = -51, 60
local wide = closet("TestWide", x0, z0, G, "s", 6)
local shell = folder("Shell", wide)
part("Back", Vector3.new(6, TALL, WALL), CFrame.new(x0 + 3, G + 4, z0 + WALL / 2), shell)
part("West", Vector3.new(WALL, TALL, DEEP), CFrame.new(x0 + WALL / 2, G + 4, z0 + 1.5), shell)
part("East", Vector3.new(WALL, TALL, DEEP), CFrame.new(x0 + 6 - WALL / 2, G + 4, z0 + 1.5), shell)
part("Top", Vector3.new(6, WALL, DEEP), CFrame.new(x0 + 3, G + TALL - WALL / 2, z0 + 1.5), shell)

-- What she notices (C1a.5). The photograph is its own object, beside the B2 clue's prompt on the same cabinet. Chair and
-- switch are pictures: nobody collides with them.
local things = folder("Things")
local photograph = part("Photograph", Vector3.new(0.9, 1.1, 0.1), CFrame.new(-72.6, G + 6.55, 78.1), things, SHOW)
photograph.Color, photograph.Material = Color3.fromRGB(196, 184, 160), Enum.Material.SmoothPlastic
prompt(photograph, Vector3.new(0, 0, 0.3), "TAKE", "PHOTOGRAPH", 7)
local home = part("PhotographPlace", photograph.Size, photograph.CFrame, things, GHOST)
prompt(home, Vector3.new(0, 0, 0.3), "PUT BACK", "PHOTOGRAPH", 7)
local chair = Instance.new("Model")
chair.Name = "Chair"
chair.Parent = things
chair.PrimaryPart = part("Seat", Vector3.new(1.8, 0.3, 1.8), CFrame.new(-62.9, G + 2, 86), chair, SHOW)
part("Back", Vector3.new(0.3, 2.6, 1.8), CFrame.new(-62.15, G + 3.4, 86), chair, SHOW)
part("Legs", Vector3.new(1.4, 1.85, 1.4), CFrame.new(-62.9, G + 0.93, 86), chair, SHOW)
chair:SetAttribute("Tidy", CFrame.new(-65.4, G + 2, 86)) -- under the edge of the set table
part("DiningSwitch", Vector3.new(0.5, 0.7, 0.15), CFrame.new(-66, G + 5, 93.9), things, SHOW)

-- Errands: where she stands and which way she looks, in order (Config/Mourner Errands).
local errands = folder("Errands")
local function errand(name, stops)
	local parent = folder(name, errands)
	for i, stop in stops do
		local at = Vector3.new(stop[1], stop[2] + 0.5, stop[3])
		part(tostring(i), Vector3.one, CFrame.lookAlong(at, Vector3.new(stop[4], 0, stop[5])), parent, GHOST)
	end
end
errand("gate", { { 0, G, 122, 0, 1 } })
errand("hut", { { -58, G, 20, 0, 1 } })
errand("step", { { -51, G, 103, 1, 0 } })
errand("cabinet", { { -74, G, 82, 0, -1 } })
errand("window", { { -61, G, 121, 1, 0 } })
errand("garden", { { -104, G, 94, -1, 0 }, { -125, G, 106, 0, 1 }, { -100, G, 146, 0, 1 }, { -80, G, 138, 0, -1 } })

-- Places she looks into while searching: rooms and corners above ground, never a closet.
local places = folder("Places")
local function place(name, x, floor, z)
	part(name, Vector3.one, CFrame.new(x, floor + 0.5, z), places, GHOST)
end
place("Hall", -68, G, 103)
place("Parlour", -72, G, 121)
place("Dining", -76, G, 87)
place("Passage", -89, G, 95)
place("Kitchen", -106, G, 90)
place("Bedroom", -70, U, 88)
place("Memory", -72, U, 121)
place("Landing", -89, U, 94)
place("Gallery", -70, U, 106.5)
place("Cellar", -104, D, 92)
place("Store", -90, D, 90)
place("Porch", -48, G, 103)
place("GardenWest", -126, G, 112)
place("Garden", -96, G, 142)
place("YardWest", -30, G, 92)
place("Yard", 4, G, 120)
place("YardEast", 34, G, 96)
place("Shed", 2, G, 96)
place("PlantHall", 66, G, 86)
place("Workshop", 78, G, 97)
place("HutRoom", -58, G, 38)
place("HeadworksDoor", 0, G, 34)
place("Terrace", -70, T, -50)
place("NorthGround", -24, G, 34)

-- Places she never enters.
local safe = folder("Safe")
local function zone(name, x, y, z)
	local size = Vector3.new(x[2] - x[1], y[2] - y[1], z[2] - z[1])
	part(name, size, CFrame.new((x[1] + x[2]) / 2, (y[1] + y[2]) / 2, (z[1] + z[2]) / 2), safe, GHOST)
end
zone("Gatehouse", { -22, 22 }, { G - 1, G + 13 }, { 136, 164 })
zone("Culvert", { 22, 64 }, { D - 3, G - 0.5 }, { 106, 154 }) -- everything below the yard there

-- Lamps: the blockout is lit for building, the night is not. Night: their brightness then, by where they hang.
local lamps = folder("Lamps")
local NIGHT = {
	{ Vector3.new(-58.5, -30, 108.8), 0.7 }, -- hall table
	{ Vector3.new(-68, -25.4, 86), 0.6 }, -- dining room: the lamp she puts out
	{ Vector3.new(-70, -13, 89), 0 }, -- bedroom: dark until Step 2
	{ Vector3.new(-50, -25.6, 103), 0.5 }, -- porch
	{ Vector3.new(-9, -24.4, 150), 0.8 }, -- gatehouse
	{ Vector3.new(12, -24.4, 150), 0.7 },
	{ Vector3.new(0, -23, 212), 0.9 }, -- road
	{ Vector3.new(0, -23, 176), 0.8 },
}
local count = 0
for _, light in blockout:GetDescendants() do
	if light:IsA("Light") and light.Parent:IsA("BasePart") and light.Parent.Position.Y > -60 then
		local at = light.Parent.Position
		local value = Instance.new("ObjectValue")
		value.Name, value.Value = light.Parent.Name, light
		value:SetAttribute("Dining", (at - Vector3.new(-68, -25.4, 86)).Magnitude < 1 or nil)
		local dim = 0.15
		for _, own in NIGHT do
			if (own[1] - at).Magnitude < 1 then
				dim = own[2]
			end
		end
		value:SetAttribute("Night", dim)
		value.Parent = lamps
		count += 1
	end
end

-- Her placeholder body: a tall dark figure whose face shows where she looks. Root 2 x 4 x 2 (a wider one catches on
-- corners her path cuts), hips 2.5: 9 studs in all.
local body = Instance.new("Model")
body.Name = "Mourner"
local root = part("HumanoidRootPart", Vector3.new(2, 4, 2), CFrame.new(0, 4.5, 0), body, { Transparency = 1 })
root.Anchored = false
root.CustomPhysicalProperties = PhysicalProperties.new(0.7, 0, 0, 100, 1) -- slides along what she touches
body.PrimaryPart = root
local function limb(name, size, at, color, turn)
	local new =
		part(name, size, root.CFrame * CFrame.new(at - Vector3.new(0, 4.5, 0)) * (turn or CFrame.identity), body, {
			CanCollide = false,
			CanQuery = false,
			Massless = true,
			Anchored = false,
			Material = Enum.Material.Fabric,
			Color = color or DARK,
		})
	return new
end
local function weld(a, b)
	local joint = Instance.new("WeldConstraint")
	joint.Part0, joint.Part1 = a, b
	joint.Parent = b
end
for _, spec in
	{
		{ "Hem", Vector3.new(2.4, 1.6, 1.8), Vector3.new(0, 0.9, 0) },
		{ "Skirt", Vector3.new(2, 2.6, 1.5), Vector3.new(0, 2.9, 0) },
		{ "Waist", Vector3.new(1.3, 1.2, 1), Vector3.new(0, 4.7, 0) },
		{ "Chest", Vector3.new(1.8, 1.7, 1), Vector3.new(0, 6.1, 0) },
		{ "ArmLeft", Vector3.new(0.45, 3.4, 0.45), Vector3.new(-1.05, 5.2, 0) },
		{ "ArmRight", Vector3.new(0.45, 3.4, 0.45), Vector3.new(1.05, 5.2, 0) },
	}
do
	weld(root, limb(spec[1], spec[2], spec[3]))
end
for name, x in { HandLeft = -1.05, HandRight = 1.05 } do
	weld(root, limb(name, Vector3.new(0.4, 0.8, 0.35), Vector3.new(x, 3.2, -0.05), Color3.fromRGB(168, 160, 150)))
end
local head = limb("Head", Vector3.new(1.05, 1.5, 1.1), Vector3.new(0, 8, 0))
local face = limb("Face", Vector3.new(0.75, 1.05, 0.1), Vector3.new(0, 7.95, -0.56), Color3.fromRGB(205, 198, 188))
face.Material = Enum.Material.SmoothPlastic
for x = -1, 1, 2 do
	weld(head, limb("Socket", Vector3.new(0.2, 0.16, 0.06), Vector3.new(x * 0.17, 8.1, -0.6), Color3.new(0, 0, 0)))
end
weld(head, face)
local neck = Instance.new("Motor6D")
neck.Name = "Neck"
neck.Part0, neck.Part1 = root, head
neck.C0 = CFrame.new(0, 3, 0) -- 7.5 above the floor: where a head turns
neck.C1 = CFrame.new(0, -0.5, 0)
neck.Parent = root
local humanoid = Instance.new("Humanoid")
humanoid.HipHeight = 2.5
humanoid.MaxHealth, humanoid.Health = math.huge, math.huge
humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
humanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
humanoid.RequiresNeck, humanoid.BreakJointsOnDeath = false, false
humanoid.AutoRotate = false -- the server turns her
humanoid.EvaluateStateMachine = true
humanoid.Parent = body
body.Parent = night

night.Parent = storage
return `M8Night: {#closets:GetChildren()} closets, {#errands:GetChildren()} errands, {#places:GetChildren()} places, {count} lamps`
