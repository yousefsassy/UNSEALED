--!strict
-- Contract: src/server/Coats.luau header, docs/m8_c1a/ACCEPTANCE_NOTES_088B.md section 3. The strategy runs are
-- diagnosis: they print survival and length, and fail only when a blind habit works or a careful player cannot live.
-- #089: the caption no longer says from which side, so "watching" bots read her eye and head, as a player has to.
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
		visit.eye = Coats.Eye(side :: any, NARROW, Config.Coats)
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
					local eye = Coats.Eye(side, width, Config.Coats)
					local visible = Rail.Share(eye, travel * i / 10, 0, width, Config.Coats)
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

	t.test("a face at the slats is seen where she looks and right in front of her own, not behind her back", function()
		local travel = Rail.Travel(NARROW, Config.Coats)
		local function leaning(u: number): any
			local body = bodyAt(u)
			body.lean = 1
			return body
		end
		for i = -10, 10 do -- while she looks in, leaning never hides anybody
			for _, side in ALL do
				local u = travel * i / 10
				local plain = Coats.Visible(visitAt(side), bodyAt(u))
				expect.truthy(Coats.Visible(visitAt(side), leaning(u)) >= plain)
			end
		end
		expect.equal(Coats.Visible(visitAt("Left"), leaning(-1)), 1) -- she stands right there
		local between = visitAt("Right") -- on her way, the door shut
		between.phase = "Step"
		expect.equal(Coats.Visible(between, leaning(-1)), 0)
		expect.equal(Coats.Visible(between, leaning(1)), 1)
	end)

	t.test("her head shows where she looks next before her eye gets there", function()
		for seed = 1, 20 do
			local visit = Coats.Visit(Config.Coats, Random.new(seed), ALL, NARROW, nil, 0, 0)
			local goal = Coats.Eye(visit.side, NARROW, Config.Coats)
			expect.equal(visit.eye, 0)
			expect.equal(math.sign(visit.attention), -math.sign(goal))
			local now, body = 0, bodyAt(-1)
			while visit.phase == "Step" do
				now += TICK
				Coats.Tick(visit, body, now, TICK, false)
			end
			Coats.Tick(visit, body, now + 1, 1, false)
			expect.equal(visit.eye, goal) -- in place before she looks in
		end
	end)

	t.test("while she looks in, her eye moves only for a reason, and slower than a slow step", function()
		local visit, hidden = visitAt("Left"), bodyAt(-1)
		visit.sides = ALL
		local from = visit.eye
		Coats.Tick(visit, hidden, 1, TICK, false)
		expect.equal(visit.eye, from)
		local piece = bodyAt(0.4) -- a piece of a body: enough to look closer, not to be sure
		local share = Coats.Visible(visit, piece)
		expect.truthy(share >= Config.Coats.Glimpse and share < Config.Coats.Clear)
		Coats.Tick(visit, piece, 1.1, TICK, false)
		expect.truthy(visit.eye > from)
		expect.equal(visit.attention, piece.u)
		expect.truthy(Config.Coats.EyeSlide * Config.Coats.Rail / Config.Coats.EyeBack < Config.Closet.Slow)
	end)

	t.test(
		"moving coats turn her head at once: door shut, she goes to see that place; the place, not the body",
		function()
			local visit = Coats.Visit(Config.Coats, Random.new(3), ALL, NARROW, 1, 0, 0) -- on her way to look at the right end
			local body = bodyAt(1)
			body.swingAt, body.swingUntil = -1, 2
			Coats.Tick(visit, body, 0.1, TICK, false)
			expect.equal(visit.side, "Right")
			expect.equal(visit.attention, -1)
			expect.truthy(visit.stepUntil <= 0.1 + Config.Coats.Step[1])
			Coats.Tick(visit, body, 0.5, TICK, false)
			expect.truthy(visit.stepUntil <= 0.1 + Config.Coats.Step[1]) -- swinging on does not hold her off
		end
	)

	t.test(
		"keys mean the same however far the player turns to watch her; only the back wall swaps the sides",
		function()
			local c = Config.Coats
			local function wish(degrees: number, strafe: number, forward: number): string
				local direction, leaning = Rail.Wish(math.rad(degrees), strafe, forward, c)
				return `{direction} {leaning}`
			end
			for _, yaw in { -100, -50, 0, 50, 100, 360 } do
				expect.equal(wish(yaw, 1, 0), "1 false")
				expect.equal(wish(yaw, -1, 0), "-1 false")
			end
			expect.equal(wish(180, 1, 0), "-1 false")
			for _, yaw in { -50, 0, 50 } do
				expect.equal(wish(yaw, 0, 1), "0 true")
				expect.equal(wish(yaw, 0, -1), "0 false")
				expect.equal(wish(yaw, 0.7, 0.7), "1 false") -- moving and leaning at once: moving
			end
			expect.equal(wish(90, 0, 1), "-1 false") -- looking along the rail to the left: forward goes there
			expect.equal(wish(-90, 0, 1), "1 false")
			expect.equal(wish(90, 0, -1), "1 false")
			expect.equal(wish(180, 0, 1), "0 false")
			expect.equal(wish(0, 0.2, 0.2), "0 false")
		end
	)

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
			local history: { any } = { { at = 0, eye = visit.eye, toward = visit.attention, phase = visit.phase } }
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
				table.insert(history, { at = now, eye = visit.eye, toward = visit.attention, phase = visit.phase })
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
		for i = #view.history, 1, -1 do
			last = view.history[i]
			if last.at <= view.t - delay then
				break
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
			everyCue = function(body, view) -- obeys the caption alone: changes ends whenever it comes up
				local phase = known(view, 0.6).phase
				if phase == "Announced" and body.last ~= phase then
					body.goal = if (body.goal or 1) > 0 then -travel else travel
				end
				body.last = phase
				toward(body, body.goal or travel)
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
		-- Known limit (#088B, #089): a slow rhythm of 3.5 to 4 s at each end lives about 60 % without looking, because it
		-- keeps time with her looks and the first discovery is forgiven on purpose. Most fail. Diagnosis, not a quota.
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
		-- 300 ms of delay and 300 ms to react, both times.
		local watching: { [string]: (any, any, Random) -> () } = {
			head = function(body, view) -- goes to the end her head is turned away from, always slowly
				local seen = known(view, 0.6).toward
				toward(
					body,
					if math.abs(seen) < 0.3
						then (if body.u >= 0 then travel else -travel)
						else -math.sign(seen) * travel
				)
			end,
			strip = function(body, view) -- goes no farther than out of the strip she sees, or would see from there
				local from, to = Rail.Zone(known(view, 0.6).eye, Config.Coats.Rail, width, Config.Coats)
				local left, right = from - Config.Coats.Body - 0.1, to + Config.Coats.Body + 0.1
				if body.u <= left or body.u >= right then
					body.direction = 0
				elseif left >= -travel and (right > travel or body.u - left < right - body.u) then
					toward(body, left)
				else
					toward(body, math.min(right, travel))
				end
			end,
		}
		for name, decide in watching do
			t.test(`a player who watches her lives, slowly: {name}, {width} wide`, function()
				local rate, length = survival(width, 400, decide)
				print(
					string.format(
						"[Coats] %.1f wide, watching her %s: %.0f%% live, %.1f s",
						width,
						name,
						rate * 100,
						length
					)
				)
				expect.truthy(rate >= 0.8)
			end)
		end
	end
end
