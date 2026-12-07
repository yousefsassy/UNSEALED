--!strict
-- One reusable interaction pattern. An interactable is a Workspace object tagged Config.Interaction.Tag that
-- contains a ProximityPrompt (Studio-owned). Flow:
--   1. Prompt triggered -> server checks rate, a living character and distance -> opens a session for that
--      player and fires Interaction("Open", target) to that client, which shows the panel.
--   2. Panel buttons fire Interaction(target, action) -> Remote checks rate and argument types -> handler checks
--      the session matches, the player is alive and in range -> acts.
--   3. The server closes a session (and tells the client) on death, range loss, leaving or a removed target.
-- Actions: "Activate" counts Activations on the target and emits machinery noise; "Close" ends the session.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Interaction = require(ReplicatedStorage.Shared.Config.Interaction)
local RateLimit = require(script.Parent.Parent.RateLimit)
local Remote = require(script.Parent.Parent.Remote)
local CharacterService = require(script.Parent.CharacterService)
local NoiseService = require(script.Parent.NoiseService)

local ACTIONS = { Activate = true, Close = true }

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
	return type(value) == "string" and ACTIONS[value] == true
end

-- True when the player is alive and within the prompt's activation distance (+ slack) of target.
local function canReach(player: Player, target: Instance): boolean
	local _, _, root = CharacterService.GetAlive(player)
	local prompt = getPrompt(target)
	local position = prompt and promptPosition(prompt)
	if not root or not prompt or not position or not target:IsDescendantOf(workspace) then
		return false
	end
	return (root.Position - position).Magnitude <= prompt.MaxActivationDistance + Interaction.DistanceSlack
end

local function close(player: Player)
	local target = sessions[player]
	if not target then
		return
	end
	sessions[player] = nil
	if player.Parent == Players then
		remote:FireClient(player, "Close", target)
	end
end

local function onTriggered(target: Instance, player: Player)
	if not triggerLimit:Allow(player) then
		return
	end
	if not canReach(player, target) then
		warn(`[Interaction] trigger of {target:GetFullName()} by {player.UserId} rejected: out of reach`)
		return
	end
	sessions[player] = target
	remote:FireClient(player, "Open", target)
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
		{ isInteractable, isAction },
		function(player: Player, target: Instance, action: string): string?
			if sessions[player] ~= target then
				return "nosession"
			end
			if not canReach(player, target) then
				close(player)
				return "reach"
			end
			if action == "Close" then
				sessions[player] = nil
				return nil
			end
			target:SetAttribute("Activations", ((target:GetAttribute("Activations") :: number?) or 0) + 1)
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
