--!strict
-- Server side of the Listener's targeted audio cues (M5 Phase 5B). Presentation only: it turns the brain's authoritative
-- cues into one-way messages for the one player each concerns. It reads cues and the attack in flight and never writes
-- gameplay state; nothing waits for the client and no client reply exists (the remote has no OnServerEvent).
-- Message: (kind, epoch, cueId, serverTime, attackId?) with kind Warning (investigation warning), Retarget (newcomer or
-- reacquired player), Telegraph (attack windup, attackId), Cancel (that attack was withdrawn before its strike),
-- Clear (the player's cues are void: death, respawn, safe zone). `epoch` counts Listener resets, so a cue of an old
-- Listener can never be mistaken for a new one. The payload carries no position, state, target list or timer.
-- Client side: src/shared/CriticalCues.luau (rules) and src/client/Controllers/ListenerAudioController.luau.
local ListenerAudio = {}

local LOG_SIZE = 40
local KIND = { warning = "Warning", retarget = "Retarget", telegraph = "Telegraph" }

export type Fire = (
	player: Player,
	kind: string,
	epoch: number,
	cueId: number,
	serverTime: number,
	attackId: number?
) -> ()
export type Relay = {
	fire: Fire,
	serverTime: () -> number,
	epoch: number,
	tracked: { id: number, target: Player }?, -- the attack in flight, as last seen
	log: { any },
}

function ListenerAudio.new(fire: Fire, serverTime: () -> number): Relay
	return { fire = fire, serverTime = serverTime, epoch = 0, tracked = nil, log = {} }
end

local function send(r: Relay, player: Player, kind: string, cueId: number, attackId: number?)
	local at = r.serverTime()
	r.fire(player, kind, r.epoch, cueId, at, attackId)
	table.insert(
		r.log,
		{ kind = kind, player = player.Name, epoch = r.epoch, id = cueId, attackId = attackId, serverTime = at }
	)
	if #r.log > LOG_SIZE then
		table.remove(r.log, 1)
	end
end

-- A brain cue. Only warning, retarget and telegraph concern a player; `attackId` is the attack a telegraph opens.
function ListenerAudio.Cue(r: Relay, cue: { name: string, id: number, player: any? }, attackId: number?)
	local kind = KIND[cue.name]
	local player = cue.player :: Player?
	if not kind or not player or (kind == "Telegraph" and attackId == nil) then
		return
	end
	send(r, player, kind, cue.id, attackId)
end

-- Call once per brain tick, after the tick's strike and cues. `attack` is the brain's attack in flight (nil when none);
-- `resolvedId` is the attack whose strike resolved this tick. An attack that disappears unresolved was withdrawn
-- (retarget, lost, drop, safe zone): its target is told to stop the windup.
function ListenerAudio.Attack(r: Relay, attack: { id: number, target: any }?, resolvedId: number?)
	local tracked = r.tracked
	if tracked and (not attack or attack.id ~= tracked.id) and tracked.id ~= resolvedId then
		send(r, tracked.target, "Cancel", 0, tracked.id)
	end
	r.tracked = if attack then { id = attack.id, target = attack.target :: Player } else nil
end

-- The player's pending cues are void (their character died, was replaced or reached the safe zone).
function ListenerAudio.Clear(r: Relay, player: Player)
	send(r, player, "Clear", 0, nil)
end

-- The Listener was reset: a new epoch, and every player drops whatever they were playing.
function ListenerAudio.Reset(r: Relay, epoch: number, players: { Player })
	r.epoch, r.tracked = epoch, nil
	table.clear(r.log)
	for _, player in players do
		send(r, player, "Clear", 0, nil)
	end
end

return ListenerAudio
