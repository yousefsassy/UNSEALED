--!strict
-- Contract: src/server/Returns.luau (the reserve and who comes back) with the statuses of src/server/Expedition.luau.
local ServerScriptService = game:GetService("ServerScriptService")

local Expedition = require(ServerScriptService.Server.Expedition)
local Returns = require(ServerScriptService.Server.Returns)

local CONFIG = { Reserve = 3, ReturnDelay = { Solo = 10, Group = 40 }, TriggersPerPlayer = 2 }

return function(t: any)
	local expect = t.expect

	local function view(waiting: { number }, living: number, now: number, team: number?): any
		return { waiting = waiting, living = living, now = now, team = team or (#waiting + living) }
	end

	-- Runs the wait from `now` and takes the return the moment it is due.
	local function take(state: any, waiting: { number }, living: number, now: number, team: number?): { number }
		local due = Returns.Due(state, view(waiting, living, now, team), CONFIG)
		assert(due, "no return is coming")
		return Returns.Take(state, view(waiting, living, due, team), CONFIG)
	end

	t.test("alone the wait is short, in a group long; it runs from the first death", function()
		local state = Returns.New(CONFIG)
		expect.equal(Returns.Due(state, view({}, 1, 0), CONFIG), nil)
		expect.equal(Returns.Due(state, view({ 1 }, 0, 100), CONFIG), 110)
		expect.equal(Returns.Due(state, view({ 1 }, 0, 105), CONFIG), 110)
		state = Returns.New(CONFIG)
		expect.equal(Returns.Due(state, view({ 1 }, 1, 100), CONFIG), 140)
		expect.equal(Returns.Due(state, view({ 1, 2 }, 0, 130), CONFIG), 140) -- the last one dying gains nothing
	end)

	t.test("one charge brings back everyone who waits; a wipe costs the same", function()
		local state = Returns.New(CONFIG)
		expect.equal(#take(state, { 1, 2, 3, 4 }, 0, 0), 4)
		expect.equal(state.reserve, 2)
		expect.equal(state.used, 1)
		expect.equal(#take(state, { 1 }, 3, 100), 1)
		expect.equal(state.reserve, 1)
	end)

	t.test("a return ends the wait: the next death waits in full", function()
		local state = Returns.New(CONFIG)
		take(state, { 1 }, 1, 0)
		expect.equal(state.since, nil)
		expect.equal(Returns.Due(state, view({ 2 }, 1, 41), CONFIG), 81)
	end)

	t.test("disconnecting while waiting stops the wait instead of shortening it", function()
		local state = Returns.New(CONFIG)
		Returns.Due(state, view({ 1 }, 1, 0), CONFIG)
		expect.equal(Returns.Due(state, view({}, 1, 30), CONFIG), nil)
		expect.equal(Returns.Due(state, view({ 1 }, 1, 35), CONFIG), 75)
	end)

	t.test("an empty reserve brings nobody back", function()
		local state = Returns.New(CONFIG)
		state.reserve = 0
		expect.falsy(Returns.Possible(state, { 1, 2 }))
		expect.equal(Returns.Due(state, view({ 1, 2 }, 0, 0), CONFIG), nil)
	end)

	t.test("a promised body that never came is owed: the next return is free, even with an empty reserve", function()
		local state = Returns.New(CONFIG)
		state.reserve = 1
		take(state, { 1 }, 0, 0)
		expect.equal(state.reserve, 0)
		state.owed[1] = true
		expect.truthy(Returns.Possible(state, { 1 }))
		local batch = take(state, { 1 }, 0, 100)
		expect.equal(#batch, 1)
		expect.equal(state.reserve, 0)
		expect.equal(state.used, 1)
		expect.falsy(state.owed[1])
	end)

	t.test("with an empty reserve only the owed come back", function()
		local state = Returns.New(CONFIG)
		state.reserve = 0
		state.owed[2] = true
		local batch = take(state, { 1, 2 }, 1, 0)
		expect.equal(#batch, 1)
		expect.equal(batch[1], 2)
		expect.falsy(Returns.Possible(state, { 1 }))
	end)

	t.test("an owed player and a new death share one charge", function()
		local state = Returns.New(CONFIG)
		state.owed[1] = true
		expect.equal(#take(state, { 1, 2 }, 0, 0), 2)
		expect.equal(state.reserve, 2)
		expect.equal(state.triggered[2], 1)
		expect.equal(state.triggered[1], nil)
	end)

	t.test("one player can start only their share of returns, but still rides along", function()
		local state = Returns.New(CONFIG)
		state.reserve = 9
		take(state, { 1 }, 1, 0)
		take(state, { 1 }, 1, 100)
		expect.equal(Returns.Due(state, view({ 1 }, 1, 200), CONFIG), nil) -- the teammate carries on alone
		expect.truthy(Returns.Possible(state, { 1 }))
		expect.equal(Returns.Due(state, view({ 1, 2 }, 1, 210), CONFIG), 250) -- somebody else's death starts it
		expect.equal(#take(state, { 1, 2 }, 1, 210), 2)
		expect.equal(state.triggered[1], 2)
		expect.equal(state.triggered[2], 1)
	end)

	t.test("with nobody alive the wait always runs, whatever the shares", function()
		local state = Returns.New(CONFIG)
		state.triggered = { [1] = 2, [2] = 2 }
		expect.equal(Returns.Due(state, view({ 1, 2 }, 0, 0), CONFIG), 40)
		expect.equal(#take(state, { 1, 2 }, 0, 0), 2)
		expect.equal(state.reserve, 2)
	end)

	t.test("alone there is no share", function()
		local state = Returns.New(CONFIG)
		for round = 1, 3 do
			take(state, { 1 }, 0, round * 100)
		end
		expect.equal(state.reserve, 0)
		expect.equal(state.triggered[1], nil)
	end)

	t.test("only Return and Rejoin start a way back; Mark still never revives", function()
		local r = Expedition.NewRoster()
		for id = 1, 3 do
			Expedition.Admit(r, id, `p{id}`, 4)
			Expedition.Mark(r, id, "Alive")
		end
		expect.falsy(Expedition.Return(r, 1)) -- alive
		Expedition.Mark(r, 1, "Dead")
		expect.falsy(Expedition.Mark(r, 1, "Alive"))
		expect.falsy(Expedition.Mark(r, 1, "Returning"))
		expect.truthy(Expedition.Return(r, 1))
		expect.falsy(Expedition.Return(r, 1)) -- once
		expect.truthy(Expedition.Mark(r, 1, "Alive")) -- the body came
		expect.falsy(Expedition.Rejoin(r, 2)) -- never left
		Expedition.Mark(r, 2, "Dead")
		Expedition.Leave(r, 2)
		expect.falsy(Expedition.Return(r, 2)) -- gone: nobody to bring back
		expect.truthy(Expedition.Rejoin(r, 2))
		expect.equal(r.entries[2].status, "Dead") -- leaving does not undo a death
		Expedition.Leave(r, 3)
		expect.truthy(Expedition.Rejoin(r, 3))
		expect.equal(r.entries[3].status, "Returning")
		expect.falsy(Expedition.Rejoin(r, 3))
		Expedition.Leave(r, 3) -- leaving again before the body came
		expect.equal(r.entries[3].status, "Dead")
		expect.falsy(Expedition.Rejoin(r, 99))
	end)

	t.test("a wipe with a return coming is not the end; without one it is", function()
		local function decide(statuses: { string }, returnable: boolean, departure: number?): string?
			local r = Expedition.NewRoster()
			for i, status in statuses do
				Expedition.Admit(r, i, `p{i}`, 4)
				r.entries[i].status = status :: any
			end
			return Expedition.Decide(r, {
				phase = "Expedition",
				now = 99,
				deadline = 0,
				players = #statuses,
				cap = 4,
				departure = departure,
				extractable = false,
				returnable = returnable,
			})
		end
		expect.equal(decide({ "Dead", "Dead" }, true), nil)
		expect.equal(decide({ "Dead", "Dead" }, false), "Results")
		expect.equal(decide({ "Returning", "Dead" }, false), nil) -- a body is on its way
		expect.equal(decide({ "Dead", "Dead" }, true, 50), "Cancel") -- never leaves with nobody aboard
		expect.equal(decide({ "Left", "Left" }, false), "Reset")
	end)

	t.test("nobody leaves while a body is on its way", function()
		local r = Expedition.NewRoster()
		for id = 1, 2 do
			Expedition.Admit(r, id, `p{id}`, 4)
			Expedition.Mark(r, id, "Alive")
		end
		local lift = { vaultOpen = true, carrier = 1, aboard = { true } }
		Expedition.Mark(r, 2, "Dead")
		expect.equal(Expedition.Eligibility(r, lift), nil)
		Expedition.Return(r, 2)
		expect.equal(Expedition.Eligibility(r, lift), "aboard")
	end)
end
