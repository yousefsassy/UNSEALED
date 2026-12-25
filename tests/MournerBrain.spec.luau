--!strict
-- Contract: src/server/MournerBrain.luau header and docs/m8_c1a/ACCEPTANCE_NOTES_088B.md. Players are plain tables; time
-- is explicit; the body is a point that walks straight to the goal.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Config = require(ReplicatedStorage.Shared.Config.Mourner)
local Brain = require(ServerScriptService.Server.MournerBrain)

local V = Vector3.new
local TICK = 0.1

local ERRANDS = {
	{ name = "gate", stops = { { position = V(0, 0, 60), facing = V(0, 0, 1) } } },
	{ name = "cabinet", stops = { { position = V(-60, 0, 0), facing = V(0, 0, -1) } } },
	{ name = "step", stops = { { position = V(20, 0, 0), facing = V(1, 0, 0) } } },
}
local PLACES = { V(5, 0, 5), V(-8, 0, 10), V(12, 0, -4), V(200, 0, 0) }

return function(t: any)
	local expect = t.expect
	local alice, bob = { name = "alice" }, { name = "bob" }

	local function fresh(seed: number?): any
		local b = Brain.new(Config, Random.new(seed or 1), ERRANDS, PLACES, V(0, 0, 0))
		b.last = 0
		return b
	end

	-- Runs from `from` for `seconds`. each(now, b) before every tick; stops when it returns true. Collects cues and strikes.
	local function run(b: any, from: number, seconds: number, each: ((number, any) -> boolean?)?): (number, any)
		local got = { cues = {}, strikes = {}, states = { b.state } }
		local now = from
		while now < from + seconds do
			now += TICK
			if each and each(now, b) then
				break
			end
			local strike = Brain.Tick(b, now)
			if strike then
				table.insert(got.strikes, { at = now, target = strike.target, cue = strike.cue })
			end
			for _, cue in Brain.TakeCues(b) do
				table.insert(got.cues, { at = now, kind = cue.kind, player = cue.player, entry = cue.entry })
			end
			if b.state ~= got.states[#got.states] then
				table.insert(got.states, b.state)
			end
			if b.goal and b.speed > 0 then
				local offset = b.goal - b.position
				local step = math.min(offset.Magnitude, b.speed * TICK)
				if step > 0 then
					b.position += offset.Unit * step
					b.facing = offset.Unit
				end
			end
		end
		return now, got
	end

	local function first(got: any, kind: string, player: any?): any?
		for _, cue in got.cues do
			if cue.kind == kind and (player == nil or cue.player == player) then
				return cue
			end
		end
		return nil
	end

	-- In view all the time, at a fixed place; answers every cue `delay` after it was sent (nil: never).
	local function standing(player: any, at: Vector3, delay: number?, rate: number?): (number, any) -> boolean?
		local answered = {}
		return function(now, b)
			Brain.See(b, player, at, rate or 1, now)
			for id, entry in b.warnings.open do
				if delay and entry.player == player and not answered[id] and now - entry.sentAt >= delay then
					answered[id] = true
					Brain.Answer(b, player, id, now)
				end
			end
			return nil
		end
	end

	t.test("an evening without players: every errand, never the same twice running, humming", function()
		local b = fresh()
		local seen, order, silent = {}, {}, 0
		run(b, 0, 600, function(_, brain)
			local errand = brain.errand and brain.errand.name
			if errand and errand ~= order[#order] then
				table.insert(order, errand)
				seen[errand] = true
			end
			silent += if brain.hums then 0 else 1
			return nil
		end)
		expect.truthy(seen.gate and seen.cabinet and seen.step)
		expect.truthy(#order > 8)
		expect.truthy(silent > 0) -- she listens for him at the gate
		expect.truthy(b.state == "Routine" or b.state == "Return")
	end)

	t.test("the order differs between expeditions and repeats with the seed", function()
		local function order(seed: number): string
			local b, names = fresh(seed), {}
			run(b, 0, 400, function(_, brain)
				local errand = brain.errand and brain.errand.name
				if errand and errand ~= names[#names] then
					table.insert(names, errand)
				end
				return nil
			end)
			return table.concat(names, ",")
		end
		expect.equal(order(5), order(5))
		local different = false
		for seed = 6, 12 do
			different = different or order(seed) ~= order(5)
		end
		expect.truthy(different)
	end)

	t.test("noticing somebody: she stops, falls silent and warns that player alone", function()
		local b = fresh()
		local _, got = run(b, 0, 0.6, standing(alice, V(10, 0, 0), 0.1, 1))
		expect.equal(b.state, "Alerted")
		expect.falsy(b.hums)
		expect.truthy(first(got, "Warning", alice))
		expect.falsy(first(got, "Warning", bob))
	end)

	t.test("a glimpse leads to nothing: she turns back to her evening", function()
		local b = fresh()
		run(b, 0, 0.6, standing(alice, V(10, 0, 0), 0.1, 1))
		local _, got = run(b, 0.6, 3)
		expect.truthy(b.state == "Return" or b.state == "Routine")
		expect.truthy(b.hums)
		expect.truthy(first(got, "Clear", alice))
		expect.equal(#got.strikes, 0)
	end)

	t.test("no strike before the victim's answered warning and windup have run their full lead", function()
		for _, delay in { 0.1, 0.3, 0.6, 0.9 } do
			local b = fresh()
			local _, got = run(b, 0, 20, standing(alice, V(3, 0, 0), delay, 2))
			local warning, windup = first(got, "Warning", alice), first(got, "Windup", alice)
			expect.truthy(warning and windup and got.strikes[1])
			local entry, blow = warning.entry, got.strikes[1]
			expect.truthy(windup.at - entry.answeredAt >= Config.Cues.Warning.Lead - 1e-6)
			expect.truthy(blow.at - blow.cue.answeredAt >= Config.Cues.Windup.Lead - 1e-6)
			expect.truthy(blow.at - blow.cue.sentAt >= Config.Cues.Windup.Least - 1e-6)
		end
	end)

	t.test("silence buys one second, not immunity, and the strike is marked unconfirmed", function()
		local b = fresh()
		local _, got = run(b, 0, 20, standing(alice, V(3, 0, 0), nil, 2))
		local warning, blow = first(got, "Warning", alice), got.strikes[1]
		expect.truthy(blow)
		expect.equal(warning.entry.answeredAt, nil)
		expect.equal(blow.cue.answeredAt, nil)
		expect.truthy(blow.at - warning.at <= 4 + 1.8 + 3 * TICK)
	end)

	t.test("a new target gets a new warning with its own full lead; nothing carries over", function()
		local b = fresh()
		local seeAlice, seeBob = standing(alice, V(300, 0, 0), 0.2, 2), nil :: any
		run(b, 0, 5, seeAlice) -- long enough for alice's lead to have passed
		expect.equal(b.target, alice)
		seeBob = standing(bob, b.position + V(15, 0, 0), 0.2, 2)
		local _, got = run(b, 5, 15, function(now, brain)
			seeAlice(now, brain)
			seeBob(now, brain)
			return nil
		end)
		local warning = first(got, "Warning", bob)
		expect.truthy(warning)
		expect.equal(got.strikes[1].target, bob)
		expect.truthy(got.strikes[1].at - warning.entry.answeredAt >= Config.Cues.Warning.Lead)
	end)

	t.test("a missing answer during a change of target still leaves the new target the whole fallback", function()
		local b = fresh()
		local seeAlice = standing(alice, V(300, 0, 0), 0.2, 2)
		run(b, 0, 5, seeAlice)
		local seeBob = standing(bob, b.position + V(15, 0, 0), nil, 2)
		local _, got = run(b, 5, 15, function(now, brain)
			seeAlice(now, brain)
			seeBob(now, brain)
			return nil
		end)
		local warning = first(got, "Warning", bob)
		expect.truthy(got.strikes[1].at - warning.at >= Config.Cues.Warning.Wait + Config.Cues.Warning.Lead)
		expect.equal(warning.entry.answeredAt, nil)
	end)

	t.test("once she winds up the target is fixed, however close somebody else comes", function()
		local b = fresh()
		local seeAlice, seeBob = standing(alice, V(3, 0, 0), 0.1, 2), standing(bob, V(1, 0, 0), 0.1, 5)
		local _, got = run(b, 0, 20, function(now, brain)
			seeAlice(now, brain)
			if brain.attack then
				seeBob(now, brain)
				expect.equal(brain.attack.target, alice)
			end
			return nil
		end)
		expect.equal(got.strikes[1].target, alice)
	end)

	t.test("she hunts to the last place she saw, not to where the player went", function()
		local b = fresh()
		run(b, 0, 2, standing(alice, V(25, 0, 0), 0.1, 2))
		expect.equal(b.state, "Hunt")
		run(b, 2, 10, function(_, brain)
			if brain.goal and brain.state == "Hunt" then
				expect.truthy((brain.goal - V(25, 0, 0)).Magnitude < 1e-3)
			end
			return nil
		end)
		expect.truthy(b.state ~= "Hunt")
	end)

	t.test("out of sight she looks the way they were going, and still goes to where she last saw them", function()
		local b = fresh()
		run(b, 0, 2, standing(alice, V(20, 0, 0), 0.1, 2))
		for i = 1, 5 do -- past her, towards +Z
			Brain.See(b, alice, V(20, 0, i * 2), 1, 2 + i * TICK)
			Brain.Tick(b, 2 + i * TICK)
			expect.truthy((b.look - V(20, 0, i * 2)).Magnitude < 1e-3) -- in sight: at them
		end
		Brain.Tick(b, 2.7)
		expect.equal(b.state, "Hunt")
		expect.truthy((b.look - V(20, 0, 10 + Config.LookAhead)).Magnitude < 1e-3)
		expect.truthy((b.goal - V(20, 0, 10)).Magnitude < 1e-3)
	end)

	t.test("she gets faster in sight and slower once you are gone", function()
		local b = fresh()
		run(b, 0, 9, standing(alice, V(400, 0, 0), 0.1, 2))
		local fast = b.speed
		expect.truthy(fast > Config.Speed.Hunt and fast <= Config.Speed.HuntMost)
		run(b, 9, Config.LoseAfter - 0.2)
		expect.truthy(b.speed >= fast - 1e-6) -- a corner alone does not reset her
		run(b, 9 + Config.LoseAfter - 0.2, 2)
		expect.truthy(b.speed < fast)
	end)

	t.test("a light makes her curious, never certain; the same place again and she comes close", function()
		local b = fresh()
		local at = V(40, 0, 0)
		Brain.Light(b, at, 0.1)
		expect.equal(b.state, "Alerted")
		local _, got = run(b, 0.1, 25, function(now, brain)
			if brain.state == "Approach" and brain.goal then
				Brain.Light(brain, at, now)
			end
			return brain.state == "Return"
		end)
		expect.equal(#got.cues, 0) -- nobody is warned by a light
		expect.truthy((b.position - at).Magnitude > Config.LightDistance - 2)
		Brain.Light(b, at, 30)
		run(b, 30, 25, function(_, brain)
			return brain.state == "Return"
		end)
		expect.truthy((b.position - at).Magnitude <= Config.ArriveDistance + 1)
	end)

	t.test("she knows a closet only through the person she saw enter it", function()
		local b = fresh()
		run(b, 0, 2, standing(alice, V(20, 0, 0), 0.1, 2))
		Brain.Entered(b, alice, "hall", 2)
		expect.equal(b.state, "Closet")
		expect.equal(b.closet, "hall")
		Brain.ClosetDone(b, 5)
		expect.equal(b.hiding[alice], nil)
		expect.equal(b.closet, nil)
		expect.equal(b.state, "Search")
	end)

	t.test("vanishing without a watched entry leaves no closet in her mind", function()
		local b = fresh()
		run(b, 0, 2, standing(alice, V(20, 0, 0), 0.1, 2))
		run(b, 2, 40)
		expect.equal(next(b.hiding), nil)
		expect.equal(b.closet, nil)
	end)

	t.test("a body she sees is stronger than a closet", function()
		local b = fresh()
		run(b, 0, 2, standing(alice, V(20, 0, 0), 0.1, 2))
		Brain.Entered(b, alice, "hall", 2)
		local _, got = run(b, 2, 2, standing(bob, V(25, 0, 0), 0.1, 2))
		expect.equal(b.state, "Hunt")
		expect.equal(b.target, bob)
		expect.truthy(first(got, "Warning", bob))
	end)

	t.test("somebody else in and out of a closet before her eyes saves nobody she hunts", function()
		local b = fresh()
		local hunted = standing(alice, V(5, 0, 0), 0.1, 2)
		local _, got = run(b, 0, 8, function(now, brain)
			hunted(now, brain)
			local part = now % 1.4
			if now > 1 and (part < 0.6 or part > 1) then
				Brain.See(brain, bob, V(12, 0, 4), 2, now)
				if part > 0.3 and part < 0.6 and not brain.hiding[bob] then
					Brain.Entered(brain, bob, "hall", now)
				elseif part > 1 and brain.hiding[bob] then
					Brain.Left(brain, bob, true, now)
				end
			end
			return nil
		end)
		expect.equal(first(got, "Warning", bob), nil)
		expect.equal(got.strikes[1] and got.strikes[1].target, alice)
	end)

	t.test("who hid before her eyes meanwhile is next once she has lost the one she is after", function()
		for _, out in { false, true } do
			local b = fresh()
			local hunted, hider = standing(alice, V(20, 0, 0), 0.1, 2), standing(bob, V(20, 0, 6), 0.1, 2)
			run(b, 0, 2, hunted)
			run(b, 2, 0.5, function(now, brain)
				hunted(now, brain)
				return hider(now, brain)
			end)
			Brain.Entered(b, bob, "hall", 2.5)
			expect.equal(b.target, alice)
			if out then
				Brain.Left(b, bob, true, 3) -- she sees him come out again
			end
			local _, got = run(b, 3, 15, function(_, brain)
				return brain.state ~= "Hunt"
			end)
			expect.equal(b.state, if out then "Search" else "Closet")
			expect.equal(first(got, "Warning", bob) ~= nil, not out)
		end
	end)

	t.test("leaving the closet in her sight goes on with the same hunt and no second warning", function()
		local b = fresh()
		run(b, 0, 2, standing(alice, V(20, 0, 0), 0.1, 2))
		local warning = b.warning
		Brain.Entered(b, alice, "hall", 2)
		Brain.Left(b, alice, true, 4)
		expect.equal(b.state, "Hunt")
		expect.equal(b.warning, warning)
	end)

	t.test("in a safe place: she watches from outside, then goes", function()
		local b = fresh()
		run(b, 0, 2, standing(alice, V(20, 0, 0), 0.1, 2))
		Brain.Safe(b, alice, V(20, 0, 0), 2)
		expect.equal(b.state, "Watch")
		local _, got = run(b, 2, Config.SafeWatch + 1)
		expect.truthy(b.state == "Return" or b.state == "Routine")
		expect.equal(#got.strikes, 0)
	end)

	t.test("watching a safe place she still sees somebody else", function()
		local b = fresh()
		run(b, 0, 2, standing(alice, V(20, 0, 0), 0.1, 2))
		Brain.Safe(b, alice, V(20, 0, 0), 2)
		local _, got = run(b, 2, 2, standing(bob, V(10, 0, 5), 0.1, 2))
		expect.equal(b.target, bob)
		expect.truthy(first(got, "Warning", bob))
	end)

	t.test("dead or gone: nothing about them stays, in any state", function()
		for _, seconds in { 0.6, 2, 5 } do
			local b = fresh()
			run(b, 0, seconds, standing(alice, V(3, 0, 0), 0.1, 1))
			Brain.Drop(b, alice, seconds)
			expect.equal(b.people[alice], nil)
			expect.equal(b.target, nil)
			expect.equal(b.attack, nil)
			expect.equal(b.warning, nil)
			expect.equal(next(b.warnings.open), nil)
			local _, got = run(b, seconds, 10)
			expect.equal(#got.strikes, 0)
		end
	end)

	t.test("a search ends by itself and visits only places near the last sight", function()
		local b = fresh()
		run(b, 0, 2, standing(alice, V(10, 0, 0), 0.1, 2))
		local far = false
		run(b, 2, Config.HuntMemory + Config.SearchTime + 2, function(_, brain)
			if brain.state == "Search" and brain.goal and brain.goal.X > 100 then
				far = true
			end
			return nil
		end)
		expect.falsy(far)
		expect.truthy(b.state == "Return" or b.state == "Routine")
	end)

	t.test("out of her reach: one warning, one long look, no windup, then left alone until they come away", function()
		local b = fresh()
		local at = V(12, 9, 0)
		local see = standing(alice, at, 0.1, 2)
		local function each(now: number, brain: any)
			Brain.See(brain, alice, at, 2, now)
			see(now, brain)
			if brain.state == "Hunt" and brain.goal then
				Brain.Unreachable(brain, now)
			end
			return nil
		end
		local now, got = run(b, 0, 40, each)
		local warnings = 0
		for _, cue in got.cues do
			warnings += if cue.kind == "Warning" then 1 else 0
		end
		expect.equal(warnings, 1)
		expect.equal(first(got, "Windup"), nil)
		local held = first(got, "Clear").at - first(got, "Warning").at
		expect.truthy(held > Config.BelowTime and held < Config.BelowTime + 3)
		expect.truthy(b.state == "Return" or b.state == "Routine")
		at = V(12, 5, 0)
		see = standing(alice, at, 0.1, 2)
		local _, after = run(b, now, 5, each)
		expect.truthy(first(after, "Warning", alice)) -- a step down is enough: a new hunt with its own warning
	end)

	t.test("whoever she can get to matters more than somebody out of reach", function()
		local b = fresh()
		local up, there = standing(alice, V(10, 9, 0), 0.1, 2), standing(bob, V(40, 0, 0), 0.1, 2)
		local _, got = run(b, 0, 5, function(now, brain)
			up(now, brain)
			if now > 2 then
				there(now, brain)
			end
			if brain.target == alice and brain.goal then
				Brain.Unreachable(brain, now)
			end
			return nil
		end)
		expect.equal(b.target, bob)
		expect.truthy(first(got, "Warning", bob))
	end)

	-- Alice runs round something, always opposite; three quarters of the time it hides her. The Mourner runs after her.
	-- 8: long enough hidden for her to come where she last saw Alice. 25.5 (160 studs round, seen at the same four places
	-- every time): she never gets there in time.
	local function rounds(b: any, seconds: number, hidden: boolean?, radius: number?): number
		local waits, waiting, angle = 0, false, 0
		local r = radius or 8
		run(b, 0, seconds, function(now, brain)
			local waitsNow = brain.waitUntil ~= nil
			waits += if waitsNow and not waiting then 1 else 0
			waiting = waitsNow
			if not waiting then
				angle += 2 / r
				brain.position = V(math.cos(angle) * r, 0, math.sin(angle) * r)
			end
			if brain.state ~= "Search" and not (waiting and hidden) and math.floor(now * 2) % 4 == 0 then
				Brain.See(brain, alice, V(-math.cos(angle) * r, 0, -math.sin(angle) * r), 5, now)
			end
			return nil
		end)
		return waits
	end

	t.test("through a short search she keeps most of her speed; with the experiment off none", function()
		for _, fades in { true, false } do
			local config: any = table.clone(Config)
			config.FadeSpeed = fades
			local b = Brain.new(config, Random.new(1), ERRANDS, PLACES, V(0, 0, 0)) :: any
			b.last = 0
			run(b, 0, 8, function(now, brain)
				Brain.See(brain, alice, brain.position + V(0, 0, -10), 5, now)
				return nil
			end)
			local fast = b.speed
			expect.truthy(fast > Config.Speed.Hunt + 2)
			run(b, 8, 3) -- gone round a corner: lost, and she looks for her
			expect.equal(b.state, "Search")
			run(b, 11, 0.5, function(now, brain)
				Brain.See(brain, alice, brain.position + V(0, 0, -10), 5, now)
				return nil
			end)
			expect.equal(b.state, "Hunt")
			expect.equal(b.speed > Config.Speed.Hunt + 1, fades)
			expect.truthy(b.speed < fast)
		end
	end)

	t.test("after two rounds before her eyes she waits where she last saw them, once in a hunt", function()
		local b = fresh()
		local waits = rounds(b, 30)
		expect.equal(waits, 1)
		expect.equal(b.guesses.right, 1)
		expect.equal(b.state, "Hunt")
		expect.equal(rounds(fresh(), 40, false, 25.5), 1)
		local other = fresh()
		local again = rounds(other, 11 + Config.CircleWait, true) -- they do not come
		expect.equal(again, 1)
		expect.equal(other.guesses.wrong, 1)
		expect.equal(other.warning, nil)
		expect.truthy(other.state ~= "Hunt")
	end)

	t.test("she does not wait for somebody who runs round her at arm's length", function()
		local b = fresh()
		local waits = 0
		run(b, 0, 20, function(now, brain)
			brain.position = V(0, 0, 0)
			local at = V(math.sin(now * 3) * 6, 0, math.cos(now * 3) * 6)
			if math.floor(now * 3 / math.pi) % 2 == 0 then -- half of the way behind her
				Brain.See(brain, alice, at, 5, now)
			end
			waits += if brain.waitUntil then 1 else 0
			return nil
		end)
		expect.truthy(b.rounds >= Config.Circles)
		expect.equal(waits, 0)
	end)

	t.test("dodging to and fro before her is no round", function()
		local b = fresh()
		run(b, 0, 20, function(now, brain)
			brain.position = V(0, 0, -20)
			Brain.See(brain, alice, V(math.sin(now * 2) * 10, 0, 0), 5, now)
			return nil
		end)
		expect.equal(b.state, "Hunt")
		expect.equal(b.rounds, 0)
	end)

	t.test("beside a safe room she never waits, and never with the experiment off", function()
		local b = fresh()
		b.atSafe = true
		expect.equal(rounds(b, 20), 0)
		local off: any = table.clone(Config)
		off.Circles = 0
		local plain = Brain.new(off, Random.new(1), ERRANDS, PLACES, V(0, 0, 0)) :: any
		plain.last = 0
		expect.equal(rounds(plain, 20), 0)
	end)

	-- C1a.5: what she notices about her house. The hand is the service's; here it is always free.
	local ROOM = PLACES[2]
	local DOOR: any = { kind = "door", position = V(10, 0, 0), look = V(14, 0, 0), places = { PLACES[1], PLACES[2] } }
	local PHOTOGRAPH: any = { kind = "photograph", position = V(-60, 0, 0), look = V(-60, 0, -4) }
	local function tidies(): { any }
		return {
			{ kind = "chair", room = ROOM, position = V(-10, 0, 12), look = V(-13, 0, 12) },
			{ kind = "lamp", room = ROOM, position = V(-6, 0, 14), look = V(-6, 0, 17) },
		}
	end
	local function hands(b: any, from: number, seconds: number, each: ((number, any) -> ())?): (number, any, { any })
		local worked = {}
		local now, got = run(b, from, seconds, function(at, brain)
			if each then
				each(at, brain)
			end
			if brain.work then
				local away = (brain.position - brain.chore.position).Magnitude
				table.insert(worked, { kind = brain.work, at = at, away = away })
				brain.work = nil
			end
			return nil
		end)
		return now, got, worked
	end

	t.test(
		"the open door: the first time silence, the door shut by hand, then a search; later only in passing",
		function()
			local b = fresh()
			Brain.Notice(b, DOOR, 0.1)
			expect.equal(b.state, "Tend")
			expect.falsy(b.hums)
			local now, got, worked = hands(b, 0.1, 9, function(_, brain)
				for _, place in if brain.state == "Search" then brain.search else {} do
					expect.truthy(place ~= PLACES[3]) -- near enough, but outside
				end
			end)
			expect.equal(#worked, 1)
			expect.truthy(worked[1].kind == "door" and worked[1].away <= 2.5)
			expect.truthy(table.find(got.states, "Search"))
			now = hands(b, now, Config.SearchTime + 2)
			expect.truthy(b.state == "Return" or b.state == "Routine")
			Brain.Notice(b, DOOR, now)
			expect.truthy(b.hums)
			local _, again, more = hands(b, now, 12)
			expect.equal(#more, 1)
			expect.falsy(table.find(again.states, "Search"))
		end
	)

	t.test("the missing photograph: one event, then only a silent pause in each stay at the cabinet", function()
		local b = fresh()
		Brain.Notice(b, PHOTOGRAPH, 0.1)
		local now, got = run(b, 0.1, 60)
		expect.truthy(table.find(got.states, "Tend") and table.find(got.states, "Search"))
		b.state, b.errand, b.stop, b.stayUntil, b.quietUntil = "Routine", ERRANDS[2], 1, now + 10, 0
		b.position = V(-60, 0, 0)
		local silent = 0
		run(b, now, 9, function(at, brain)
			Brain.Notice(brain, PHOTOGRAPH, at)
			expect.equal(brain.state, "Routine")
			silent += if brain.hums then 0 else TICK
			return nil
		end)
		expect.truthy(math.abs(silent - Config.Notices.Pause) < 0.3)
	end)

	t.test("an empty searched room: chair and lamp by hand, once a run each; not in another room", function()
		local b = Brain.new(Config, Random.new(1), ERRANDS, PLACES, V(0, 0, 0), tidies())
		b.last = 0
		b.state, b.search, b.searchUntil = "Search", { PLACES[1] }, 100
		local now, _, worked = hands(b, 0, 8)
		expect.equal(#worked, 0)
		b.state, b.search, b.searchUntil = "Search", { ROOM, PLACES[3] }, now + 100
		local after, got, done = hands(b, now, 20)
		expect.equal(#done, 2)
		expect.truthy(done[1].kind == "chair" and done[2].kind == "lamp" and done[1].away <= 2.5)
		expect.equal(got.states[#got.states - 1], "Search") -- she goes on with the rest of it
		b.state, b.search, b.searchUntil = "Search", { ROOM }, after + 100
		local _, _, more = hands(b, after, 15)
		expect.equal(#more, 0)
	end)

	t.test("a body is stronger than any chore, and the chore is dropped, not queued", function()
		local b = fresh()
		Brain.Notice(b, DOOR, 0.1)
		run(b, 0.1, 2, standing(alice, V(20, 0, 0), 0.1, 2))
		expect.equal(b.state, "Hunt")
		expect.equal(b.chore, nil)
		expect.equal(b.work, nil)
		Brain.Notice(b, PHOTOGRAPH, 3)
		expect.equal(b.state, "Hunt")
		expect.falsy(b.happened.photograph) -- seen while hunting: not used up
	end)

	-- Scenes ----------------------------------------------------------------------------------------------------------------

	local function waiting(heeds: boolean?): any
		return {
			name = "Window",
			most = 40,
			beats = {
				{ kind = "Walk", at = V(10, 0, 0), speed = 9, limit = 10 },
				{ kind = "Wait", look = V(0, 0, 50), time = 20, hum = { 2, false, 7 }, heeds = heeds },
			},
		}
	end
	local function recognition(): any
		return {
			name = "Recognition",
			guarded = true,
			most = 90,
			beats = {
				{ kind = "Wait", glance = V(0, -2, 6), time = 2, hum = { 2, 4, 7 } },
				{ kind = "Walk", at = V(30, 0, 0), speed = 9, limit = 10 },
				{ kind = "Hand", hand = "workroom", look = V(33, 0, 0), time = 1, limit = 4 },
				{ kind = "Wait", time = 3 },
			},
		}
	end
	-- The service's hands: does what is asked at once.
	local function handy(done: { string }): (number, any) -> boolean?
		return function(_, b)
			if b.work then
				table.insert(done, b.work)
				b.work = nil
			end
			return nil
		end
	end

	t.test("a call: she walks to the window, hums once in silence, gives up and goes back to her evening", function()
		local b = fresh()
		expect.truthy(Brain.Begin(b, waiting(), 0))
		expect.falsy(b.hums) -- the ordinary hum means something else
		run(b, 0, 5)
		expect.equal(b.state, "Scene")
		expect.equal(b.songs, 1)
		expect.truthy((b.position - V(10, 0, 0)).Magnitude <= 2.5)
		expect.falsy(b.hums)
		run(b, 5, 22)
		expect.equal(b.songs, 1)
		expect.truthy(b.state == "Return" or b.state == "Routine")
		expect.equal(b.scene, nil)
	end)

	t.test("no scene begins during a hunt, at a closet or in another scene; one begins during a search", function()
		local b = fresh()
		run(b, 0, 2, standing(alice, V(30, 0, 0), 0.1, 2))
		expect.equal(b.state, "Hunt")
		expect.falsy(Brain.Begin(b, waiting(), 2))
		Brain.Entered(b, alice, "Stairs", 2)
		expect.equal(b.state, "Closet")
		expect.falsy(Brain.Begin(b, waiting(), 2))
		Brain.ClosetDone(b, 2)
		expect.equal(b.state, "Search")
		expect.truthy(Brain.Begin(b, waiting(), 2))
		expect.falsy(Brain.Begin(b, waiting(), 2))
	end)

	t.test("waiting, she turns only to somebody she is certain of, and then it is an ordinary hunt", function()
		local b = fresh()
		Brain.Begin(b, waiting(), 0)
		run(b, 0, 0.8, standing(alice, V(20, 0, 0), 0.1, 1)) -- 0.8 certain
		expect.equal(b.state, "Scene")
		local _, got = run(b, 0.8, 0.5, standing(alice, V(20, 0, 0), 0.1, 1))
		expect.equal(b.state, "Hunt")
		expect.truthy(first(got, "Warning", alice))
		expect.equal(b.scene, nil)
	end)

	t.test("a light brings her only in the beat in which she listens", function()
		local deaf, heeding = fresh(), fresh()
		Brain.Begin(deaf, waiting(false), 0)
		run(deaf, 0, 4)
		Brain.Light(deaf, V(-20, 0, 0), 4)
		expect.equal(deaf.state, "Scene")
		Brain.Begin(heeding, waiting(true), 0)
		run(heeding, 0, 4)
		Brain.Light(heeding, V(-20, 0, 0), 4)
		expect.equal(heeding.state, "Alerted")
		run(heeding, 4, 8)
		expect.truthy((heeding.position - V(-20, 0, 0)).Magnitude <= 3.5) -- all the way
	end)

	t.test("a way she cannot walk: a wait ends, recognition goes on with the next beat", function()
		local b = fresh()
		Brain.Begin(b, waiting(), 0)
		Brain.Tick(b, 0.1)
		Brain.Unreachable(b, 0.2)
		expect.equal(b.state, "Return")
		Brain.Recognise(b, recognition())
		run(b, 0.2, 2.6)
		expect.equal(b.beat, 2)
		Brain.Unreachable(b, 2.8)
		local worked = {}
		run(b, 2.8, 2.5, handy(worked))
		expect.equal(table.concat(worked), "workroom")
		expect.equal(b.state, "Scene")
	end)

	t.test("somebody held in the way: every beat has its end and so has the whole", function()
		local b = fresh()
		b.position = V(0, 0, 0)
		Brain.Recognise(b, recognition())
		-- She never moves an inch, and her hand never gets free.
		local now = run(b, 0, 200, function(_, brain)
			brain.position = V(0, 0, 0)
			return brain.songs > 0 and brain.state ~= "Scene"
		end)
		expect.truthy(now <= 2 + 10 + 4 + 3 + 1.5)
		local long = recognition()
		long.most = 5
		local other = fresh()
		Brain.Recognise(other, long)
		now = run(other, 0, 200, function(_, brain)
			return brain.songs > 0 and brain.state ~= "Scene"
		end)
		expect.truthy(now <= 5.5)
	end)

	t.test("recognition in every state of hers: at once, and everything about everybody is forgotten", function()
		for _, state in { "Routine", "Alerted", "Search", "Hunt", "Closet", "Watch", "Scene" } do
			local b = fresh()
			local from = 0
			if state == "Alerted" then
				from = run(b, 0, 0.6, standing(alice, V(10, 0, 0), 0.1, 1))
			elseif state == "Scene" then
				Brain.Begin(b, waiting(), 0)
			elseif state ~= "Routine" then
				from = run(b, 0, 1.5, standing(alice, V(30, 0, 0), 0.1, 2))
				if state == "Closet" then
					Brain.Entered(b, alice, "Stairs", from)
				elseif state == "Watch" then
					Brain.Safe(b, alice, V(30, 0, 0), from)
				elseif state == "Search" then
					Brain.Entered(b, alice, "Stairs", from)
					Brain.ClosetDone(b, from)
				end
			end
			expect.truthy(b.state == state or (state == "Routine" and b.state == "Return"))
			Brain.Recognise(b, recognition())
			local _, got = run(b, from, 0.1)
			expect.equal(b.state, "Scene")
			expect.equal(b.target, nil)
			expect.equal(b.warning, nil)
			expect.equal(next(b.people), nil)
			expect.equal(next(b.hiding), nil)
			if state == "Alerted" or state == "Hunt" or state == "Closet" then
				expect.truthy(first(got, "Clear", alice)) -- her warning goes from that screen
			end
		end
	end)

	-- One tick before, on and after the last cue (#094, safeguard 3).
	t.test("a blow in the open: not yet begun is dropped, begun keeps its result, then recognition", function()
		for _, offset in { -1, 0, 1 } do
			local b = fresh()
			-- When does the last cue go out in this very run?
			local probe = fresh()
			local cueAt = run(probe, 0, 10, function(now, brain)
				standing(alice, V(3, 0, 0), 0.1, 5)(now, brain)
				return brain.attack ~= nil
			end) - TICK
			local see = standing(alice, V(3, 0, 0), 0.1, 5)
			local now = run(b, 0, cueAt + offset * TICK - 1e-6, see)
			expect.equal(b.attack ~= nil, offset >= 0)
			Brain.Recognise(b, recognition())
			local _, got = run(b, now, 4, see)
			if offset < 0 then
				expect.equal(#got.strikes, 0)
				expect.falsy(first(got, "Windup"))
			else
				expect.equal(#got.strikes, 1)
				expect.equal(got.strikes[1].target, alice)
				-- Judged when it was due, not sooner and not later.
				expect.truthy(math.abs(got.strikes[1].at - got.strikes[1].cue.due) <= TICK + 1e-6)
			end
			expect.equal(b.state, "Scene")
			expect.equal(b.scene.name, "Recognition")
		end
	end)

	t.test("at a closet: until she has found them it ends at once, after that the blow comes first", function()
		local b = fresh()
		run(b, 0, 1.5, standing(alice, V(30, 0, 0), 0.1, 2))
		Brain.Entered(b, alice, "Stairs", 1.5)
		b.committed = true -- the service: Final is out
		Brain.Recognise(b, recognition())
		run(b, 1.5, 1.2)
		expect.equal(b.state, "Closet")
		b.committed = false -- judged: here a miss
		run(b, 2.7, 0.1)
		expect.equal(b.state, "Scene")

		local dead = fresh()
		run(dead, 0, 1.5, standing(alice, V(30, 0, 0), 0.1, 2))
		Brain.Entered(dead, alice, "Stairs", 1.5)
		dead.committed = true
		Brain.Recognise(dead, recognition())
		dead.committed = false
		Brain.Killed(dead, alice, 1.6) -- a hit
		run(dead, 1.6, 0.1)
		expect.equal(dead.state, "Scene")
	end)

	t.test("during recognition and four seconds after it she sees nobody and strikes nobody", function()
		local b = fresh()
		Brain.Recognise(b, recognition())
		local ended: number? = nil
		local noticed: number? = nil
		local see = standing(alice, V(3, 0, 0), 0.1, 5)
		local work = handy({})
		local _, got = run(b, 0, 60, function(now, brain)
			see(now, brain)
			work(now, brain)
			Brain.Entered(brain, bob, "Stairs", now)
			Brain.Light(brain, V(5, 0, 5), now)
			if brain.scene == nil and brain.songs > 0 then
				ended = ended or now
				noticed = noticed or (if next(brain.people) then now else nil)
			else
				expect.equal(next(brain.people), nil)
				expect.equal(next(brain.hiding), nil)
			end
			return noticed ~= nil
		end)
		expect.equal(#got.strikes, 0)
		expect.truthy(ended and noticed)
		expect.truthy((noticed :: number) - (ended :: number) >= Config.Scenes.Blind - 2 * TICK)
	end)

	t.test("in the tick before it nobody is warned and nothing is used up", function()
		local b = fresh()
		Brain.Recognise(b, recognition())
		Brain.Disturbed(b, alice, "Stairs", 1)
		expect.falsy(b.state == "Closet")
		local _, got = run(b, 1, 0.1)
		expect.falsy(first(got, "Warning"))
		local calm = fresh()
		Brain.Recognise(calm, recognition())
		Brain.Notice(calm, { kind = "door", position = V(5, 0, 5), look = V(9, 0, 5) }, 0)
		expect.falsy(calm.happened.door)
	end)

	t.test("a missed blow in the open and nobody gets a second one, however close they stay", function()
		local b = fresh()
		local see = standing(alice, V(3, 0, 0), 0.1, 5)
		local now = run(b, 0, 10, function(at, brain)
			see(at, brain)
			return brain.attack ~= nil
		end)
		Brain.Recognise(b, recognition())
		local _, got = run(b, now - TICK, 12, function(at, brain)
			see(at, brain)
			Brain.See(brain, bob, V(-3, 0, 0), 5, at)
			return nil
		end)
		expect.equal(#got.strikes, 1)
		expect.falsy(first(got, "Windup", bob))
		expect.falsy(first(got, "Warning", bob))
	end)

	t.test("a wrong answer: she comes and looks, by her ordinary rules; a hunt goes on", function()
		local b = fresh()
		Brain.Begin(b, waiting(), 0)
		run(b, 0, 4)
		Brain.Hear(b, V(-20, 0, 6), V(-20, 0, 0), 4)
		expect.equal(b.state, "Alerted")
		local nearest = math.huge
		run(b, 4, 14, function(_, brain)
			nearest = math.min(nearest, (brain.position - V(-20, 0, 0)).Magnitude)
			return nil
		end)
		expect.truthy(nearest <= 3)
		local hunting = fresh()
		run(hunting, 0, 2, standing(alice, V(30, 0, 0), 0.1, 2))
		Brain.Hear(hunting, V(-20, 0, 6), V(-20, 0, 0), 2)
		expect.equal(hunting.state, "Hunt")
	end)

	t.test("leaving the world in the middle of anything leaves nothing behind", function()
		local b = fresh()
		Brain.Recognise(b, recognition())
		Brain.Leave(b, 0)
		run(b, 0, 1)
		expect.falsy(b.state == "Scene")
		Brain.Recognise(b, recognition())
		run(b, 1, 1)
		expect.equal(b.state, "Scene")
		Brain.Leave(b, 2)
		expect.equal(b.scene, nil)
		expect.equal(b.slide, nil)
		expect.equal(b.face, nil)
	end)
end
