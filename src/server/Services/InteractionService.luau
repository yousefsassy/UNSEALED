--!strict
-- One reusable interaction pattern. An interactable is a Workspace object tagged Config.Interaction.Tag that
-- contains a ProximityPrompt (Studio-owned). Flow:
--   1. Prompt triggered -> server checks rate, a living character and distance -> opens a session for that
--      player and fires Interaction("Open", target) to that client, which shows the panel.
--   2. Panel buttons fire Interaction(target, action, on) -> Remote checks rate and argument types -> handler checks
--      the session matches, the player is alive and in range -> acts.
--   3. The server closes a session (and tells the client) on death, range loss, leaving or a removed target.
-- Actions: "Close" ends the session; a circuit's name (Config/Chapter) sets that circuit on or off and makes machinery
-- noise. The one interactable is the Security Terminal. Any number of players may have it open: a request says what it
-- wants, not "toggle", so two of them cannot undo each other, and the rules (ChapterService) decide.
-- One panel per player: the server-owned Player attribute OpenPanel names the open panel ("Interaction" here,
-- "Electrical" in TaskService); a trigger is refused while another panel is open.
-- CanReach (an acting agent per RoundState, alive, in prompt range, server line of sight) is shared with TaskService
-- and VaultService, so every prompt and panel action is refused outside Expedition and for non-participants.
-- Reset (RoundService): closes every session.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Chapter = require(ReplicatedStorage.Shared.Config.Chapter)
local Interaction = require(ReplicatedStorage.Shared.Config.Interaction)
local RateLimit = require(script.Parent.Parent.RateLimit)
local Remote = require(script.Parent.Parent.Remote)
local RoundState = require(script.Parent.Parent.RoundState)
local Tell = require(script.Parent.Parent.Tell)
local ChapterService = require(script.Parent.ChapterService)
local CharacterService = require(script.Parent.CharacterService)
local NoiseService = require(script.Parent.NoiseService)

local InteractionService = {}

local sessions: { [Player]: Instance } = {}
local triggerLimit = RateLimit.new(Interaction.TriggerRate.Burst, Interaction.TriggerRate.PerSecond)
local remote: RemoteEvent

local function getPrompt(target: Instance): ProximityPrompt?
	return target:FindFirstChildWhichIsA("ProximityPrompt", true)
end

local function promptPosition(prompt: ProximityPrompt): Vector3?
	local parent = prompt.Parent
	if parent and parent:IsA("Attachment") then
		return parent.WorldPosition
	elseif parent and parent:IsA("BasePart") then
		return parent.Position
	end
	return nil
end

local function isInteractable(value: any): boolean
	return typeof(value) == "Instance"
		and CollectionService:HasTag(value, Interaction.Tag)
		and value:IsDescendantOf(workspace)
end

local function isAction(value: any): boolean
	return value == "Close" or (type(value) == "string" and table.find(Chapter.Circuits.Names, value) ~= nil)
end

local function isBoolean(value: any): boolean
	return type(value) == "boolean"
end

local sightParams = RaycastParams.new()
sightParams.FilterType = Enum.RaycastFilterType.Exclude

-- Server line of sight from the head to the prompt point: clear, or the first hit belongs to target.
-- Characters never block (the engine's prompt check ignores them too).
local function inSight(character: Model, root: BasePart, target: Instance, position: Vector3): boolean
	local head = character:FindFirstChild("Head")
	local origin = if head and head:IsA("BasePart") then head.Position else root.Position
	local characters = {}
	for _, other in Players:GetPlayers() do
		if other.Character then
			table.insert(characters, other.Character)
		end
	end
	sightParams.FilterDescendantsInstances = characters
	local hit = workspace:Raycast(origin, position - origin, sightParams)
	return hit == nil or hit.Instance:IsDescendantOf(target)
end

-- True when the player may act this expedition (RoundState.CanAct), is alive, within the prompt's activation
-- distance (+ slack) of target and in line of sight. Sight is always checked here, whatever the prompt's
-- RequiresLineOfSight says: that property only drives the engine's client check, which bodies block. slack defaults to
-- Config.Interaction.DistanceSlack. When false, also why: "inactive" (not an acting agent) or "reach".
local function canReach(player: Player, target: Instance, slack: number?): (boolean, string?)
	if not RoundState.CanAct(player) then
		return false, "inactive"
	end
	local character, _, root = CharacterService.GetAlive(player)
	local prompt = getPrompt(target)
	local position = prompt and promptPosition(prompt)
	if not character or not root or not prompt or not position or not target:IsDescendantOf(workspace) then
		return false, "reach"
	end
	local reach = prompt.MaxActivationDistance + (slack or Interaction.DistanceSlack)
	if (root.Position - position).Magnitude > reach then
		return false, "reach"
	end
	if not inSight(character, root, target, position) then
		return false, "reach"
	end
	return true, nil
end
InteractionService.CanReach = canReach

local function close(player: Player)
	local target = sessions[player]
	if not target then
		return
	end
	sessions[player] = nil
	if player:GetAttribute("OpenPanel") == "Interaction" then
		player:SetAttribute("OpenPanel", nil)
	end
	if player.Parent == Players then
		remote:FireClient(player, "Close", target)
	end
end

local function onTriggered(target: Instance, player: Player)
	if not triggerLimit:Allow(player) then
		return
	end
	local open = player:GetAttribute("OpenPanel")
	if open ~= nil and open ~= "Interaction" then
		return -- another panel (electrical task) is open
	end
	local ok, why = canReach(player, target)
	if not ok then
		local text = if why == "inactive" then "not an acting agent" else "out of reach"
		warn(`[Interaction] trigger of {target:GetFullName()} by {player.UserId} rejected: {text}`)
		return
	end
	sessions[player] = target
	player:SetAttribute("OpenPanel", "Interaction")
	remote:FireClient(player, "Open", target)
end

-- Server-only, never yields (RoundService reset): closes every open panel.
function InteractionService.Reset()
	for player in sessions do
		close(player)
	end
end

local wired: { [Instance]: RBXScriptConnection } = {}

local function wire(target: Instance)
	local prompt = getPrompt(target)
	if wired[target] or not prompt then
		return
	end
	wired[target] = prompt.Triggered:Connect(function(player: Player)
		onTriggered(target, player)
	end)
end

function InteractionService.Init()
	remote = Remote.Listen(
		"Interaction",
		Interaction.ActionRate,
		{ isInteractable, isAction, isBoolean },
		function(player: Player, target: Instance, action: string, on: boolean): string?
			if sessions[player] ~= target then
				return "nosession"
			end
			local ok, why = canReach(player, target)
			if not ok then
				close(player)
				return why
			end
			if action == "Close" then
				sessions[player] = nil
				player:SetAttribute("OpenPanel", nil)
				return nil
			end
			local refusal = ChapterService.SetCircuit(action, on, player)
			if refusal == "done" then
				return nil -- a teammate asked for the same thing first
			elseif refusal then
				Tell(player, refusal)
				return refusal
			end
			local prompt = getPrompt(target)
			local position = prompt and promptPosition(prompt)
			if position then
				NoiseService.Emit(position, Interaction.ActivateNoise :: NoiseService.Tier, "terminal", player)
			end
			return nil
		end
	)

	CollectionService:GetInstanceAddedSignal(Interaction.Tag):Connect(wire)
	CollectionService:GetInstanceRemovedSignal(Interaction.Tag):Connect(function(target: Instance)
		local connection = wired[target]
		if connection then
			connection:Disconnect()
			wired[target] = nil
		end
	end)
	Players.PlayerRemoving:Connect(function(player: Player)
		sessions[player] = nil
		triggerLimit:Forget(player)
	end)
end

function InteractionService.Start()
	for _, target in CollectionService:GetTagged(Interaction.Tag) do
		wire(target)
	end
	while true do
		task.wait(Interaction.SessionCheckInterval)
		for player, target in sessions do
			if not canReach(player, target) then
				close(player)
			end
		end
	end
end

return InteractionService
