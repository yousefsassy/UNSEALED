--!strict
-- Decides what the client does with the Listener's targeted cues (ListenerCue remote). Pure: no Instances, no clock of its
-- own, so it is unit-tested (tests/CriticalCues.spec.luau). Presentation only: it can never touch gameplay, and the server
-- never waits for it (no acknowledgement exists).
-- One voice. A newer cue of equal or higher priority replaces the one playing; a lower one waits until it ends, unless it
-- expires first. Cancel stops only the telegraph of that attack. Obsolete cues are rejected by epoch (a Reset) and id
-- (duplicates and anything older than the newest cue seen).
local CriticalCues = {}

export type Spec = { length: number, priority: number, expiry: number }
export type Play = { kind: string, position: number, attackId: number? }
export type Result = { stop: boolean, play: Play?, rejected: string? }
export type State = {
	specs: { [string]: Spec },
	catchUpTail: number,
	strikeGuard: number,
	epoch: number,
	lastId: number,
	active: { kind: string, endsAt: number, attackId: number? }?,
	pending: { kind: string, id: number, serverTime: number, attackId: number? }?,
}

function CriticalCues.new(specs: { [string]: Spec }, catchUpTail: number, strikeGuard: number): State
	return {
		specs = specs,
		catchUpTail = catchUpTail,
		strikeGuard = strikeGuard,
		epoch = 0,
		lastId = 0,
		active = nil,
		pending = nil,
	}
end

-- Seconds into the sound to start at, or nil when the cue is no longer worth playing.
local function startPosition(s: State, kind: string, late: number): number?
	local spec = s.specs[kind]
	if kind == "Telegraph" then
		if late >= spec.length - s.strikeGuard then
			return nil -- the strike is due (or past): a windup now would be a lie
		end
		return math.max(0, math.min(late, spec.length - s.catchUpTail))
	end
	if late > spec.expiry then
		return nil -- most of the 3 s lead is spent; the hunt sound has taken over
	end
	return 0
end

local function start(
	s: State,
	now: number,
	serverNow: number,
	kind: string,
	serverTime: number,
	attackId: number?
): Play?
	local position = startPosition(s, kind, math.max(0, serverNow - serverTime))
	if position == nil then
		return nil
	end
	s.active = { kind = kind, endsAt = now + s.specs[kind].length - position, attackId = attackId }
	return { kind = kind, position = position, attackId = attackId }
end

local function clear(s: State)
	s.active, s.pending = nil, nil
end

local function handle(
	s: State,
	now: number,
	serverNow: number,
	kind: string,
	id: number,
	serverTime: number,
	attackId: number?
): Result
	if kind == "Clear" then
		local hadVoice = s.active ~= nil
		clear(s)
		return { stop = hadVoice }
	elseif kind == "Cancel" then
		local active, pending = s.active, s.pending
		if pending and attackId ~= nil and pending.attackId == attackId then
			s.pending = nil
		end
		if active and attackId ~= nil and active.attackId == attackId then
			s.active = nil
			return { stop = true }
		end
		return { stop = false }
	end

	local spec = s.specs[kind]
	if not spec then
		return { stop = false, rejected = "unknown kind" }
	end
	if id <= s.lastId then
		return { stop = false, rejected = "duplicate" }
	end
	s.lastId = id

	local active = s.active
	if active and active.endsAt <= now then
		s.active, active = nil, nil
	end
	if active and spec.priority < s.specs[active.kind].priority then
		local pending = s.pending
		if not pending or spec.priority >= s.specs[pending.kind].priority then
			s.pending = { kind = kind, id = id, serverTime = serverTime, attackId = attackId }
		end
		return { stop = false }
	end
	local play = start(s, now, serverNow, kind, serverTime, attackId)
	if not play then
		return { stop = false, rejected = "expired" }
	end
	return { stop = active ~= nil, play = play }
end

-- A cue from the server. `now` is the local clock (os.clock), `serverNow` workspace:GetServerTimeNow().
-- kind: Warning | Retarget | Telegraph | Cancel | Clear. Cancel and Clear are idempotent and carry no cue id.
function CriticalCues.Receive(
	s: State,
	now: number,
	serverNow: number,
	kind: string,
	epoch: number,
	id: number,
	serverTime: number,
	attackId: number?
): Result
	if epoch < s.epoch then
		return { stop = false, rejected = "stale epoch" }
	end
	local newEpoch = epoch > s.epoch
	local hadVoice = s.active ~= nil
	if newEpoch then -- the Listener was reset: everything of the old one is obsolete
		s.epoch, s.lastId = epoch, 0
		clear(s)
	end
	local result = handle(s, now, serverNow, kind, id, serverTime, attackId)
	if newEpoch and hadVoice then
		result.stop = true
	end
	return result
end

-- Call while anything is playing or waiting. Returns the waiting cue once the voice is free (it may have expired).
function CriticalCues.Tick(s: State, now: number, serverNow: number): Result
	local active = s.active
	if active and active.endsAt <= now then
		s.active = nil
		active = nil
	end
	local pending = s.pending
	if active or not pending then
		return { stop = false }
	end
	s.pending = nil
	local play = start(s, now, serverNow, pending.kind, pending.serverTime, pending.attackId)
	if not play then
		return { stop = false, rejected = "expired" }
	end
	return { stop = false, play = play }
end

-- The cue currently audible (kind and local end time), or nil. The windup silencing and the accessibility twin (caption
-- and visual warning) both follow it, so they can never show more, longer or other than the sound plays.
function CriticalCues.Showing(s: State, now: number): (string?, number?)
	local active = s.active
	if active and active.endsAt > now then
		return active.kind, active.endsAt
	end
	return nil, nil
end

-- True while a cue is playing or waiting (drives ducking and whether Tick needs calling).
function CriticalCues.Busy(s: State, now: number): boolean
	local active = s.active
	return s.pending ~= nil or (active ~= nil and active.endsAt > now)
end

return CriticalCues
