--!strict
-- Contract: src/shared/Objective.luau and Config/Journal. That every reachable state has a true objective is proven by the
-- search in tests/Chapter.spec.luau.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Chapter = require(ReplicatedStorage.Shared.Config.Chapter)
local Journal = require(ReplicatedStorage.Shared.Config.Journal)
local Objective = require(ReplicatedStorage.Shared.Objective)
local Zones = require(ReplicatedStorage.Shared.Zones)

local BELOW = { "sealReleased", "descended", "facilityPower", "clearanceA", "clearanceB", "evidence" }

local function view(facts: { string }, more: { [string]: any }?): Objective.View
	local set: { [string]: boolean } = {}
	for _, fact in facts do
		set[fact] = true
	end
	local new: any = { facts = set, outside = false, underground = false }
	for name, value in more or {} do
		new[name] = value
	end
	return new
end

local function goals(facts: { string }, more: { [string]: any }?): { string }
	local list = {}
	for _, lead in Objective.Leads(view(facts, more)) do
		table.insert(list, lead.Goal)
	end
	return list
end

return function(t: any)
	local expect = t.expect

	t.test("the road has one objective, also for whoever returns there later", function()
		local list = goals({ "stationPower" }, { outside = true })
		expect.equal(#list, 1)
		expect.equal(list[1], Journal.Arrival.Goal)
	end)

	t.test("work that can be done side by side is listed side by side, and done work goes away", function()
		local list = goals({})
		expect.equal(#list, 3) -- lockers (key and map are one line), power, residence
		expect.equal(#goals({ "keepersKey" }), 3)
		expect.equal(#goals({ "keepersKey", "map" }), 2)
		expect.falsy(table.find(goals({ "stationPower" }), list[2]))
	end)

	t.test("nothing gives away what the players have not found yet", function()
		for _, goal in goals({}) do
			expect.falsy(string.find(goal, "HAMMER", 1, true))
			expect.falsy(string.find(goal, "PIANO", 1, true))
		end
		expect.truthy(string.find(table.concat(goals({ "clueTicket" })), "HAMMERS", 1, true))
	end)

	t.test("an incomplete melody sends them to her notes, a complete one to the piano", function()
		local ready = { "keepersKey", "map", "stationPower", "hisCall", "hammers", "clueTicket" }
		expect.equal(goals(ready)[1], Journal.Notes.Goal)
		table.insert(ready, "cluePhotograph")
		expect.equal(goals(ready)[1], Journal.Notes.Goal)
		table.insert(ready, "clueInscription")
		expect.falsy(goals(ready)[1] == Journal.Notes.Goal)
		expect.truthy(Objective.Melody(view(ready).facts))
	end)

	t.test("the way out: one goal, by escape state, place and where the evidence is", function()
		for _, escape in Chapter.Escape.States do
			local held = { escape = escape, underground = true, case = "Held" }
			expect.equal(goals(BELOW, held)[1], Journal.WayUp[escape].Goal)
			held.case = "Dropped"
			expect.equal(goals(BELOW, held)[1], Journal.Recover.Dropped.Goal)
			held.case = "Safe"
			expect.equal(goals(BELOW, held)[1], Journal.Recover.Safe.Goal)
		end
		-- Separated in Venting: one is out, one still climbs.
		local above = { escape = "Venting", underground = false, case = "Held" }
		expect.equal(goals(BELOW, above)[1], Journal.WaitAbove.Goal)
	end)

	t.test("the end: send, wait, take it back, leave", function()
		local facts = table.clone(BELOW)
		local more = { escape = "Blackout", case = "Held" }
		table.insert(facts, "surfaced")
		expect.equal(goals(facts, more)[1], Journal.Send.Goal)
		table.insert(facts, "broadcastStarted")
		more.case = "InMachine"
		expect.equal(goals(facts, more)[1], Journal.Sending.Goal)
		table.insert(facts, "broadcastDone")
		more.case = "Safe"
		expect.equal(goals(facts, more)[1], Journal.Recover.Beside.Goal)
		more.case = "Held"
		expect.equal(goals(facts, more)[1], Journal.Leave.Goal)
		more.outside = true :: any -- on the road at last
		expect.equal(goals(facts, more)[1], Journal.Leave.Goal)
		table.insert(facts, "escaped")
		expect.equal(#goals(facts, more), 0)
	end)

	t.test("every lead and entry belongs to a real fact, and every fact is written down", function()
		local written: { [string]: boolean } = {}
		for _, entry in Journal.Entries do
			expect.truthy(Chapter.Facts[entry[1]])
			expect.falsy(written[entry[1]])
			expect.truthy(#entry[2] > 0)
			written[entry[1]] = true
		end
		for fact in Chapter.Facts do
			expect.equal(written[fact] == true, fact ~= "escaped") -- the results screen tells the last one
		end
		for _, lead in Journal.Leads do
			expect.truthy(Chapter.Facts[lead.Fact])
			expect.truthy(lead.After == nil or Chapter.Facts[lead.After :: string])
		end
	end)

	t.test("above and below ground are told apart by position", function()
		expect.truthy(Zones.Underground(Vector3.new(0, -100, 0)))
		expect.falsy(Zones.Underground(Vector3.new(-100, -48, 90))) -- the residence's cellar
		expect.falsy(Zones.Underground(Vector3.new(0, -36, 212)))
	end)
end
