--!strict
-- M6 P2 freight-lift lever prompt (Studio-owned). Run once in Edit mode on a place restored from
-- UNSEALED_M5_AFTER.rbxl / UNSEALED_M6_BEFORE.rbxl. Refuses to run twice. Changes nothing else.
--   FreightElevator.Props.LiftLever (0.2 x 1.2 x 0.2, tilted 25 deg, on the north face of LiftControlBox, just inside
--   the cage's north wall): PromptAttachment at the lever tip + ProximityPrompt (Pull / FREIGHT LIFT, 1 s hold).
--   The lever has CanQuery off, so it never blocks the server's line-of-sight ray; the prompt is reachable from inside
--   the cage over the control box (and from just outside the north rail, where eligibility then refuses).
-- Authorization is server-side (RoundService): the prompt's distance, hold and line of sight are presentation only.
local props = workspace:FindFirstChild("Facility") and (workspace :: any).Facility.Rooms.FreightElevator.Props
assert(props, "Workspace.Facility.Rooms.FreightElevator.Props missing")
local lever = props:FindFirstChild("LiftLever")
assert(lever and lever:IsA("BasePart"), "LiftLever missing")
assert(not lever:FindFirstChildWhichIsA("ProximityPrompt", true), "M6 lift lever patch already applied")

local att = Instance.new("Attachment")
att.Name = "PromptAttachment"
att.Parent = lever
att.WorldPosition = lever.CFrame * Vector3.new(0, lever.Size.Y / 2, 0) -- the lever tip: (-8.2, -93.86, 2.85)
local pp = Instance.new("ProximityPrompt")
pp.ActionText = "Pull"
pp.ObjectText = "FREIGHT LIFT"
pp.MaxActivationDistance = 8
pp.HoldDuration = 1
pp.RequiresLineOfSight = true
pp.KeyboardKeyCode = Enum.KeyCode.E
pp.Parent = att
print("[M6 patch] lift lever prompt applied at " .. tostring(att.WorldPosition))
