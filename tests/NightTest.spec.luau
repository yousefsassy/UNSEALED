--!strict
-- Contract: src/server/NightTest.luau (horror test only; goes with it).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Config = require(ReplicatedStorage.Shared.Config.NightTest)
local NightTest = require(ServerScriptService.Server.NightTest)

return function(t: any)
	local expect = t.expect

	t.test("every way can be the good one, and the seed decides", function()
		local seen = {}
		for seed = 1, 40 do
			seen[NightTest.New(seed).good] = true
			expect.equal(NightTest.New(seed).good, NightTest.New(seed).good)
		end
		expect.equal(#seen, #Config.Ways)
	end)

	t.test("the three things of a way agree with each other, and are written down once", function()
		local state = NightTest.New(3)
		for way, entry in Config.Ways do
			for place, thing in entry.Places do
				local line = NightTest.Look(state, way, place)
				expect.equal(line, `{thing.Name}: {if way == state.good then thing.Good else thing.Bad}`)
				expect.equal(NightTest.Look(state, way, place), nil)
			end
		end
		expect.equal(#state.notes, 9)
	end)

	t.test("a report without a look is a guess, right or wrong", function()
		local state = NightTest.New(3)
		for way = 1, 3 do
			local report = NightTest.Report(state, way)
			expect.truthy(report.guess and not report.known)
			expect.equal(report.settled, 0)
			expect.equal(report.right, way == state.good)
		end
	end)

	t.test("one look at the good way proves it; so do looks at both blocked ones; one blocked way does not", function()
		local good = NightTest.New(3)
		NightTest.Look(good, good.good, 2)
		expect.truthy(NightTest.Report(good, good.good).known)
		local other = NightTest.New(3)
		local blocked = {}
		for way = 1, 3 do
			if way ~= other.good then
				table.insert(blocked, way)
			end
		end
		NightTest.Look(other, blocked[1], 1)
		NightTest.Look(other, blocked[1], 2)
		local one = NightTest.Report(other, other.good)
		expect.truthy(one.right and not one.known and not one.guess)
		expect.equal(one.settled, 1)
		NightTest.Look(other, blocked[2], 3)
		expect.truthy(NightTest.Report(other, other.good).known)
	end)
end
