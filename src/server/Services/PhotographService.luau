--!strict
-- The photograph on his cabinet (M8-C1a.5; exists only while HouseService.Night() does). One team object, always in
-- exactly one place, and one value says which:
--   Cabinet -> Held (in somebody's pocket, not drawn) -> Cabinet (put back) | Dropped (on the ground) -> Held
-- It falls where its carrier last stood on good ground when they die, respawn or leave. Without such ground, or lost
-- during a lift ride, it is back on the cabinet. Anybody may pick it up. It sets no fact: the B2 clue `cluePhotograph` on
-- the same cabinet is separate. That it is gone matters only once the Mourner sees the empty place (MournerService).
-- Replicated: attributes of the part, State and Holder (UserId, 0: nobody).
-- Studio only: BindableFunction ServerStorage.PhotographTest.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local Mourner = require(ReplicatedStorage.Shared.Config.Mourner)
local Carry = require(script.Parent.Parent.Carry)
local DropSpot = require(script.Parent.Parent.DropSpot)
local RateLimit = require(script.Parent.Parent.RateLimit)
local Tell = require(script.Parent.Parent.Tell)
local CharacterService = require(script.Parent.CharacterService)
local HouseService = require(script.Parent.HouseService)
local InteractionService = require(script.Parent.InteractionService)

type State = "Cabinet" | "Held" | "Dropped"

local Photograph = Mourner.Photograph

local PhotographService = {}

local photograph: BasePart? = nil
local home: BasePart
local takePrompt: ProximityPrompt
local backPrompt: ProximityPrompt
local rooms: Instance
local graybox: { Instance }
local state: State = "Cabinet"
local carry: Carry.Carry
local limit = RateLimit.new(Photograph.Rate.Burst, Photograph.Rate.PerSecond)

local function publish(new: State, at: CFrame?)
	local part = photograph :: BasePart
	local holder = carry.Holder()
	state = new
	part.CFrame = at or part.CFrame
	part.Transparency = if new == "Held" then 1 else 0
	takePrompt.Enabled = new ~= "Held"
	backPrompt.Enabled = new == "Held"
	part:SetAttribute("State", new)
	part:SetAttribute("Holder", if holder then holder.UserId else 0)
end

local function onLost(player: Player, last: Vector3?)
	local at = if last and not player:GetAttribute("Ride") then DropSpot(rooms, last, graybox) else nil
	if at then
		publish("Dropped", at * CFrame.new(0, 0.06, 0) * CFrame.Angles(-math.pi / 2, 0, 0))
	else
		publish("Cabinet", home.CFrame)
	end
	print(`[Photograph] lost by {player.UserId}: {state}`)
end

-- No yield between the checks and the change: one player gets it.
local function onTake(player: Player): string?
	local part = photograph :: BasePart
	if not limit:Allow(player) then
		return "rate"
	end
	local reachable, why = InteractionService.CanReach(player, part, Photograph.Slack)
	if not reachable then
		return why
	elseif state == "Held" then
		return "state" -- a teammate was faster
	end
	local _, humanoid, root = CharacterService.GetAlive(player)
	if not humanoid or not root or not carry.Take(player, humanoid, root.Position) then
		return "inactive"
	end
	publish("Held")
	return nil
end

local function onBack(player: Player): string?
	if not limit:Allow(player) then
		return "rate"
	end
	local reachable, why = InteractionService.CanReach(player, home, Photograph.Slack)
	if not reachable then
		return why
	elseif carry.Holder() ~= player then
		Tell(player, "photograph")
		return "holder"
	end
	carry.Clear()
	publish("Cabinet", home.CFrame)
	return nil
end

function PhotographService.Missing(): boolean
	return photograph ~= nil and state ~= "Cabinet"
end

function PhotographService.Place(): Vector3
	return home.Position
end

-- RoundService, before it removes the characters. Never yields.
function PhotographService.Reset()
	if photograph then
		carry.Clear()
		publish("Cabinet", home.CFrame)
	end
end

function PhotographService.Init()
	local night = HouseService.Night()
	if not night then
		return
	end
	local things: any = night:FindFirstChild("Things")
	assert(things, "PhotographService: rerun places/recovery/M8_C1A_Patch.luau")
	photograph, home = things.Photograph, things.PhotographPlace
	takePrompt = things.Photograph:FindFirstChildWhichIsA("ProximityPrompt", true)
	backPrompt = things.PhotographPlace:FindFirstChildWhichIsA("ProximityPrompt", true)
	rooms = workspace:WaitForChild("Facility"):WaitForChild("Rooms")
	graybox = { workspace:WaitForChild("M8Blockout"), workspace:WaitForChild("M8Chapter"):WaitForChild("Lift") }
	carry = Carry(onLost)
	publish("Cabinet", home.CFrame)
	takePrompt.Triggered:Connect(onTake)
	backPrompt.Triggered:Connect(onBack)
	Players.PlayerRemoving:Connect(function(player: Player)
		carry.Lose(player)
		limit:Forget(player)
	end)
	if RunService:IsStudio() then
		local hook = Instance.new("BindableFunction")
		hook.Name = "PhotographTest"
		hook.OnInvoke = function(command: string?, player: Player?): any
			local answer = if command == "Take" and player
				then onTake(player)
				elseif command == "Back" and player then onBack(player)
				else nil
			local holder = carry.Holder()
			return {
				Answer = answer,
				State = state,
				Holder = holder and holder.Name,
				Position = things.Photograph.Position,
			}
		end
		hook.Parent = ServerStorage
	end
end

function PhotographService.Start()
	if not photograph then
		return
	end
	while true do
		task.wait(Photograph.Sample)
		local carrier = carry.Holder()
		if carrier then
			local _, _, root = CharacterService.GetAlive(carrier)
			if not root or root.Position.Y < Photograph.LostBelow then
				carry.Lose(carrier)
			elseif DropSpot(rooms, root.Position, graybox) then
				carry.Sample(root.Position)
			end
		end
	end
end

return PhotographService
