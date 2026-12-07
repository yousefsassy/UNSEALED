--[[
	UNSEALED M2 recovery patch: antechamber west-door jamb bevel (2026-12-07).

	Use: run once in Studio (Edit mode, command bar or MCP execute_luau) AFTER M2_Facility_Rebuild.luau,
	or on a place restored from UNSEALED_M2_AFTER.rbxl. Not needed for UNSEALED_M2_AFTER_FIXED.rbxl,
	which already contains it.

	Effect (matches the canonical checkpoint UNSEALED_M2_AFTER_FIXED.rbxl):
	- SecurityAntechamber.Shell.WallWest_2: size (2,14,16) at (-19,-93,-130) -> (2,14,14) at (-19,-93,-129)
	- new WedgePart SecurityAntechamber.Shell.WallWest_2_JambBevel: size (14,2,2) at (-19,-93,-137),
	  a 45-degree bevel from (-20,-138) to (-18,-136), copying the wall's material and collision flags.
	Why: PathfindingService routed characters into the square jamb end, where they wedged (DEVLOG M2).
	Undo: Studio undo (one ChangeHistory step), or restore the values above and delete the bevel.
]]

local ChangeHistoryService = game:GetService("ChangeHistoryService")

local shell = workspace.Facility.Rooms.SecurityAntechamber.Shell
local found = shell:FindFirstChild("WallWest_2")
assert(found and found:IsA("Part"), "WallWest_2 not found")
local wall: Part = found
assert(not shell:FindFirstChild("WallWest_2_JambBevel"), "patch already applied")
assert(
	wall.Size == Vector3.new(2, 14, 16) and wall.Position == Vector3.new(-19, -93, -130),
	"WallWest_2 is not in its pre-fix state"
)

local recording = ChangeHistoryService:TryBeginRecording("M2 recovery: west-door jamb bevel")

wall.Size = Vector3.new(2, 14, 14)
wall.CFrame = CFrame.new(-19, -93, -129)

local bevel = Instance.new("WedgePart")
bevel.Name = "WallWest_2_JambBevel"
for _, property in
	{
		"Anchored",
		"CanCollide",
		"CanQuery",
		"CanTouch",
		"CastShadow",
		"Color",
		"Material",
		"MaterialVariant",
		"Reflectance",
		"Transparency",
		"TopSurface",
		"BottomSurface",
		"Locked",
	}
do
	(bevel :: any)[property] = (wall :: any)[property]
end
bevel.Size = Vector3.new(14, 2, 2)
-- Wedge local X is vertical; its right angle sits at (-20,-136), legs to (-20,-138) and (-18,-136).
bevel.CFrame =
	CFrame.fromMatrix(Vector3.new(-19, -93, -137), Vector3.new(0, -1, 0), Vector3.new(1, 0, 0), Vector3.new(0, 0, 1))
bevel.Parent = shell

if recording then
	ChangeHistoryService:FinishRecording(recording, Enum.FinishRecordingOperation.Commit)
end
print("[UNSEALED] M2 jamb bevel applied")
