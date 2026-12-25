--!strict
-- Contract: src/server/Coats.luau header, docs/m8_c1a/ACCEPTANCE_NOTES_088B.md section 3. The strategy runs are
-- diagnosis: they print survival and length, and fail only when a blind habit works or a careful player cannot live.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Config = require(ReplicatedStorage.Shared.Config.Mourner)
local Coats = require(ServerScriptService.Server.Coats)
local Rail = require(ReplicatedStorage.Shared.Rail)

local ALL: { any } = { "Left", "Middle", "Right" }
local NARROW, WIDE = 3.4, 5.4
local TICK = 0.1

return function(t: any)
	local expect = t.expect

	local function visitAt(side: string, evidence: number?): any
		local visit = Coats.Visit(Config.Coats, Random.new(1), { side } :: any, NARROW, evidence, 0, 0)
		visit.phase, visit.lookUntil = "Look", 10
		return visit
	end

	local function bodyAt(u: number, width: number?): any
		local body = Rail.Body(width or NARROW)
		body.u = u
		return body
	end

	t.test("from the left she sees the right half, from the right the left half", function()
		local travel = Rail.Travel(NARROW, Config.Coats)
		expect.truthy(Coats.Visible(visitAt("Left"), bodyAt(travel)) >= Config.Coats.Clear)
		expect.equal(Coats.Visible(visitAt("Left"), bodyAt(-travel)), 0)
		expect.truthy(Coats.Visible(visitAt("Right"), bodyAt(-travel)) >= Config.Coats.Clear)
		expect.equal(Coats.Visible(visitAt("Right"), bodyAt(travel)), 0)
	end)

	t.test("from the middle she sees the middle and not the ends", function()
		local travel = Rail.Travel(NARROW, Config.Coats)
		expect.truthy(Coats.Visible(visitAt("Middle"), bodyAt(0)) >= Config.Coats.Clear)
		expect.truthy(Coats.Visible(visitAt("Middle"), bodyAt(travel)) < Config.Coats.Clear)
	end)

	t.test("every place on the rail is hidden from some side and seen from another, in both sizes", function()
		for _, width in { NARROW, WIDE } do
			local travel = Rail.Travel(width, Config.Coats)
			for i = -10, 10 do
				local seen, hidden = false, false
				for _, side in ALL do
					local visible = Coats.Visible(visitAt(side), bodyAt(travel * i / 10, width))
					if visible >= Config.Coats.Clear then
						seen = true
					else
						hidden = true
					end
				end
				expect.truthy(seen and hidden)
			end
		end
	end)

	t.test("a face at the slats is seen from everywhere", function()
		local body = bodyAt(-1)
		body.lean = 1
		for _, side in ALL do
			expect.equal(Coats.Visible(visitAt(side), body), 1)
		end
	end)

	t.test("slow movement does not swing the coats, fast movement does, standing at the end does not", function()
		local body = bodyAt(0)
		body.direction = 1
		Rail.Move(body, Config.Closet, Config.Coats, 1, TICK)
		expect.equal(body.swingUntil, 0)
		expect.truthy(body.u > 0)
		body.fast = true
		Rail.Move(body, Config.Closet, Config.Coats, 1, TICK)
		expect.truthy(body.swingUntil > 1)
		body.u, body.swingUntil = Rail.Travel(NARROW, Config.Coats), 0
		Rail.Move(body, Config.Closet, Config.Coats, 2, TICK)
		expect.equal(body.swingUntil, 0)
	end)

	t.test("being found gives a final chance: out of her view in time survives it, staying does not", function()
		for _, escapes in { true, false } do
			local visit, body = visitAt("Left"), bodyAt(1)
			visit.sides = ALL
			local events = {}
			for i = 1, 8 do
				local event = Coats.Tick(visit, body, i * TICK, TICK, false)
				if event then
					table.insert(events, event)
				end
			end
			expect.equal(events[#events], "final")
			expect.equal(Coats.Tick(visit, body, 1, TICK, false), nil) -- not due: she waits, whatever happens
			if escapes then
				body.u = -1
			end
			expect.equal(Coats.Tick(visit, body, 2, TICK, true), if escapes then "step" else "caught")
		end
	end)

	t.test("found a second time she opens wide: no place on the rail helps, but the cue is still waited for", function()
		local visit, body = visitAt("Left"), bodyAt(-1)
		visit.phase, visit.found = "Final", 2
		expect.truthy(Coats.Wide(visit))
		expect.equal(Coats.Tick(visit, body, 1, TICK, false), nil)
		expect.equal(Coats.Tick(visit, body, 2, TICK, true), "caught")
	end)

	t.test("she looks first where she saw something", function()
		for seed = 1, 20 do
			local right = Coats.Visit(Config.Coats, Random.new(seed), ALL, NARROW, 1, 0, 0)
			expect.equal(right.side, "Left")
			local left = Coats.Visit(Config.Coats, Random.new(seed), ALL, NARROW, -1, 0, 0)
			expect.equal(left.side, "Right")
		end
	end)

	t.test("a friend's light costs her one look, once", function()
		local visit = Coats.Visit(Config.Coats, Random.new(1), ALL, NARROW, nil, 0, 0)
		expect.truthy(Coats.Distract(visit))
		expect.falsy(Coats.Distract(visit))
		expect.equal(visit.looks, 1)
	end)

	-- Plays whole confrontations. decide(view) sets what the body wants; view: { t, side, phase } as the player knows it.
	local function survival(width: number, runs: number, decide: (any, any, Random) -> ()): (number, number)
		local alive, length = 0, 0
		for seed = 1, runs do
			local rng = Random.new(seed)
			local visit = Coats.Visit(Config.Coats, Random.new(seed + 9000), ALL, width, nil, 0, 0)
			local body = Rail.Body(width)
			local history: { any } = { { at = 0, side = visit.side, phase = "Step" } }
			local cueAt, now = 0, 0
			while true do
				now += TICK
				decide(body, { t = now, history = history }, rng)
				Rail.Move(body, Config.Closet, Config.Coats, now, TICK)
				local rule = if visit.phase == "Final" then Config.Cues.Final else Config.Cues.Look
				local event = Coats.Tick(visit, body, now, TICK, now >= cueAt + math.max(rule.Least, 0.3 + rule.Lead))
				if event == "announce" or event == "final" then
					cueAt = now
				end
				if event then
					table.insert(history, { at = now, side = visit.side, phase = visit.phase })
				end
				if event == "leave" then
					alive += 1
				end
				if event == "leave" or event == "caught" then
					break
				end
				assert(now < 60, "Coats: a confrontation must end")
			end
			length += now
		end
		return alive / runs, length / runs
	end

	-- What the player knew `delay` seconds ago.
	local function known(view: any, delay: number): any
		local last = view.history[1]
		for _, entry in view.history do
			if entry.at <= view.t - delay then
				last = entry
			end
		end
		return last
	end

	local function toward(body: any, goal: number)
		local gap = goal - body.u
		body.direction = if math.abs(gap) < 0.1 then 0 else math.sign(gap)
	end

	for _, width in { NARROW, WIDE } do
		local travel = Rail.Travel(width, Config.Coats)
		local blind: { [string]: (any, any, Random) -> () } = {
			still = function() end,
			left = function(body)
				toward(body, -travel)
			end,
			right = function(body)
				toward(body, travel)
			end,
			pacing = function(body, view)
				toward(body, if view.t % 4 < 2 then travel else -travel)
			end,
			fastPacing = function(body, view)
				body.fast = true
				toward(body, if view.t % 3 < 1.5 then travel else -travel)
			end,
			random = function(body, view, rng)
				if math.round(view.t * 10) % 15 == 1 then
					body.direction = rng:NextInteger(-1, 1)
				end
			end,
		}
		for name, decide in blind do
			t.test(`no blind habit works: {name}, {width} wide`, function()
				local rate, length = survival(width, 400, decide)
				print(string.format("[Coats] %.1f wide, %s: %.0f%% live, %.1f s", width, name, rate * 100, length))
				expect.truthy(rate <= 0.5)
			end)
		end
		-- Known limit (#088B, C1a.4b): the best rhythm, about 4 s at each end by turns and begun as she arrives, lives about
		-- 70 % without looking, because the first discovery is forgiven. Most fail. Diagnosis for the owner, not a quota.
		t.test(`blind rhythms mostly fail, {width} wide`, function()
			local sum, worst, name = 0, 0, ""
			local periods = { 1, 2, 3, 4, 5, 6, 7, 8 }
			for _, fast in { true, false } do
				for _, period in periods do
					local rate = survival(width, 100, function(body, view)
						body.fast = fast
						toward(body, if view.t % period < period / 2 then travel else -travel)
					end)
					sum += rate
					if rate > worst then
						worst, name = rate, `{if fast then "fast" else "slow"}, {period} s`
					end
				end
			end
			local mean = sum / (2 * #periods)
			print(
				string.format(
					"[Coats] %.1f wide, rhythms: mean %.0f%%, best %.0f%% (%s)",
					width,
					mean * 100,
					worst * 100,
					name
				)
			)
			expect.truthy(mean <= 0.4)
			expect.truthy(worst <= 0.85)
		end)
		t.test(`a player who watches her lives, with 300 ms of delay and 300 ms to react, {width} wide`, function()
			local rate, length = survival(width, 400, function(body, view)
				local seen = known(view, 0.6)
				if seen.side == "Left" then
					toward(body, -travel)
				elseif seen.side == "Right" then
					toward(body, travel)
				else
					toward(body, if body.u >= 0 then travel else -travel)
				end
			end)
			print(string.format("[Coats] %.1f wide, watching: %.0f%% live, %.1f s", width, rate * 100, length))
			expect.truthy(rate >= 0.8)
		end)
	end
end
