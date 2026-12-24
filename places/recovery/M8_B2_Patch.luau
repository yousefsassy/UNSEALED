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
	prop.Color = Color3.fromHex(if parent == steps then "e8a64a" else "6fb7ff")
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

chapter.Parent = workspace
return `M8Chapter: {#pads:GetChildren()} pads, {#zones:GetChildren()} zones, {#inner:GetChildren()} inner sides, `
	.. `{#steps:GetChildren()} steps, {#standIns:GetChildren()} stand-ins`
