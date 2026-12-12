--!strict
-- Pure spectator rules (no Instances): who watches whom (RoundController), and the watched agent's view angles
-- (SpectatorService checks samples, client SpectatorView replays them). Spec: tests/Spectate.spec.luau.
-- Who spectates: a Dead or Waiting player while the expedition runs (Expedition phase, which includes the lift
-- countdown). Whom: the living current participants (Agent = Alive), passed in as ascending user ids.
export type Sample = { at: number, yaw: number, pitch: number }
-- One agent's recent view samples, oldest first, and the sender time now being shown.
export type Track = { samples: { Sample }, head: number }

local KEEP = 20 -- samples per track (1 s)
local CATCH_UP = 2 -- 1/s: how fast the shown time drifts to its place behind the newest sample; low hides jitter
local RESYNC = 0.5 -- seconds of error that jump instead (first sample, a track not watched lately, a long stall)
local ANGLE_SLACK = 1e-3 -- CFrame angles are 32-bit, so a half turn can exceed math.pi

local Spectate = {}

function Spectate.Active(phase: any, agent: any): boolean
	return phase == "Expedition" and (agent == "Dead" or agent == "Waiting")
end

-- The target to watch. candidates: valid target ids, ascending. step: 0 keeps the current target, +1 / -1 cycle
-- with wrap. A current target that is no longer valid is replaced by the next one after it in order (wrapping),
-- so losing a target moves on instead of jumping back to the first. nil: nobody to watch.
function Spectate.Pick(candidates: { number }, current: number?, step: number): number?
	local count = #candidates
	if count == 0 then
		return nil
	end
	local index = if current then table.find(candidates, current) else nil
	if index then
		return candidates[(index - 1 + step) % count + 1]
	end
	if current then
		for _, id in candidates do
			if id > current then
				return id
			end
		end
	end
	return candidates[1]
end

function Spectate.IsFinite(value: any): boolean
	return type(value) == "number" and math.abs(value) < math.huge -- NaN fails every comparison
end

function Spectate.IsYaw(value: any): boolean
	return Spectate.IsFinite(value) and math.abs(value) <= math.pi + ANGLE_SLACK
end

function Spectate.IsPitch(value: any): boolean
	return Spectate.IsFinite(value) and math.abs(value) <= math.pi / 2 + ANGLE_SLACK
end

-- A sample sent at `at` is usable at `now`: newer than the last one taken and near the receiver's clock.
function Spectate.IsFresh(at: number, now: number, last: number?, maxSkew: number): boolean
	return math.abs(now - at) <= maxSkew and (last == nil or at > last)
end

function Spectate.NewTrack(): Track
	return { samples = {}, head = 0 }
end

-- Adds a sample; a late or repeated one is dropped (the channel is unordered).
function Spectate.Push(track: Track, at: number, yaw: number, pitch: number)
	local samples = track.samples
	local newest = samples[#samples]
	if newest and at <= newest.at then
		return
	end
	table.insert(samples, { at = at, yaw = yaw, pitch = pitch })
	if #samples > KEEP then
		table.remove(samples, 1)
	end
end

-- Advances the track by dt and returns the view `delay` behind the newest sample, interpolated on sender time (so
-- network jitter does not show). Holds the newest view when samples stop. nil: no sample yet.
function Spectate.View(track: Track, dt: number, delay: number): (number?, number?)
	local samples = track.samples
	local newest = samples[#samples]
	if not newest then
		return nil, nil
	end
	local goal = newest.at - delay
	local head = track.head + dt
	head += (goal - head) * math.min(1, CATCH_UP * dt)
	if math.abs(goal - head) > RESYNC then
		head = goal
	end
	head = math.min(head, newest.at)
	track.head = head
	for index = #samples - 1, 1, -1 do
		local from, to = samples[index], samples[index + 1]
		if head >= from.at then
			local alpha = (head - from.at) / (to.at - from.at)
			local turn = (to.yaw - from.yaw + math.pi) % (2 * math.pi) - math.pi -- the short way round
			return from.yaw + turn * alpha, from.pitch + (to.pitch - from.pitch) * alpha
		end
	end
	return samples[1].yaw, samples[1].pitch
end

-- Third-person follow camera (M7 #059). Exponential easing: the same total movement however the time is split into
-- frames, and never past the goal.
function Spectate.Ease(current: number, goal: number, rate: number, dt: number): number
	return current + (goal - current) * (1 - math.exp(-rate * dt))
end

-- Eases an angle the short way round; the result may leave ±pi, which CFrame angles accept.
function Spectate.EaseAngle(current: number, goal: number, rate: number, dt: number): number
	local turn = (goal - current + math.pi) % (2 * math.pi) - math.pi
	return current + turn * (1 - math.exp(-rate * dt))
end

-- The camera boom length: geometry closer than the current length takes effect at once (the camera never enters
-- it); more room lets the boom ease back out. allowed: the free length this frame, already capped at the wanted one.
function Spectate.Boom(current: number, allowed: number, rate: number, dt: number): number
	if allowed <= current then
		return allowed
	end
	return Spectate.Ease(current, allowed, rate, dt)
end

return Spectate
