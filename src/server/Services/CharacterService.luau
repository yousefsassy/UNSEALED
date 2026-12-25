--!strict
-- Owns the character's Stance ("Walk" | "Crouch" | "Sprint"), an attribute on the character model that a client may ask to
-- change through a validated remote; the server applies WalkSpeed from config itself.
-- Every new character starts at Walk with the light off, and the light turns off on death (attribute Flashlight; who may
-- light it is EquipmentService's business).
-- Players pass through one another (collision group BODIES), so that nobody is lifted onto a roof.
local PhysicsService = game:GetService("PhysicsService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Movement = require(ReplicatedStorage.Shared.Config.Movement)
local Remote = require(script.Parent.Parent.Remote)

local SPEEDS: { [string]: number } = {
	Walk = Movement.WalkSpeed,
	Crouch = Movement.CrouchSpeed,
	Sprint = Movement.SprintSpeed,
}

local CharacterService = { BODIES = "Bodies" }

-- The player's living character, its Humanoid and root part; all nil when dead, loading or missing.
function CharacterService.GetAlive(player: Player): (Model?, Humanoid?, BasePart?)
	local character = player.Character
	if not character or not character.Parent then
		return nil, nil, nil
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local root = humanoid and humanoid.RootPart
	if not humanoid or not root or humanoid.Health <= 0 then
		return nil, nil, nil
	end
	return character, humanoid, root
end

local function isStance(value: any): boolean
	return type(value) == "string" and SPEEDS[value] ~= nil
end

local function join(part: Instance)
	if part:IsA("BasePart") then
		part.CollisionGroup = CharacterService.BODIES
	end
end

local function onCharacter(character: Model)
	character.DescendantAdded:Connect(join)
	for _, part in character:GetDescendants() do
		join(part)
	end
	character:SetAttribute("Stance", "Walk")
	character:SetAttribute("Flashlight", false)
	local humanoid = character:WaitForChild("Humanoid", 10)
	if not humanoid or not humanoid:IsA("Humanoid") then
		return
	end
	humanoid.WalkSpeed = Movement.WalkSpeed
	humanoid.UseJumpPower = false
	humanoid.JumpHeight = Movement.JumpHeight
	humanoid.Died:Connect(function()
		character:SetAttribute("Flashlight", false)
	end)
end

local function onPlayer(player: Player)
	player.CharacterAdded:Connect(onCharacter)
	if player.Character then
		task.spawn(onCharacter, player.Character)
	end
end

function CharacterService.Init()
	PhysicsService:RegisterCollisionGroup(CharacterService.BODIES)
	PhysicsService:CollisionGroupSetCollidable(CharacterService.BODIES, CharacterService.BODIES, false)

	Remote.Listen("SetStance", Movement.StanceRate, { isStance }, function(player: Player, stance: string): string?
		local character, humanoid = CharacterService.GetAlive(player)
		if not character or not humanoid then
			return "dead"
		end
		character:SetAttribute("Stance", stance)
		humanoid.WalkSpeed = SPEEDS[stance]
		return nil
	end)

	Players.PlayerAdded:Connect(onPlayer)
end

function CharacterService.Start()
	for _, player in Players:GetPlayers() do
		onPlayer(player)
	end
end

return CharacterService
