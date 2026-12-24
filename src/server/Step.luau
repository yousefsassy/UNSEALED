--!strict
-- A prompt that sets one chapter fact: a bolt, a lever, or one of B2's stand-ins. The part stands in Workspace.M8Chapter
-- (places/recovery/M8_B2_Patch.luau) and is named after its fact. The server checks rate and reach, then the fact's own
-- requirements (ChapterService). The prompt goes away once the fact is set. SiteService and StandInService use it.
-- Studio only: BindableFunction ServerStorage.StepTest(fact, { Player }) pulls a prompt; every server check applies.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local Interaction = require(ReplicatedStorage.Shared.Config.Interaction)
local RateLimit = require(script.Parent.RateLimit)
local Tell = require(script.Parent.Tell)
local ChapterService = require(script.Parent.Services.ChapterService)
local InteractionService = require(script.Parent.Services.InteractionService)

local limit = RateLimit.new(Interaction.TriggerRate.Burst, Interaction.TriggerRate.PerSecond)
local pulls: { [string]: (Player) -> string? } = {}

Players.PlayerRemoving:Connect(function(player: Player)
	limit:Forget(player)
end)

if RunService:IsStudio() then
	local hook = Instance.new("BindableFunction")
	hook.Name = "StepTest"
	hook.OnInvoke = function(fact: string, players: { Player }): any
		local answers = {}
		for i, player in players do
			answers[i] = pulls[fact](player) or "accepted"
		end
		return answers
	end
	hook.Parent = ServerStorage
end

-- ask: a further reason to refuse, asked after the fact's own requirements.
return function(part: Instance, ask: (() -> string?)?)
	local fact = part.Name
	local prompt = part:FindFirstChildWhichIsA("ProximityPrompt", true)
	assert(prompt, `Step: {part:GetFullName()} has no prompt`)
	local function pull(player: Player): string?
		if not limit:Allow(player) then
			return "rate"
		end
		local reachable, why = InteractionService.CanReach(player, part)
		if not reachable then
			return why
		end
		local refusal = ChapterService.Refusal(fact) or (ask and ask()) or ChapterService.Complete(fact, player)
		if refusal and refusal ~= "done" then -- done: a teammate was faster
			Tell(player, refusal)
		end
		return refusal
	end
	pulls[fact] = pull
	prompt.Triggered:Connect(pull)
	ChapterService.OnChanged(function()
		prompt.Enabled = not ChapterService.Has(fact)
	end)
end
