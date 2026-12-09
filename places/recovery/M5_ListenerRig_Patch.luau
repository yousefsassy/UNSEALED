-- Rebuilds the Listener's mesh rig, ServerStorage.Entities.Listener (M5, #034), in Edit mode from the uploaded meshes.
-- Use only if the template is lost and no checkpoint (places/UNSEALED_M5_WORKING.rbxl or later) has it. Implements steps 1-4 of
-- "Rig assembly procedure" in assets/README.md: positions, pivots and mesh ids are the data of assets/export/Listener_Rig.json
-- (parts, joints) and the Asset registry. The primitive fallback body is not rebuilt here (ServerStorage.EntityFallbacks.Listener).
-- Needs the owner's Studio session (the meshes are private assets). Run once from the command bar, check the result, then save.
local AssetService = game:GetService("AssetService")
local ServerStorage = game:GetService("ServerStorage")

local entities = ServerStorage:FindFirstChild("Entities")
if not entities then -- a place restored from UNSEALED_M4_AFTER.rbxl has none
	entities = Instance.new("Folder")
	entities.Name = "Entities"
	entities.Parent = ServerStorage
end
assert(not entities:FindFirstChild("Listener"), "ServerStorage.Entities.Listener already exists; move it away first")

local ALBEDO = "rbxassetid://86019833973499"
-- name = { mesh id, position of the part's centre in the assembled pose (studs, Roblox axes) }; every rotation is identity.
local PARTS = {
	Listener_Chest = { 80285488577477, Vector3.new(0.00426, 6.22458, 0.03023) },
	Listener_Foot_L = { 93975954428205, Vector3.new(-0.57332, 0.72504, -0.01065) },
	Listener_Foot_R = { 86146162648789, Vector3.new(0.58208, 0.72504, -0.01039) },
	Listener_Forearm_L = { 102396499348203, Vector3.new(-1.37354, 4.51851, 0.08398) },
	Listener_Forearm_R = { 113378665563996, Vector3.new(1.37354, 4.51866, 0.08414) },
	Listener_Hand_L = { 101895135445448, Vector3.new(-1.14807, 2.5958, -0.3898) },
	Listener_Hand_R = { 88432845513243, Vector3.new(1.15522, 2.59605, -0.39643) },
	Listener_Pelvis = { 111816033993914, Vector3.new(0.0, 4.2313, 0.28071) },
	Listener_Shin_L = { 119769084136163, Vector3.new(-0.57929, 2.02028, -0.07191) },
	Listener_Shin_R = { 130847545824574, Vector3.new(0.5793, 2.02028, -0.07191) },
	Listener_Stump = { 130125340079210, Vector3.new(-0.0657, 7.92489, 0.13645) },
	Listener_Thigh_L = { 107857733547237, Vector3.new(-0.48359, 3.31407, -0.28) },
	Listener_Thigh_R = { 71473656740047, Vector3.new(0.48359, 3.31407, -0.28) },
	Listener_UpperArm_L = { 100877699799369, Vector3.new(-1.34013, 6.58905, 0.1585) },
	Listener_UpperArm_R = { 76405634224872, Vector3.new(1.34013, 6.58905, 0.1585) },
}
-- { Motor6D, Part0, Part1, pivot }; Root pivot is the HumanoidRootPart centre.
local JOINTS = {
	{ "Root", "HumanoidRootPart", "Listener_Pelvis", Vector3.new(0.0, 4.5, 0.0) },
	{ "Waist", "Listener_Pelvis", "Listener_Chest", Vector3.new(0.0, 4.98412, 0.42176) },
	{ "Neck", "Listener_Chest", "Listener_Stump", Vector3.new(0.0, 7.68305, 0.41515) },
	{ "LeftShoulder", "Listener_Chest", "Listener_UpperArm_L", Vector3.new(-1.33, 7.4541, 0.02) },
	{ "LeftElbow", "Listener_UpperArm_L", "Listener_Forearm_L", Vector3.new(-1.38, 5.594, 0.34) },
	{ "LeftWrist", "Listener_Forearm_L", "Listener_Hand_L", Vector3.new(-1.34, 3.274, -0.22) },
	{ "RightShoulder", "Listener_Chest", "Listener_UpperArm_R", Vector3.new(1.33, 7.4541, 0.02) },
	{ "RightElbow", "Listener_UpperArm_R", "Listener_Forearm_R", Vector3.new(1.38, 5.594, 0.34) },
	{ "RightWrist", "Listener_Forearm_R", "Listener_Hand_R", Vector3.new(1.34, 3.274, -0.22) },
	{ "LeftHip", "Listener_Pelvis", "Listener_Thigh_L", Vector3.new(-0.45, 3.8241, 0.0) },
	{ "LeftKnee", "Listener_Thigh_L", "Listener_Shin_L", Vector3.new(-0.55, 2.6741, -0.62) },
	{ "LeftAnkle", "Listener_Shin_L", "Listener_Foot_L", Vector3.new(-0.6, 1.2541, 0.55) },
	{ "RightHip", "Listener_Pelvis", "Listener_Thigh_R", Vector3.new(0.45, 3.8241, 0.0) },
	{ "RightKnee", "Listener_Thigh_R", "Listener_Shin_R", Vector3.new(0.55, 2.6741, -0.62) },
	{ "RightAnkle", "Listener_Shin_R", "Listener_Foot_R", Vector3.new(0.6, 1.2541, 0.55) },
}

local model = Instance.new("Model")
model.Name = "Listener"

local root = Instance.new("Part")
root.Name = "HumanoidRootPart"
root.Size = Vector3.new(3, 4, 2)
root.CFrame = CFrame.new(0, 4.5, 0)
root.Transparency = 1
root.Material = Enum.Material.SmoothPlastic
root.Anchored = false
root.CanCollide = true -- the only collider
root.CanTouch = false
root.PivotOffset = CFrame.new(0, -4.5, 0) -- the model pivot is the floor
root.Parent = model
model.PrimaryPart = root

local humanoid = Instance.new("Humanoid")
humanoid.RigType = Enum.HumanoidRigType.R15
humanoid.HipHeight = 2.5
humanoid.RequiresNeck = false -- no head
humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
humanoid.Parent = model

local parts: { [string]: BasePart } = { HumanoidRootPart = root }
for name, spec in PARTS do
	local part = AssetService:CreateMeshPartAsync(Content.fromAssetId(spec[1]))
	part.Name = name
	part.CFrame = CFrame.new(spec[2])
	part.PivotOffset = CFrame.new(-spec[2]) -- as imported: the part pivot is the model origin
	part.Anchored = false
	part.Massless = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = true
	part.Material = Enum.Material.Plastic
	part.TextureID = ALBEDO
	part.Parent = model
	parts[name] = part
end

for _, joint in JOINTS do
	local part0, part1 = parts[joint[2]], parts[joint[3]]
	local pivot = CFrame.new(joint[4])
	local motor = Instance.new("Motor6D")
	motor.Name = joint[1]
	motor.Part0, motor.Part1 = part0, part1
	motor.C0 = part0.CFrame:Inverse() * pivot
	motor.C1 = part1.CFrame:Inverse() * pivot
	motor.Parent = part1
end

model.Parent = entities
print("Listener rig rebuilt: 15 MeshParts, 15 Motor6Ds")
