--!strict
-- Contract: src/server/ListenerBrain.luau header and Config/Listener. Players are plain tables; time is explicit.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Config = require(ReplicatedStorage.Shared.Config.Listener)
local Noise = require(ReplicatedStorage.Shared.Config.Noise)
local Brain = require(ServerScriptService.Server.ListenerBrain)

local PATROL = {
	{ name = "MainCorridor", position = Vector3.new(0, 0, -50) },
	{ name = "SecurityAntechamber", position = Vector3.new(0, 0, -120) },
	{ name = "PowerRoom", position = Vector3.new(-50, 0, -90) },
}
local NEAR = Vector3.new(10, 0, 0)

return function(t: any)
	local expect = t.expect

	local function newBrain(): any
		return Brain.new(Config, Random.new(7), PATROL)
	end

	-- Already awake and patrolling, no pause due.
	local function awake(): any
		local b = newBrain()
		b.state, b.nextPauseAt = "Listening", math.huge
		return b
	end

	local function event(tier: string, source: string, player: any?, position: Vector3?): any
		return {
			position = position or NEAR,
			tier = tier,
			source = source,
			player = player,
			radius = Noise.Tiers[tier].Radius,
		}
	end

	local function step(b: any, player: any, now: number, tier: string?)
		return Brain.Hear(b, event(tier or "High", "footsteps", player), now)
	end

	local function names(b: any): { [string]: number }
		local seen = {}
		for _, c in Brain.TakeCues(b) do
			seen[c.name] = (seen[c.name] or 0) + 1
		end
		return seen
	end

	-- Ticks every 0.1 s from `from` to `to`; `before(now)` runs before each tick. Returns the first tick time at which
	-- `done(b)` held, or nil.
	local function run(b: any, from: number, to: number, before: ((number) -> ())?, done: ((any) -> boolean)?): number?
		for i = math.round(from * 10), math.round(to * 10) do
			local now = i / 10
			if before then
				before(now)
			end
			Brain.Tick(b, now)
			if done and done(b) then
				return now
			end
		end
		return nil
	end

	local function sprinting(b: any, player: any, untilTime: number): (number) -> ()
		return function(now: number)
			if now <= untilTime and math.round(now * 10) % 2 == 0 then
				step(b, player, now)
			end
		end
	end

	local function hunting(b: any): boolean
		return b.state == "Hunting"
	end

	-- Brain hunting player P with a fresh LKP at NEAR; returns the hunt start time.
	local function huntP(b: any, p: any): number
		return run(b, 0, 10, sprinting(b, p, 10), hunting) :: number
	end

	t.test("dormant ignores Low and Moderate, wakes on High", function()
		local b = newBrain()
		local p = {}
		expect.falsy(step(b, p, 0, "Low"))
		expect.falsy(step(b, p, 0, "Moderate"))
		expect.equal(b.state, "Dormant")
		expect.truthy(step(b, p, 0, "High"))
		expect.equal(b.state, "Listening")
		expect.truthy(b.waking)
		expect.equal(names(b).wake, 1)
	end)

	t.test("Structural is heard at any distance; Low is never heard", function()
		local b = newBrain()
		expect.truthy(Brain.Hear(b, event("Structural", "vault", nil, Vector3.new(1e5, 0, 0)), 0))
		local a = awake()
		expect.falsy(Brain.Hear(a, event("Low", "footsteps", {}, Vector3.new(1, 0, 0)), 0))
		expect.falsy(Brain.Hear(a, event("Low", "landing", {}, Vector3.zero), 0))
	end)

	-- M6: a brain created where its body stands judges hearing from there at once (not from the world origin).
	t.test("a new brain hears from its starting position before its first tick", function()
		local start = Vector3.new(0, -100, 500)
		local placed = Brain.new(Config, Random.new(7), PATROL, start)
		expect.equal(placed.position, start)
		expect.truthy(Brain.Hear(placed, event("High", "footsteps", {}, start + NEAR), 0))
		-- The same noise is out of range for a brain judged from the origin (the old behaviour).
		expect.falsy(Brain.Hear(newBrain(), event("High", "footsteps", {}, start + NEAR), 0))
	end)

	t.test("moving shrinks hearing to 0.7 of the radius", function()
		local b = awake()
		local at = Vector3.new(Noise.Tiers.Moderate.Radius * 0.85, 0, 0)
		b.moving = true
		expect.falsy(Brain.Hear(b, event("Moderate", "footsteps", {}, at), 0))
		b.moving = false
		expect.truthy(Brain.Hear(b, event("Moderate", "footsteps", {}, at), 0))
	end)

	t.test("machinery and terminals never name, warn about or hunt a player", function()
		local b = awake()
		local p = {}
		run(b, 0, 12, function(now)
			Brain.Hear(b, event("Structural", "breaker", p, Vector3.new(-60, 0, -80)), now)
			Brain.Hear(b, event("Moderate", "terminal", p), now)
		end)
		expect.equal(b.focus and b.focus.player, nil)
		local seen = names(b)
		expect.falsy(seen.warning)
		expect.falsy(seen.hunt)
		expect.falsy(b.state == "Hunting")
	end)

	t.test("confirmation warns; hunt waits WarningLead and needs post-warning evidence", function()
		local b = awake()
		local p = {}
		local warnedAt = run(b, 0, 10, sprinting(b, p, 10), function(x)
			return x.warning ~= nil
		end) :: number
		expect.truthy(warnedAt and warnedAt <= 0.3)
		local huntAt = run(b, warnedAt + 0.1, 10, sprinting(b, p, 10), hunting) :: number
		expect.truthy(huntAt)
		expect.truthy(huntAt - warnedAt >= Config.WarningLead)
		expect.truthy(b.lastHuntLead >= Config.WarningLead)
		local seen = names(b)
		expect.equal(seen.warning, 1)
		expect.equal(seen.hunt, 1)
	end)

	-- M7-P2A: the #030 "warned, no hunt within 15 s" run. While evidence keeps arriving the hunt must follow, whatever
	-- the patrol seed, the sampling phase, a bystander or machinery; so such a run means the evidence stopped.
	t.test("a warned player who stays audible is always hunted right after the lead", function()
		for seed = 1, 100 do
			local rng = Random.new(seed)
			local b = Brain.new(Config, Random.new(seed), PATROL)
			b.state, b.nextPauseAt = "Listening", rng:NextNumber(0, 10)
			local p, bystander = {}, {}
			local nextStep, offset = rng:NextNumber(0, Noise.SampleInterval), rng:NextInteger(0, 9)
			local warnedAt: number? = nil
			local huntAt = run(b, 0, 10, function(now)
				while nextStep <= now do
					step(b, p, nextStep)
					nextStep += Noise.SampleInterval
				end
				if warnedAt and (math.round(now * 10) + offset) % 10 == 0 then
					step(b, bystander, now)
					Brain.Hear(b, event("Structural", "vault", nil, Vector3.new(0, 0, -190)), now)
				end
				if b.warning and not warnedAt then
					warnedAt = b.warning.time
				end
			end, hunting)
			expect.truthy(warnedAt and huntAt)
			expect.equal(b.target, p)
			local lead = (huntAt :: number) - (warnedAt :: number)
			expect.truthy(lead >= Config.WarningLead - 1e-6 and lead <= Config.WarningLead + 0.2)
		end
	end)

	t.test("a player who goes quiet after the warning is never hunted", function()
		local b = awake()
		b.position = NEAR -- standing at the noise, so the arrival search runs
		local p = {}
		expect.equal(run(b, 0, 20, sprinting(b, p, 0.2), hunting), nil)
		expect.equal(names(b).warning, 1)
		expect.equal(b.warning, nil)
		expect.falsy(b.state == "Investigating")
	end)

	t.test("an old warning cannot shorten a new hunt's lead", function()
		local b = awake()
		b.position = NEAR
		local p = {}
		run(b, 0, 7, sprinting(b, p, 0.2)) -- warned, quiet, investigation ended
		expect.equal(b.warning, nil)
		local restart = 8
		local huntAt = run(b, restart, 20, sprinting(b, p, 20), hunting) :: number
		expect.truthy(huntAt and huntAt - restart >= Config.WarningLead)
		expect.truthy(b.lastHuntLead >= Config.WarningLead)
	end)

	t.test("a candidate change needs its own warning lead", function()
		local b = awake()
		local a, q = {}, {}
		run(b, 0, 0.4, sprinting(b, a, 0.4)) -- A warned
		expect.truthy(b.warning and b.warning.player == a)
		local switchAt = 2.4 -- A quiet for 2 s, then Q is heard
		local huntAt = run(b, 0.5, 12, function(now)
			if now >= switchAt then
				sprinting(b, q, 12)(now)
			end
		end, hunting) :: number
		expect.equal(b.target, q)
		expect.truthy(huntAt - switchAt >= Config.WarningLead)
	end)

	t.test("waking keeps fresh noise but expired stimuli never start a hunt", function()
		local b = newBrain()
		local p = {}
		step(b, p, 0)
		step(b, p, 0.2) -- quiet from here
		expect.equal(run(b, 0.3, 15, nil, hunting), nil)
		expect.falsy(names(b).warning)

		local c = newBrain()
		local huntAt = run(c, 0, 15, sprinting(c, p, 15), hunting) :: number
		expect.truthy(huntAt and huntAt >= Config.WakeTime + Config.WarningLead)
	end)

	t.test("silence during a hunt loses the target, then the search ends", function()
		local b = awake()
		local p = {}
		local huntAt = huntP(b, p)
		local lastHeard = b.lkpTime
		b.position = Vector3.new(-200, 0, 0) -- far from the LKP: only the evidence timeout applies
		local lostAt = run(b, huntAt + 0.1, huntAt + 20, nil, function(x)
			return x.state == "Lost"
		end) :: number
		expect.truthy(lostAt - lastHeard >= Config.HuntEvidenceTimeout)
		expect.truthy(lostAt - lastHeard < Config.HuntEvidenceTimeout + 0.2)
		local backAt = run(b, lostAt + 0.1, 60, nil, function(x)
			return x.state == "Listening"
		end) :: number
		expect.truthy(math.abs(backAt - lostAt - Config.LostSearch) < 0.15)
	end)

	t.test("reaching a stale last known position loses the target", function()
		local b = awake()
		local p = {}
		local huntAt = huntP(b, p)
		b.position = b.lkp
		b.cooldownUntil = math.huge
		local lostAt = run(b, huntAt + 0.1, huntAt + 10, nil, function(x)
			return x.state == "Lost"
		end) :: number
		expect.truthy(lostAt - b.lkpTime >= Config.StaleLKP)
		expect.truthy(lostAt - b.lkpTime < Config.StaleLKP + 0.2)
	end)

	t.test("machinery during a hunt never updates the last known position", function()
		local b = awake()
		local p = {}
		huntP(b, p)
		local lkp, lkpTime = b.lkp, b.lkpTime
		Brain.Hear(b, event("Structural", "breaker", p, Vector3.new(-60, 0, -80)), 10.05)
		Brain.Hear(b, event("Moderate", "terminal", p, Vector3.new(5, 0, 5)), 10.05)
		expect.equal(b.lkp, lkp)
		expect.equal(b.lkpTime, lkpTime)
	end)

	t.test("retarget needs the lock, a quiet target and a confirmed newcomer", function()
		local b = awake()
		local p, q = {}, {}
		local huntAt = huntP(b, p)
		b.position = Vector3.new(-30, 0, 0) -- in hearing range, away from the LKP (no arrival, no attack)
		names(b)
		-- Both loud: no switch.
		run(b, huntAt + 0.1, huntAt + 3, function(now)
			sprinting(b, p, math.huge)(now)
			sprinting(b, q, math.huge)(now)
		end)
		expect.equal(b.target, p)
		-- P goes quiet, Q stays loud: switch once P is stale, with a cue.
		local switchAt = run(b, huntAt + 3.1, huntAt + 6, sprinting(b, q, math.huge), function(x)
			return x.target == q
		end) :: number
		expect.truthy(switchAt)
		expect.equal(names(b).retarget, 1)
		expect.truthy(switchAt - b.lastSwitchAt < 1e-6)
		-- And not again within the lock.
		expect.equal(
			run(b, switchAt + 0.1, switchAt + Config.TargetSwitchLock - 0.1, sprinting(b, p, math.huge), function(x)
				return x.target ~= q
			end),
			nil
		)
	end)

	-- Hunting p, then p goes quiet while q (in attack reach) stays loud. Returns the time of the switch to q.
	local function switchTo(b: any, q: any, from: number): number
		return run(b, from, from + 6, sprinting(b, q, math.huge), function(x)
			return x.target == q
		end) :: number
	end

	-- Ticks with `loud` sprinting; returns the first telegraph and strike (time, target) seen.
	local function firstAttack(b: any, loud: any, from: number, to: number): (any, any)
		local telegraph, strike = nil, nil
		local feed = sprinting(b, loud, math.huge)
		for i = math.round(from * 10), math.round(to * 10) do
			local now = i / 10
			feed(now)
			local resolved = Brain.Tick(b, now)
			for _, c in Brain.TakeCues(b) do
				if c.name == "telegraph" then
					telegraph = telegraph or { time = now, target = c.player }
				end
				expect.falsy(c.name == "retarget" or c.name == "lost") -- the warning is not restarted
			end
			expect.equal(b.state, "Hunting")
			if resolved and not strike then
				strike = { time = now, target = resolved.target }
			end
		end
		return telegraph, strike
	end

	t.test("a retargeted player is pursued at once but attacked only after a full warning lead", function()
		local b = awake()
		local p, q = {}, {}
		local huntAt = huntP(b, p)
		b.position = NEAR + Vector3.new(5, 0, 0) -- inside AttackTrigger, outside ArriveDistance
		b.cooldownUntil = math.huge -- no attack on p while setting up
		local switchAt = switchTo(b, q, huntAt + 0.1)
		b.cooldownUntil = 0
		names(b)
		expect.equal(b.speed, Config.HuntSpeed)
		expect.truthy(b.goal)
		local telegraph, strike = firstAttack(b, q, switchAt + 0.1, switchAt + 8)
		expect.equal(telegraph.target, q)
		expect.truthy(telegraph.time - switchAt >= Config.WarningLead - 1e-6)
		expect.truthy(telegraph.time - switchAt < Config.WarningLead + 0.2)
		expect.equal(strike.target, q)
		expect.truthy(strike.time - telegraph.time >= Config.AttackWindup - 1e-6)
	end)

	t.test("retargeting cancels the old attack, and switching back does not restart the lead", function()
		local b = awake()
		local p, q = {}, {}
		local huntAt = huntP(b, p)
		b.position = NEAR + Vector3.new(5, 0, 0)
		local heardP = b.lkpTime
		b.cooldownUntil = heardP + 1.2 -- the windup on p is still running when p counts as quiet
		local switchAt = run(b, huntAt + 0.1, huntAt + 6, sprinting(b, q, math.huge), function(x)
			expect.truthy(x.attack == nil or x.attack.target == x.target)
			return x.target == q
		end) :: number
		expect.equal(b.attack, nil)
		expect.truthy(names(b).telegraph) -- there was a windup on p to cancel
		expect.equal(Brain.Tick(b, switchAt + 0.05), nil)
		local backAt = switchTo(b, p, switchAt + 0.1)
		-- p was warned before this hunt began: a new attack starts on the switch itself, with its full windup.
		expect.equal(b.attack.target, p)
		expect.equal(b.attack.startedAt, backAt)
		expect.equal(b.attack.strikeAt, backAt + Config.AttackWindup)
	end)

	-- Hunting p, body in attack reach, no attack possible yet. Returns hunt start.
	local function huntInReach(b: any, p: any): number
		local huntAt = huntP(b, p)
		b.position = NEAR + Vector3.new(5, 0, 0)
		b.cooldownUntil = math.huge
		names(b)
		return huntAt
	end

	t.test("the investigation warning covers the first target; each newcomer gets a full lead", function()
		local b = awake()
		local p, q, r = {}, {}, {}
		local huntAt = huntInReach(b, p)
		expect.truthy(b.warned[p] <= huntAt + 1e-6)
		local qAt = switchTo(b, q, huntAt + 0.1)
		expect.truthy(math.abs(b.warned[q] - qAt - Config.WarningLead) < 1e-6)
		local rAt = switchTo(b, r, qAt + 0.1)
		expect.truthy(math.abs(b.warned[r] - rAt - Config.WarningLead) < 1e-6)
		expect.equal(names(b).retarget, 2)
	end)

	t.test("reacquiring cues again but keeps the original protection end", function()
		local b = awake()
		local p, q = {}, {}
		local huntAt = huntInReach(b, p)
		local qAt = switchTo(b, q, huntAt + 0.1)
		local pAt = switchTo(b, p, qAt + 0.1)
		local againAt = switchTo(b, q, pAt + 0.1)
		expect.equal(names(b).retarget, 3)
		expect.truthy(math.abs(b.warned[q] - qAt - Config.WarningLead) < 1e-6)
		expect.truthy(againAt > b.warned[q]) -- the lead has run out: q can be attacked at once
		b.cooldownUntil = 0
		Brain.Tick(b, againAt + 0.1)
		expect.truthy(b.attack and b.attack.target == q)
	end)

	t.test("alternating targets cannot hold off attacks, and nobody is attacked inside their lead", function()
		-- Worst case from one retarget: a newcomer's lead, then a cooldown and a windup the switch cancelled.
		local maxGap = Config.WarningLead + Config.AttackCooldown + Config.AttackWindup + 1
		for _, slot in { 18, 20, 22, 25 } do -- tenths of a second each player stays loud
			local b = awake()
			local p, q = {}, {}
			local huntAt = huntInReach(b, p)
			b.cooldownUntil = 0
			local acquired = { [p] = huntAt - Config.WarningLead }
			local strikes, lastStrike, retargets = 0, huntAt, 0
			for i = 1, 600 do
				local now = huntAt + i / 10
				sprinting(b, if math.floor(i / slot) % 2 == 0 then p else q, math.huge)(now)
				local strike = Brain.Tick(b, now)
				for _, c in Brain.TakeCues(b) do
					if c.name == "retarget" then
						retargets += 1
						acquired[c.player] = acquired[c.player] or now
					elseif c.name == "telegraph" then
						expect.truthy(now - acquired[c.player] >= Config.WarningLead - 1e-6)
					end
				end
				expect.equal(b.state, "Hunting")
				if strike then
					expect.equal(strike.target, b.target)
					expect.truthy(now - lastStrike <= maxGap)
					strikes, lastStrike = strikes + 1, now
				end
			end
			expect.truthy(retargets >= 10)
			expect.truthy(strikes >= 10)
			expect.truthy(huntAt + 60 - lastStrike <= maxGap)
		end
	end)

	t.test("a dropped bystander needs a fresh lead; the attack on the target carries on", function()
		local b = awake()
		local p, q = {}, {}
		local huntAt = huntInReach(b, p)
		local qAt = switchTo(b, q, huntAt + 0.1)
		local pAt = switchTo(b, p, qAt + 0.1)
		b.cooldownUntil = 0
		Brain.Tick(b, pAt + 0.05)
		local attack = b.attack
		expect.truthy(attack and attack.target == p)
		Brain.Drop(b, q, pAt + 0.1) -- died, replaced, left or reached the safe zone
		expect.equal(b.warned[q], nil)
		expect.equal(b.attack, attack)
		b.cooldownUntil = math.huge
		b.attack = nil
		local againAt = switchTo(b, q, pAt + 2)
		expect.truthy(math.abs(b.warned[q] - againAt - Config.WarningLead) < 1e-6)
	end)

	t.test("warning records end with the hunt, so a new hunt starts clean", function()
		local b = awake()
		local p, q = {}, {}
		local huntAt = huntInReach(b, p)
		local qAt = switchTo(b, q, huntAt + 0.1)
		Brain.Unreachable(b, qAt + 0.1)
		expect.equal(next(b.warned), nil)
		b.position = Vector3.zero
		local againAt = run(b, qAt + 5, qAt + 20, sprinting(b, p, math.huge), hunting) :: number
		b.position = NEAR + Vector3.new(5, 0, 0)
		b.cooldownUntil = math.huge
		expect.equal(b.warned[q], nil)
		local newQ = switchTo(b, q, againAt + 0.1)
		expect.truthy(math.abs(b.warned[q] - newQ - Config.WarningLead) < 1e-6)
		Brain.TargetDown(b, q, newQ + 0.1)
		expect.equal(next(b.warned), nil)
	end)

	t.test("attack telegraphs, strikes after the windup, then cools down", function()
		local b = awake()
		local p = {}
		local huntAt = huntP(b, p)
		b.position = b.lkp + Vector3.new(3, 0, 0)
		names(b)
		local strikes = {}
		for i = 1, 60 do
			local now = huntAt + i / 10
			if i % 2 == 0 then
				Brain.Hear(b, event("High", "footsteps", p, b.position + Vector3.new(-3, 0, 0)), now)
			end
			local strike = Brain.Tick(b, now)
			if strike then
				table.insert(strikes, { time = now, attack = strike })
			end
		end
		expect.truthy(#strikes >= 2)
		local first = strikes[1].attack
		expect.equal(first.target, p)
		expect.truthy(strikes[1].time - first.startedAt >= Config.AttackWindup - 1e-6)
		expect.truthy(strikes[2].time - strikes[1].time >= Config.AttackCooldown)
		expect.truthy(first.facing:Dot(Vector3.new(-1, 0, 0)) > 0.99)
		expect.truthy(names(b).telegraph >= 1)
	end)

	t.test("dropping the target cancels a pending attack", function()
		local b = awake()
		local p = {}
		local huntAt = huntP(b, p)
		b.position = b.lkp
		Brain.Tick(b, huntAt + 0.1)
		expect.truthy(b.attack)
		Brain.Drop(b, p, huntAt + 0.2)
		expect.equal(b.attack, nil)
		expect.equal(b.state, "Lost")
		expect.equal(Brain.Tick(b, huntAt + 1), nil)
	end)

	t.test("a kill pauses for PostKillPause, then patrols", function()
		local b = awake()
		local p = {}
		local huntAt = huntP(b, p)
		Brain.TargetDown(b, p, huntAt)
		expect.equal(b.state, "Listening")
		run(b, huntAt + 0.1, huntAt + Config.PostKillPause - 0.1, nil, function(x)
			expect.equal(x.goal, nil)
			return false
		end)
		Brain.Tick(b, huntAt + Config.PostKillPause + 0.1)
		expect.truthy(b.goal)
	end)

	t.test("repeated vault noise does not reset the investigation and escalates once", function()
		local b = awake()
		local vault = Vector3.new(0, 0, -170)
		Brain.Hear(b, event("Structural", "vault", nil, vault), 0)
		expect.truthy(b.agitated)
		local id = b.focus.id
		b.position = vault
		Brain.Tick(b, 0.1)
		local arrivedAt = b.arrivedAt
		Brain.Hear(b, event("Structural", "vault", nil, vault), 4.4)
		expect.equal(b.focus.id, id)
		expect.equal(b.arrivedAt, arrivedAt)
		run(b, 0.2, 6)
		expect.equal(b.state, "Listening")
	end)

	t.test("Structural never blocks a player's confirmation", function()
		local b = awake()
		local p = {}
		local huntAt = run(b, 0, 12, function(now)
			Brain.Hear(b, event("Structural", "vault", nil, Vector3.new(0, 0, -170)), now)
			sprinting(b, p, 12)(now)
		end, hunting)
		expect.truthy(huntAt)
		expect.equal(b.target, p)
	end)

	t.test("contact senses a silent player that hearing cannot", function()
		local b = awake()
		local p = {}
		expect.falsy(Brain.Hear(b, event("Low", "footsteps", p, Vector3.new(2, 0, 0)), 0))
		expect.equal(b.focus, nil)
		local huntAt = run(b, 0, 10, function(now)
			Brain.Contact(b, p, Vector3.new(2, 0, 0), now)
		end, hunting) :: number
		expect.truthy(huntAt and huntAt >= Config.WarningLead)
	end)

	t.test("listening pauses keep the patrol destination until it is reached", function()
		local b = awake()
		b.nextPauseAt = 1
		Brain.Tick(b, 0)
		local goal = b.goal :: Vector3
		expect.truthy(goal)
		-- Walk the body toward the goal only while the brain asks for speed; the leg outlasts several pauses.
		local pauses, wasPaused = 0, false
		local reachedAt = run(b, 0.1, 120, function()
			if b.speed > 0 and b.goal then
				local offset = (b.goal :: Vector3) - b.position
				b.position += offset.Unit * math.min(offset.Magnitude, b.speed * 0.02)
			end
		end, function(x)
			if x.paused and not wasPaused then
				pauses += 1
			end
			wasPaused = x.paused
			if x.paused then
				expect.equal(x.speed, 0)
				expect.equal(x.goal, goal)
			end
			return x.goal ~= goal
		end)
		expect.truthy(reachedAt)
		expect.truthy(pauses >= 2)
		expect.truthy((goal - b.position).Magnitude <= Config.ArriveDistance + 0.2)
	end)

	t.test("a stimulus or an unreachable report replaces the patrol destination", function()
		local b = awake()
		Brain.Tick(b, 0)
		local goal = b.goal
		Brain.Unreachable(b, 0.1)
		Brain.Tick(b, 0.2)
		expect.truthy(b.goal and b.goal ~= goal)
		Brain.Hear(b, event("Moderate", "terminal", nil), 0.3)
		Brain.Tick(b, 0.4)
		expect.equal(b.goal, NEAR)
	end)

	t.test("unreachable investigation goal listens from where it stands", function()
		local b = awake()
		Brain.Hear(b, event("Moderate", "terminal", nil), 0)
		Brain.Unreachable(b, 0.1)
		expect.equal(b.arrivedAt, 0.1)
		run(b, 0.2, 5.2)
		expect.equal(b.state, "Listening")
	end)
end
