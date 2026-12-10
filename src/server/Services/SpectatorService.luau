--!strict
-- Relays living agents' view angles to spectators (M6 #049): the SpectatorView UnreliableRemoteEvent, both directions.
--   client -> server: epoch, sentAt (server time), yaw, pitch
--   server -> spectators only (Dead or Waiting, Expedition): userId, epoch, sentAt, yaw, pitch
-- Presentation only. The angles are checked, forwarded and forgotten: no AI, movement or authorisation reads them, and
-- no position is accepted (spectators use the replicated body).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config.SpectatorView)
local Spectate = require(ReplicatedStorage.Shared.Spectate)
local Remote = require(script.Parent.Parent.Remote)
local RoundState = require(script.Parent.Parent.RoundState)

local SpectatorService = {}

local remote: RemoteEvent
local newest: { [Player]: number } = {} -- sentAt of the last sample taken from each player

local function onView(player: Player, epoch: number, sentAt: number, yaw: number, pitch: number): string?
	if epoch ~= RoundState.Epoch() then
		return "epoch"
	end
	if not RoundState.CanAct(player) then -- Expedition, an Alive participant, on the character this round spawned
		return "inactive"
	end
	if not Spectate.IsFresh(sentAt, workspace:GetServerTimeNow(), newest[player], Config.MaxSkew) then
		return "stale"
	end
	newest[player] = sentAt
	for _, other in Players:GetPlayers() do
		if other ~= player and Spectate.Active(RoundState.Phase(), other:GetAttribute("Agent")) then
			remote:FireClient(other, player.UserId, epoch, sentAt, yaw, pitch)
		end
	end
	return nil
end

function SpectatorService.Init()
	remote = Remote.Listen(
		"SpectatorView",
		Config.Rate,
		{ Spectate.IsFinite, Spectate.IsFinite, Spectate.IsYaw, Spectate.IsPitch },
		onView,
		true
	)
	Players.PlayerRemoving:Connect(function(player: Player)
		newest[player] = nil
	end)
end

return SpectatorService
