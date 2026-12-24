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

chapter.Parent = workspace
return `M8Chapter: {#pads:GetChildren()} pads, {#zones:GetChildren()} zones`
