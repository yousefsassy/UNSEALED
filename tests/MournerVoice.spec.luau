--!strict
-- Contract: src/server/MournerVoice.luau. Rules: docs/m8_c1a/HER_VOICE_098.md.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Lines = require(ReplicatedStorage.Shared.Config.MournerVoice)
local Voice = require(ServerScriptService.Server.MournerVoice)

return function(t)
	local expect = t.expect

	local function seen(state: string, more: any?): any
		local view = {
			state = state,
			errand = nil,
			standing = false,
			looks = false,
			scene = nil,
			last = false,
			guarded = false,
			songs = 0,
			near = 20,
		}
		for key, value in more or {} do
			view[key] = value
		end
		return view
	end
	-- What she says through these states, one second apart unless a number stands between them.
	local function through(v: any, now: number, steps: { any }): (string, number)
		local said, count = {}, v.count
		for _, one in steps do
			if type(one) == "number" then
				now += one
				continue
			end
			now += 1
			Voice.Tick(v, if type(one) == "string" then seen(one) else one, now)
			if v.count ~= count then
				count = v.count
				table.insert(said, v.line or "-")
			end
		end
		return table.concat(said, " "), now
	end

	t.test("a hunt that loses its player: get out, come out, it's getting worse", function()
		local said = through(Voice.new(), 0, { "Routine", "Alerted", "Hunt", 10, "Search", 20, "Return", "Routine" })
		expect.equal(said, "GetOut ComeOut Worse")
	end)

	t.test("lost at once: come out waits until get out is over, and only as long as she searches", function()
		expect.equal((through(Voice.new(), 0, { "Hunt", "Search", "Search", "Search", "Search" })), "GetOut ComeOut")
		expect.equal((through(Voice.new(), 0, { "Hunt", "Search", "Return", 10, "Search" })), "GetOut")
	end)

	t.test("her own lines once a night, the demon's not twice within five minutes", function()
		local v = Voice.new()
		local round = { "Routine", "Hunt", 10, "Search", 20, "Return", 10 }
		local said, now = through(v, 0, round)
		expect.equal(said, "GetOut ComeOut Worse")
		said, now = through(v, now, round)
		expect.equal(said, "")
		said = through(v, now + 300, round)
		expect.equal(said, "GetOut ComeOut")
	end)

	t.test("gate and window: only when somebody can hear her", function()
		local v = Voice.new()
		local gate = { errand = "gate", standing = true, near = 60 }
		expect.equal((through(v, 0, { seen("Routine", gate) })), "")
		gate.near = 40
		expect.equal((through(v, 10, { seen("Routine", gate) })), "Crazy")
		expect.equal((through(v, 60, { seen("Routine", gate) })), "")
		local window = { scene = "Window", last = false }
		expect.equal((through(v, 100, { seen("Scene", window) })), "")
		window.last = true
		expect.equal((through(v, 110, { seen("Scene", window) })), "Where")
	end)

	t.test("the piano: from the second wrong answer on, when she has come to look", function()
		local v = Voice.new()
		local there = seen("Approach", { looks = true })
		Voice.WrongAnswer(v)
		expect.equal((through(v, 0, { "Alerted", "Approach", there })), "")
		Voice.WrongAnswer(v)
		expect.equal((through(v, 60, { "Alerted", "Return", "Approach", there })), "") -- something else came between
		Voice.WrongAnswer(v)
		expect.equal((through(v, 120, { "Alerted", "Approach", there })), "Nerves")
	end)

	t.test("a closet: wrong decision, the laugh breaks it off, both once in a hunt", function()
		local v = Voice.new()
		local said, now = through(v, 0, { "Routine", "Hunt", 10, "Closet" })
		expect.equal(said, "GetOut Wrong")
		Voice.Found(v, now + 1)
		expect.equal(v.line, "Laugh")
		said, now = through(v, now + 10, { "Hunt", "Closet" })
		expect.equal(said, "")
		local count = v.count
		Voice.Found(v, now)
		expect.equal(v.count, count)
		said, now = through(v, now + 10, { "Return", "Closet" })
		expect.equal(said, "Wrong")
	end)

	t.test("she leaves without having found anybody: help, once", function()
		local v = Voice.new()
		local _, now = through(v, 0, { "Closet" })
		Voice.Missed(v, now + 1)
		expect.equal(v.line, "Help")
		local count = v.count
		Voice.Missed(v, now + 60)
		expect.equal(v.count, count)
	end)

	t.test("a hunt breaks her off in the middle of a word", function()
		local v = Voice.new()
		local gate = seen("Routine", { errand = "gate", standing = true })
		expect.equal((through(v, 0, { "Hunt", 5, "Return", gate, "Hunt" })), "GetOut Crazy -")
	end)

	t.test("the catch goes over everything, whole once a night, and tells whose it is", function()
		local v = Voice.new()
		local _, now = through(v, 0, { "Hunt" })
		Voice.Catch(v, 11, now)
		expect.equal(v.line, "CatchFirst")
		expect.equal(v.victim, 11)
		expect.equal((through(v, now, { "Return", "Hunt", "Closet" })), "") -- it runs to its end
		Voice.Catch(v, 12, now + 5)
		expect.equal(v.line, "CatchLater")
		expect.equal(v.victim, 12)
	end)

	t.test("never over the tune, never in recognition", function()
		local v = Voice.new()
		local gate = { errand = "gate", standing = true }
		expect.equal((through(v, 0, { seen("Routine", gate), seen("Scene", { songs = 1 }) })), "Crazy -")
		v = Voice.new()
		local guarded = { guarded = true, scene = "Recognition", last = true }
		expect.equal((through(v, 0, { "Hunt", seen("Scene", guarded), seen("Scene", guarded) })), "GetOut -")
	end)

	t.test("every line: a sound, words in order within it, one rule or the first and later catch", function()
		local ids = {}
		for name, line in Lines do
			expect.truthy(line.Id > 0 and not ids[line.Id])
			ids[line.Id] = true
			local at = -1
			for _, words in line.Words do
				expect.truthy(words.At > at and words.At < line.To)
				at = words.At
			end
			local rules = (if line.Once then 1 else 0) + (if line.Every then 1 else 0) + (if line.PerHunt then 1 else 0)
			expect.equal(rules, if name == "CatchLater" then 0 else 1)
		end
	end)
end
