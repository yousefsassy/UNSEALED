--!strict
-- The Listener's decisions (pure: no Instances, no clock, no live player positions). Spec: tests/ListenerBrain.spec.
-- The service feeds it heard noise (Hear), touch-range contact (Contact), its own body position and whether it is
-- moving, and calls Tick every Config/Listener.TickInterval. It reads back state, goal, speed, cues and strikes.
--
-- States: Dormant (asleep at spawn) -> Listening (waking, then patrolling with listening pauses) -> Investigating
-- (going to a noise, then standing to listen) -> Hunting (chasing a player's last known position) -> Lost
-- (searching around it) -> Listening. It never goes back to Dormant before Reset.
--
-- Invariants:
--   * Pursuit uses only stimulus positions (last known positions); a player's live position never enters the brain.
--   * Only PlayerSources (footsteps, landings) and Contact name a player. Machinery, terminals and Structural noise
--     are locations only, so they can never confirm, warn about, or update the position of a player.
--   * Hunting starts only from the investigation and candidate a warning cue was issued for, at least WarningLead
--     after that cue, and only with ConfirmCount fresh stimuli from the candidate heard after the cue.
--   * A new investigation or candidate drops the old warning, so an old warning can never shorten a new hunt's lead.
--   * `warned` records, for the current uninterrupted hunt only, the earliest an attack on each acquired player may
--     start: WarningLead after their first warning (the investigation warning for the first target, the retarget cue
--     for anyone else). The windup comes on top. Every retarget cues, but reacquiring a recorded player never restarts
--     the lead, so trading the Listener's attention cannot hold off its attacks for ever.
--   * A record goes when the hunt ends or the player is dropped (Drop, TargetDown). The brain sees players, not
--     characters: the service must Drop a player whose character dies, is replaced or reaches the safe zone.
local Brain = {}

export type State = "Dormant" | "Listening" | "Investigating" | "Hunting" | "Lost"
export type Stimulus = { time: number, position: Vector3, player: any?, source: string }
export type Cue = { name: string, time: number, player: any?, id: number }
export type Attack = { id: number, target: any, startedAt: number, strikeAt: number, facing: Vector3 }
export type Focus = { player: any?, position: Vector3, id: number }
export type Warning = { player: any, investigation: number, time: number }
export type PatrolPoint = { name: string, position: Vector3 }
export type NoiseEvent = { position: Vector3, tier: string, source: string, player: any?, radius: number }

local function flat(v: Vector3): Vector3
	return Vector3.new(v.X, 0, v.Z)
end

-- `position` is where the body stands at creation (default: origin), so hearing is judged from there at once.
function Brain.new(config: any, rng: Random, patrol: { PatrolPoint }, position: Vector3?)
	return {
		config = config,
		rng = rng,
		patrol = patrol,
		state = "Dormant" :: State,
		position = position or Vector3.zero,
		moving = false,
		waking = false,
		wakeUntil = 0,
		agitated = false,
		stimuli = {} :: { Stimulus },
		focus = nil :: Focus?,
		investigation = 0,
		arrivedAt = nil :: number?,
		warning = nil :: Warning?,
		target = nil :: any?,
		lastSwitchAt = 0,
		lkp = nil :: Vector3?,
		lkpTime = 0,
		lastHuntLead = nil :: number?,
		lostCenter = nil :: Vector3?,
		lostUntil = 0,
		goal = nil :: Vector3?,
		speed = 0,
		paused = false,
		pauseUntil = 0,
		nextPauseAt = math.huge,
		lastPatrol = nil :: string?,
		attack = nil :: Attack?,
		attackSeq = 0,
		cooldownUntil = 0,
		warned = {} :: { [any]: number }, -- player -> earliest an attack on them may start, this hunt
		cues = {} :: { Cue },
		cueSeq = 0,
	}
end

export type Brain = typeof(Brain.new(nil, Random.new(), {}))

local function cue(b: Brain, name: string, now: number, player: any?)
	b.cueSeq += 1
	table.insert(b.cues, { name = name, time = now, player = player, id = b.cueSeq })
end

local function latest(b: Brain, player: any): Stimulus?
	local best: Stimulus? = nil
	for _, s in b.stimuli do
		if s.player == player and (best == nil or s.time > best.time) then
			best = s
		end
	end
	return best
end

-- At least ConfirmCount stimuli from player within the last ConfirmWindow, all strictly after `since`.
function Brain.Confirmed(b: Brain, player: any, since: number, now: number): boolean
	local from = math.max(since, now - b.config.ConfirmWindow)
	local n = 0
	for _, s in b.stimuli do
		if s.player == player and s.time > from and s.time <= now then
			n += 1
		end
	end
	return n >= b.config.ConfirmCount
end

local function fresh(b: Brain, player: any, now: number): boolean
	local s = latest(b, player)
	return s ~= nil and now - s.time <= b.config.ConfirmWindow
end

local function schedulePause(b: Brain, now: number)
	local every = b.config.PauseEvery
	b.nextPauseAt = now + b.rng:NextNumber(every.Min, every.Max)
end

local function toListening(b: Brain, now: number)
	b.state = "Listening"
	b.focus, b.warning, b.arrivedAt, b.target, b.attack, b.goal = nil, nil, nil, nil, nil, nil
	table.clear(b.warned)
	schedulePause(b, now)
end

local function startInvestigation(b: Brain, player: any?, position: Vector3)
	b.investigation += 1
	b.focus = { player = player, position = position, id = b.investigation }
	b.state = "Investigating"
	b.arrivedAt, b.warning, b.paused, b.goal = nil, nil, false, nil
end

local function lose(b: Brain, now: number)
	b.state = "Lost"
	b.lostCenter = b.lkp
	b.lostUntil = now + (if b.agitated then b.config.LostSearchAgitated else b.config.LostSearch)
	b.target, b.attack, b.goal, b.focus, b.warning = nil, nil, nil, nil, nil
	table.clear(b.warned)
	schedulePause(b, now)
	cue(b, "lost", now)
end

-- A newly sensed stimulus while awake (not waking) may redirect attention.
local function consider(b: Brain, s: Stimulus)
	local focus = b.focus
	if b.state == "Hunting" then
		if s.player ~= nil and s.player == b.target then
			b.lkp, b.lkpTime = s.position, s.time
		end
		return -- other players are weighed for retargeting in Tick; locations never steer a hunt
	end
	if s.player ~= nil then
		if focus and focus.player == s.player then
			focus.position = s.position
			b.arrivedAt = nil
		elseif not (focus and focus.player ~= nil and fresh(b, focus.player, s.time)) then
			startInvestigation(b, s.player, s.position)
		end
		return
	end
	-- A location never displaces a player who is still being heard.
	if focus and focus.player ~= nil and fresh(b, focus.player, s.time) then
		return
	end
	-- The same machine again (repeated vault noise) does not restart the investigation.
	if focus and focus.player == nil and (focus.position - s.position).Magnitude <= b.config.SameSourceDistance then
		return
	end
	startInvestigation(b, nil, s.position)
end

local function sense(b: Brain, s: Stimulus)
	table.insert(b.stimuli, s)
	if b.state == "Dormant" then
		b.state, b.waking, b.wakeUntil = "Listening", true, s.time + b.config.WakeTime
		cue(b, "wake", s.time)
	elseif not b.waking then
		consider(b, s)
	end
end

-- A noise event. Returns whether it was heard. event.player is ignored unless the source is a PlayerSource.
function Brain.Hear(b: Brain, event: NoiseEvent, now: number): boolean
	local c = b.config
	local hears = if b.state == "Dormant" then c.DormantHears else c.AwakeHears
	if not hears[event.tier] then
		return false
	end
	if event.tier ~= "Structural" then
		local reach = event.radius * (if b.moving then c.MovingHearing else 1)
		if (event.position - b.position).Magnitude > reach then
			return false
		end
	end
	if event.source == "vault" then
		b.agitated = true -- once; never cleared before Reset
	end
	local player = if c.PlayerSources[event.source] then event.player else nil
	sense(b, { time = now, position = event.position, player = player, source = event.source })
	return true
end

-- Physical contact (the service checked range and a clear line). Not hearing: it works on silent players.
function Brain.Contact(b: Brain, player: any, position: Vector3, now: number)
	sense(b, { time = now, position = position, player = player, source = "contact" })
end

local function forgetPlayer(b: Brain, player: any)
	for i = #b.stimuli, 1, -1 do
		if b.stimuli[i].player == player then
			table.remove(b.stimuli, i)
		end
	end
	b.warned[player] = nil
	if b.warning and b.warning.player == player then
		b.warning = nil
	end
	if b.attack and b.attack.target == player then
		b.attack = nil
	end
end

-- The player left the Listener's reach without being killed by it (safe zone, other death, left the game).
function Brain.Drop(b: Brain, player: any, now: number)
	forgetPlayer(b, player)
	if b.state == "Hunting" and b.target == player then
		lose(b, now)
	elseif b.focus and b.focus.player == player then
		toListening(b, now)
	end
end

-- The Listener's strike killed the player: stand still for PostKillPause, then patrol.
function Brain.TargetDown(b: Brain, player: any, now: number)
	forgetPlayer(b, player)
	if b.target == player or (b.focus and b.focus.player == player) then
		toListening(b, now)
		b.paused, b.pauseUntil = true, now + b.config.PostKillPause
	end
end

-- The service could not reach the current goal (after its retries and alternative goals).
function Brain.Unreachable(b: Brain, now: number)
	if b.state == "Investigating" then
		b.arrivedAt = b.arrivedAt or now -- listen from here
	elseif b.state == "Hunting" then
		lose(b, now)
	end
	b.goal = nil -- Listening / Lost pick a different point next tick
end

local function arrived(b: Brain, point: Vector3): boolean
	return flat(point - b.position).Magnitude <= b.config.ArriveDistance
end

local function pickPatrol(b: Brain): Vector3?
	local weights = if b.agitated then b.config.PatrolWeightsAgitated else b.config.PatrolWeights
	local total = 0
	for _, p in b.patrol do
		if p.name ~= b.lastPatrol then
			total += weights[p.name] or 0
		end
	end
	if total <= 0 then
		return nil
	end
	local roll = b.rng:NextNumber(0, total)
	for _, p in b.patrol do
		if p.name ~= b.lastPatrol then
			roll -= weights[p.name] or 0
			if roll <= 0 then
				b.lastPatrol = p.name
				return p.position
			end
		end
	end
	return nil
end

local function pickSearch(b: Brain): Vector3?
	local center = b.lostCenter
	if not center then
		return nil
	end
	local angle = b.rng:NextNumber(0, 2 * math.pi)
	local radius = b.config.SearchRadius * math.sqrt(b.rng:NextNumber())
	return center + Vector3.new(math.cos(angle) * radius, 0, math.sin(angle) * radius)
end

local function startHunt(b: Brain, player: any, now: number)
	local warning = b.warning :: Warning
	local s = latest(b, player) :: Stimulus
	b.state, b.target, b.lastSwitchAt = "Hunting", player, now
	b.lkp, b.lkpTime = s.position, s.time
	b.lastHuntLead = now - warning.time
	b.warned[player] = warning.time + b.config.WarningLead -- already passed
	b.focus, b.warning, b.arrivedAt, b.paused = nil, nil, nil, false
	cue(b, "hunt", now, player)
end

-- Listening pauses (Listening and Lost). Returns true while paused.
local function pausing(b: Brain, now: number): boolean
	if b.paused then
		if now < b.pauseUntil then
			return true
		end
		b.paused = false
		schedulePause(b, now)
	end
	if now >= b.nextPauseAt then
		b.paused = true
		b.pauseUntil = now + (if b.agitated then b.config.PauseTimeAgitated else b.config.PauseTime)
		return true
	end
	return false
end

local function tickHunt(b: Brain, now: number): Attack?
	local c = b.config
	-- Retarget: only after the lock, only when the current target has gone quiet, only to a confirmed player.
	if now - b.lastSwitchAt >= c.TargetSwitchLock and now - b.lkpTime > c.ConfirmWindow then
		local best: Stimulus? = nil
		for _, s in b.stimuli do
			if s.player ~= nil and s.player ~= b.target and (best == nil or s.time > best.time) then
				if Brain.Confirmed(b, s.player, -math.huge, now) then
					best = s
				end
			end
		end
		if best then
			b.target, b.lastSwitchAt, b.attack = best.player, now, nil
			b.lkp, b.lkpTime = best.position, best.time
			b.warned[best.player] = b.warned[best.player] or now + c.WarningLead
			cue(b, "retarget", now, best.player)
		end
	end
	local lkp = b.lkp :: Vector3
	if now - b.lkpTime >= c.HuntEvidenceTimeout or (arrived(b, lkp) and now - b.lkpTime >= c.StaleLKP) then
		lose(b, now)
		return nil
	end
	local attack = b.attack
	if attack and now >= attack.strikeAt then
		b.attack = nil
		b.cooldownUntil = now + c.AttackCooldown
		return attack
	end
	if
		not attack
		and now >= b.cooldownUntil
		and now >= b.warned[b.target]
		and now - b.lkpTime <= c.ConfirmWindow
		and (lkp - b.position).Magnitude <= c.AttackTrigger
	then
		b.attackSeq += 1
		local facing = flat(lkp - b.position)
		b.attack = {
			id = b.attackSeq,
			target = b.target,
			startedAt = now,
			strikeAt = now + c.AttackWindup,
			facing = if facing.Magnitude > 1e-3 then facing.Unit else Vector3.zAxis,
		}
		cue(b, "telegraph", now, b.target)
	end
	b.goal = if b.attack then nil else lkp
	b.speed = if b.attack then 0 else c.HuntSpeed
	return nil
end

local function tickInvestigation(b: Brain, now: number)
	local c = b.config
	local focus = b.focus :: Focus
	local candidate = focus.player
	if candidate ~= nil then
		local warning = b.warning
		if warning and warning.player == candidate and warning.investigation == focus.id then
			if now - warning.time >= c.WarningLead and Brain.Confirmed(b, candidate, warning.time, now) then
				startHunt(b, candidate, now)
				return
			end
		elseif Brain.Confirmed(b, candidate, -math.huge, now) then
			b.warning = { player = candidate, investigation = focus.id, time = now }
			cue(b, "warning", now, candidate)
		end
	end
	if not b.arrivedAt and arrived(b, focus.position) then
		b.arrivedAt = now
	end
	if b.arrivedAt and now - b.arrivedAt >= c.ArrivalSearch then
		toListening(b, now)
		return
	end
	b.goal = if b.arrivedAt then nil else focus.position
	b.speed = if b.arrivedAt then 0 else (if b.agitated then c.InvestigateSpeedAgitated else c.InvestigateSpeed)
end

-- Advances the brain to `now`. Returns an attack whose windup just finished (the service resolves the strike).
function Brain.Tick(b: Brain, now: number): Attack?
	local c = b.config
	for i = #b.stimuli, 1, -1 do
		if now - b.stimuli[i].time > c.StimulusLifetime then
			table.remove(b.stimuli, i)
		end
	end
	if b.state == "Dormant" then
		b.goal, b.speed = nil, 0
		return nil
	end
	if b.waking then
		if now < b.wakeUntil then
			b.goal, b.speed = nil, 0
			return nil
		end
		-- Woken: attend to what is still fresh, a player before a location. Timestamps stay as heard.
		b.waking = false
		toListening(b, now)
		local best: Stimulus? = nil
		for _, s in b.stimuli do
			local better = best == nil
				or (s.player ~= nil and best.player == nil)
				or ((s.player ~= nil) == (best.player ~= nil) and s.time > best.time)
			if better then
				best = s
			end
		end
		if best then
			startInvestigation(b, best.player, best.position)
		end
	end
	if b.state == "Hunting" then
		return tickHunt(b, now)
	elseif b.state == "Investigating" then
		tickInvestigation(b, now)
		return nil
	end
	-- Listening and Lost.
	if b.state == "Lost" and now >= b.lostUntil then
		toListening(b, now)
	end
	if pausing(b, now) then
		b.speed = 0 -- the destination survives a listening pause
		return nil
	end
	if b.goal == nil or arrived(b, b.goal :: Vector3) then
		b.goal = if b.state == "Lost" then pickSearch(b) else pickPatrol(b)
	end
	b.speed = if b.agitated then c.PatrolSpeedAgitated else c.PatrolSpeed
	return nil
end

-- Hands the queued cues to the caller.
function Brain.TakeCues(b: Brain): { Cue }
	local cues = b.cues
	b.cues = {}
	return cues
end

return Brain
