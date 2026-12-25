--!strict
-- The evidence case, and the broadcast that uses it. There is one case part for the whole server (Workspace.M8Chapter
-- .Evidence.Case); it is moved and never copied, and one value says where it is, so there can never be two:
--   InVault -> Held <-> Dropped (Untouched seconds, then the checkpoint) <-> Safe (at a checkpoint: stays there)
--   Held -> InMachine -> Safe (beside the machine)      Held -> Gone (left through the gate)
-- The first pickup sets the fact `evidence`, which starts the final act; losing the case afterwards never undoes it.
-- It drops where its carrier last stood on good ground. No such ground, nobody left alive, or lost during a lift ride:
-- it goes to the checkpoint, where the next return appears.
-- The broadcast needs the case only to start. It then ends at the server's deadline, whoever dies or leaves.
-- Every deadline is a value that the round's tick compares (Step), so there is no timer that could fire late.
-- Client requests (remote Evidence): SetDown, HandOver. The server picks the place and the teammate; nobody can take the
-- case from someone who carries it.
-- Replicated: attributes of the case, State and Holder (UserId, 0: nobody).
-- Studio only: BindableFunction ServerStorage.EvidenceTest.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local Evidence = require(ReplicatedStorage.Shared.Config.Evidence)
local Carry = require(script.Parent.Parent.Carry)
local DropSpot = require(script.Parent.Parent.DropSpot)
local RateLimit = require(script.Parent.Parent.RateLimit)
local Remote = require(script.Parent.Parent.Remote)
local RoundState = require(script.Parent.Parent.RoundState)
local Tell = require(script.Parent.Parent.Tell)
local ChapterService = require(script.Parent.ChapterService)
local CharacterService = require(script.Parent.CharacterService)
local InteractionService = require(script.Parent.InteractionService)
local VaultService = require(script.Parent.VaultService)

type State = "InVault" | "Held" | "Dropped" | "Safe" | "InMachine" | "Gone"

local EvidenceService = {}

local rooms: Instance
local graybox: { Instance }
local pads: Instance
local spots: Instance -- where the case rests: Vault, Machine, Beside
local case: BasePart
local weld: WeldConstraint
local prompt: ProximityPrompt
local machine: BasePart
local machinePrompt: ProximityPrompt

local state: State = "InVault"
local carry: Carry.Carry
local untouchedAt = 0 -- os.clock() time a dropped case goes to the checkpoint
local broadcastEnds = 0
local triggerLimit = RateLimit.new(Evidence.TriggerRate.Burst, Evidence.TriggerRate.PerSecond)

local function publish(new: State)
	state = new
	local holder = carry.Holder()
	case:SetAttribute("State", new)
	case:SetAttribute("Holder", if holder then holder.UserId else 0)
	prompt.Enabled = new == "InVault" or new == "Dropped" or new == "Safe"
end

-- Puts the case down. at: the floor or the surface under it.
local function rest(new: State, at: CFrame)
	weld.Part0 = nil
	case.Anchored = true
	case.CFrame = at * CFrame.new(0, case.Size.Y / 2, 0)
	publish(new)
end

local function spot(name: string): CFrame
	return (spots:FindFirstChild(name) :: BasePart).CFrame
end

local function toCheckpoint()
	local pad = pads:FindFirstChild(ChapterService.ReturnPad() :: string) :: BasePart
	rest("Safe", pad.CFrame * CFrame.new(0, pad.Size.Y / 2, 0))
	print(`[Evidence] at checkpoint {ChapterService.Checkpoint()}`)
end

local function setDown(at: CFrame)
	rest("Dropped", at)
	untouchedAt = os.clock() + Evidence.Untouched
end

-- Carry: the carrier died, respawned or left.
local function onLost(player: Player, last: Vector3?)
	local at = if last and not player:GetAttribute("Ride") then DropSpot(rooms, last, graybox) else nil
	if at then
		setDown(at)
	else
		toCheckpoint()
	end
	print(`[Evidence] lost by {player.UserId}: {state}`)
end

-- No yield between the checks of a caller and this: one player gets it.
local function give(player: Player)
	local _, humanoid, root = CharacterService.GetAlive(player)
	assert(
		humanoid and root and carry.Take(player, humanoid, root.Position),
		"EvidenceService: no free, living carrier"
	)
	case.CFrame = root.CFrame * Evidence.Back
	weld.Part0 = root
	case.Anchored = false
	publish("Held")
	print(`[Evidence] carried by {player.UserId}`)
end

local function onTake(player: Player): string?
	if not triggerLimit:Allow(player) then
		return "rate"
	end
	local reachable, why = InteractionService.CanReach(player, case, Evidence.DistanceSlack)
	if not reachable then
		return why
	end
	if not prompt.Enabled then
		return "state" -- a teammate was faster
	end
	if state == "InVault" then
		if VaultService.GetState() ~= "Open" then
			return "vault"
		end
		local refusal = ChapterService.Complete("evidence", player)
		if refusal then
			Tell(player, refusal)
			return refusal
		end
	end
	give(player)
	return nil
end

local function onBroadcast(player: Player): string?
	if not triggerLimit:Allow(player) then
		return "rate"
	end
	local reachable, why = InteractionService.CanReach(player, machine, Evidence.DistanceSlack)
	if not reachable then
		return why
	end
	local refusal = ChapterService.Refusal("broadcastStarted")
		or (if carry.Holder() ~= player then "case" else nil)
		or ChapterService.Complete("broadcastStarted", player)
	if refusal then
		Tell(player, refusal)
		return refusal
	end
	carry.Clear()
	machinePrompt.Enabled = false
	broadcastEnds = os.clock() + Evidence.BroadcastTime
	rest("InMachine", spot("Machine"))
	return nil
end

-- The nearest living teammate in reach with nothing solid in between (a case never goes through a door).
local function nearest(player: Player, root: BasePart): Player?
	local best, distance = nil, Evidence.HandOverRange
	local bodies = {}
	for _, other in Players:GetPlayers() do
		table.insert(bodies, other.Character)
	end
	local params = RaycastParams.new()
	params.FilterDescendantsInstances = bodies
	params.RespectCanCollide = true
	for _, other in Players:GetPlayers() do
		local _, _, body = CharacterService.GetAlive(other)
		if other ~= player and body and RoundState.CanAct(other) then
			local offset = body.Position - root.Position
			if offset.Magnitude <= distance and not workspace:Raycast(root.Position, offset, params) then
				best, distance = other, offset.Magnitude
			end
		end
	end
	return best
end

local function onRequest(player: Player, action: string): string?
	local _, _, root = CharacterService.GetAlive(player)
	if carry.Holder() ~= player or not root or not RoundState.CanAct(player) then
		return "holder"
	elseif player:GetAttribute("Ride") then
		return "ride"
	end
	if action == "SetDown" then
		local at = if player:GetAttribute("Closet") then nil else DropSpot(rooms, root.Position, graybox)
		if not at then
			Tell(player, "nospace")
			return "nospace"
		end
		carry.Clear()
		setDown(at)
		return nil
	end
	local teammate = nearest(player, root)
	if not teammate then
		Tell(player, "nobody")
		return "nobody"
	end
	carry.Clear()
	give(teammate)
	return nil
end

local function isAction(value: any): boolean
	return value == "SetDown" or value == "HandOver"
end

function EvidenceService.Holder(): Player?
	return carry.Holder()
end

function EvidenceService.Position(): Vector3
	return case.Position
end

-- RoundService's tick, during Expedition. living: how many agents are alive.
function EvidenceService.Step(living: number)
	local now = os.clock()
	local carrier = carry.Holder()
	if carrier then
		local _, _, root = CharacterService.GetAlive(carrier)
		if not root or root.Position.Y < Evidence.LostBelow then
			carry.Lose(carrier)
		elseif DropSpot(rooms, root.Position, graybox) then
			carry.Sample(root.Position)
		end
	elseif state == "Dropped" and (living == 0 or now >= untouchedAt) then
		toCheckpoint()
	elseif state == "InMachine" and now >= broadcastEnds and ChapterService.Complete("broadcastDone") == nil then
		rest("Safe", spot("Beside"))
	end
end

-- A lift ride ended (TransportService): a case nobody holds does not stay behind.
function EvidenceService.Settle()
	if state == "Dropped" or state == "Safe" then
		toCheckpoint()
	end
end

-- The way out (RoundService, non-yielding): the case left with its carrier, who is returned.
function EvidenceService.Secure(): Player?
	carry.Freeze()
	publish("Gone")
	return carry.Holder()
end

-- RoundService, before it removes the characters. Never yields.
function EvidenceService.Reset()
	carry.Clear()
	untouchedAt, broadcastEnds = 0, 0
	machinePrompt.Enabled = true
	rest("InVault", spot("Vault"))
end

function EvidenceService.Init()
	carry = Carry(onLost)
	rooms = workspace:WaitForChild("Facility"):WaitForChild("Rooms")
	local chapter = workspace:WaitForChild("M8Chapter")
	graybox = { workspace:WaitForChild("M8Blockout"), chapter:WaitForChild("Lift") }
	pads = chapter.Checkpoints
	local folder = chapter.Evidence
	spots = folder.Spots
	case = folder.Case
	weld = case:FindFirstChildOfClass("WeldConstraint") :: WeldConstraint
	prompt = case:FindFirstChildWhichIsA("ProximityPrompt", true) :: ProximityPrompt
	machine = folder.Machine
	machinePrompt = machine:FindFirstChildWhichIsA("ProximityPrompt", true) :: ProximityPrompt
	assert(weld and prompt and machinePrompt, "EvidenceService: run places/recovery/M8_B2_Patch.luau")
	prompt.Triggered:Connect(onTake)
	machinePrompt.Triggered:Connect(onBroadcast)
	Remote.Listen("Evidence", Evidence.RequestRate, { isAction }, onRequest)
	Players.PlayerRemoving:Connect(function(player: Player)
		carry.Lose(player)
		triggerLimit:Forget(player)
	end)
	if RunService:IsStudio() then
		local hook = Instance.new("BindableFunction")
		hook.Name = "EvidenceTest"
		hook.OnInvoke = function(command: string?, players: { Player }?, action: string?): any
			local answers = {}
			for i, player in players or {} do -- all in one frame
				answers[i] = (
					if command == "Take"
						then onTake(player)
						elseif command == "Broadcast" then onBroadcast(player)
						else onRequest(player, action :: string)
				) or "accepted"
			end
			local holder = carry.Holder()
			return {
				Answers = answers,
				State = state,
				Holder = if holder then holder.UserId else 0,
				Position = case.Position,
				Welded = weld.Part0 ~= nil,
				Anchored = case.Anchored,
				Untouched = untouchedAt - os.clock(),
			}
		end
		hook.Parent = ServerStorage
	end
end

return EvidenceService
