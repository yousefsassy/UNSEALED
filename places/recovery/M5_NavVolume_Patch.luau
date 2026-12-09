-- Recreates Junction.ColumnNavVolume (M5) in Edit mode, e.g. on a place restored from UNSEALED_M4_AFTER.rbxl.
-- Keeps PathfindingService paths off the north junction column. Pairs with Config/Listener.PathCosts.
-- CanQuery must stay true: pathfinding ignores the modifier otherwise. The top is 0.1 above the floor, so sight
-- rays do not reach it. Run once from the command bar, then save.
local junction = workspace.Facility.Rooms.MainCorridor.Props.Junction
assert(not junction:FindFirstChild("ColumnNavVolume"), "ColumnNavVolume already exists")

local part = Instance.new("Part")
part.Name = "ColumnNavVolume"
part.Size = Vector3.new(2.25, 0.2, 4.5) -- east half of the column and 1 stud beyond it
part.CFrame = CFrame.new(-6.875, -100, -78)
part.Anchored = true
part.CanCollide = false
part.CanTouch = false
part.CanQuery = true
part.CastShadow = false
part.Transparency = 1

local modifier = Instance.new("PathfindingModifier")
modifier.Label = "ListenerAvoid"
modifier.PassThrough = false
modifier.Parent = part
part.Parent = junction
