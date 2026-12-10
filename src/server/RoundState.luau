--!strict
-- The authoritative round phase, expedition epoch and the agents allowed to act (M6). Written only by
-- RoundService; read by gameplay services. It requires nothing, so any service can require it without a cycle.
-- CanAct is the gameplay authorisation: a living character alone is not enough. It must be Expedition, the player
-- must be an Alive participant of this expedition, and still on the character this expedition spawned for them.
-- Replicated (Workspace attributes, server-written): Phase, Expedition (the epoch).
local RoundState = {}

local phase = "Idle"
local epoch = 0
local agents: { [Player]: Model } = {}

function RoundState.Phase(): string
	return phase
end

function RoundState.Epoch(): number
	return epoch
end

-- Gameplay runs (Listener, tasks, vault, interactions) only during Expedition.
function RoundState.Active(): boolean
	return phase == "Expedition"
end

function RoundState.CanAct(player: Player): boolean
	local character = agents[player]
	return phase == "Expedition" and character ~= nil and player.Character == character and character.Parent ~= nil
end

-- RoundService only, below.
function RoundState.SetPhase(new: string)
	phase = new
	workspace:SetAttribute("Phase", new)
end

-- A new expedition: nobody may act until RoundService admits and spawns them again.
function RoundState.NextEpoch(): number
	epoch += 1
	table.clear(agents)
	workspace:SetAttribute("Expedition", epoch)
	return epoch
end

function RoundState.SetAgent(player: Player, character: Model?)
	agents[player] = character
end

return RoundState
