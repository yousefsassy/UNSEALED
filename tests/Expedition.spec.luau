--!strict
-- Contract: src/server/Expedition.luau header (round rules for RoundService) and Config/Round.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Round = require(ReplicatedStorage.Shared.Config.Round)
local Expedition = require(ServerScriptService.Server.Expedition)

return function(t: any)
	local expect = t.expect

	local function roster(statuses: { string }): any
		local r = Expedition.NewRoster()
		for i, status in statuses do
			Expedition.Admit(r, i, `p{i}`, 4)
			r.entries[i].status = status
		end
		return r
	end

	local function decide(r: any, phase: string, step: string?, now: number, players: number?): string?
		return Expedition.Decide(r, {
			phase = phase :: any,
			step = step :: any,
			now = now,
			deadline = 10,
			players = players or 1,
			cap = 4,
		})
	end

	-- An Expedition decision with a departure countdown (departure 10) and the tick's eligibility result.
	local function depart(r: any, now: number, extractable: boolean): string?
		return Expedition.Decide(r, {
			phase = "Expedition",
			now = now,
			deadline = 0,
			players = 1,
			cap = 4,
			departure = 10,
			extractable = extractable,
		})
	end

	-- A way out that needs the evidence: who carries it, and who is aboard (or on the road).
	local function exit(carrier: number?, aboard: { number }, locked: string?): any
		local set = {}
		for _, id in aboard do
			set[id] = true
		end
		return { locked = locked, cargo = true, carrier = carrier, aboard = set }
	end

	t.test("only the lifecycle transitions are allowed", function()
		for _, pair in
			{
				{ "Idle", "Resetting" },
				{ "Idle", "Preparing" },
				{ "Resetting", "Preparing" },
				{ "Resetting", "Idle" },
				{ "Preparing", "Expedition" },
				{ "Preparing", "Resetting" },
				{ "Expedition", "Results" },
				{ "Expedition", "Resetting" },
				{ "Results", "Resetting" },
			}
		do
			expect.truthy(Expedition.CanTransition(pair[1] :: any, pair[2] :: any))
		end
		for _, pair in
			{
				{ "Idle", "Expedition" },
				{ "Idle", "Results" },
				{ "Preparing", "Results" },
				{ "Results", "Preparing" },
				{ "Results", "Expedition" },
				{ "Expedition", "Preparing" },
			}
		do
			expect.falsy(Expedition.CanTransition(pair[1] :: any, pair[2] :: any))
		end
	end)

	t.test("admission caps the roster and never admits a user twice", function()
		local r = Expedition.NewRoster()
		for id = 1, 4 do
			expect.truthy(Expedition.Admit(r, id, `p{id}`, 4))
		end
		expect.falsy(Expedition.Admit(r, 5, "p5", 4))
		local s = Expedition.NewRoster()
		expect.truthy(Expedition.Admit(s, 1, "p1", 4))
		Expedition.Leave(s, 1)
		expect.falsy(Expedition.Admit(s, 1, "p1", 4)) -- a rejoin waits for the next expedition
		expect.equal(s.entries[1].status, "Left")
		expect.equal(#s.order, 1)
	end)

	t.test("statuses only move forward; death and failure are final", function()
		local r = roster({ "Pending" })
		expect.falsy(Expedition.Mark(r, 1, "Dead")) -- never deployed: cannot die
		expect.truthy(Expedition.Mark(r, 1, "Alive"))
		expect.falsy(Expedition.Mark(r, 1, "Pending"))
		expect.truthy(Expedition.Mark(r, 1, "Dead"))
		expect.falsy(Expedition.Mark(r, 1, "Alive")) -- no revival within an expedition
		expect.falsy(Expedition.Mark(r, 99, "Alive")) -- unknown user
		local f = roster({ "Failed" })
		expect.falsy(Expedition.Mark(f, 1, "Alive")) -- a late spawn cannot deploy a failed agent
	end)

	t.test("a first body that fails gets exactly one more try; a return that fails is owed", function()
		local r = roster({ "Pending", "Alive" })
		expect.equal(Expedition.NoBody(r, 1), "Returning")
		expect.equal(decide(r, "Preparing", "Spawn", 5), "Start") -- the others do not wait for it
		expect.equal(Expedition.Outcome(r), nil)
		expect.equal(Expedition.NoBody(r, 1), "Failed")
		expect.equal(Expedition.NoBody(r, 1), nil) -- no third try
		expect.falsy(Expedition.Return(r, 1))
		expect.equal(Expedition.NoBody(r, 2), nil) -- a living agent has a body
		-- the second try works: from then on it is an agent like any other
		local again = roster({ "Pending", "Alive" })
		Expedition.NoBody(again, 1)
		again.entries[1].retry = nil -- RoundService accept()
		expect.truthy(Expedition.Mark(again, 1, "Alive"))
		Expedition.Mark(again, 1, "Dead")
		Expedition.Return(again, 1)
		expect.equal(Expedition.NoBody(again, 1), "Dead")
		-- whoever leaves during the second try comes back dead; a return that fails is owed to them too
		local left = roster({ "Pending", "Alive" })
		Expedition.NoBody(left, 1)
		Expedition.Leave(left, 1)
		expect.truthy(Expedition.Rejoin(left, 1))
		expect.truthy(Expedition.Return(left, 1))
		expect.equal(Expedition.NoBody(left, 1), "Dead")
		-- nobody has a body: the expedition starts over at once, as before
		local alone = roster({ "Pending" })
		Expedition.NoBody(alone, 1)
		expect.equal(decide(alone, "Preparing", "Spawn", 5), "Reset")
	end)

	t.test("leaving: pending and alive become Left, the dead stay Dead", function()
		local r = roster({ "Pending", "Alive", "Dead", "Failed" })
		for id = 1, 4 do
			Expedition.Leave(r, id)
		end
		expect.equal(r.entries[1].status, "Left")
		expect.equal(r.entries[2].status, "Left")
		expect.equal(r.entries[3].status, "Dead")
		expect.equal(r.entries[4].status, "Failed")
		for id = 1, 4 do
			expect.falsy(r.entries[id].connected)
		end
	end)

	t.test("outcome: alive continues, a watched wipe fails, nobody left abandons", function()
		expect.equal(Expedition.Outcome(roster({ "Alive", "Dead" })), nil)
		expect.equal(Expedition.Outcome(roster({ "Dead", "Left" })), "Failed")
		local gone = roster({ "Dead", "Dead" })
		Expedition.Leave(gone, 1)
		expect.equal(Expedition.Outcome(gone), "Failed")
		Expedition.Leave(gone, 2)
		expect.equal(Expedition.Outcome(gone), "Abandoned")
		expect.equal(Expedition.Outcome(roster({ "Left", "Failed" })), "Abandoned")
		expect.equal(Expedition.Outcome(Expedition.NewRoster()), "Abandoned")
	end)

	t.test("idle opens admission on the prepared expedition only when someone is connected", function()
		local r = Expedition.NewRoster()
		expect.equal(decide(r, "Idle", nil, 0, 0), nil)
		expect.equal(decide(r, "Idle", nil, 0, 1), "Admit")
		expect.equal(decide(r, "Resetting", nil, 0, 1), "Reset")
	end)

	t.test("a departure during open admission frees the slot; nothing else is withdrawn", function()
		local r = Expedition.NewRoster()
		for id = 1, 4 do
			Expedition.Admit(r, id, `p{id}`, 4)
		end
		expect.falsy(Expedition.Admit(r, 5, "p5", 4))
		expect.truthy(Expedition.Withdraw(r, 2))
		expect.equal(#r.order, 3)
		expect.equal(r.entries[2], nil)
		expect.equal(table.find(r.order, 2), nil)
		expect.truthy(Expedition.Admit(r, 5, "p5", 4)) -- the freed slot is usable
		expect.truthy(Expedition.Admit(Expedition.NewRoster(), 2, "p2", 4))
		expect.falsy(Expedition.Withdraw(r, 99)) -- unknown
		Expedition.Mark(r, 1, "Alive")
		expect.falsy(Expedition.Withdraw(r, 1)) -- only Pending: a deployed agent stays on the roster
		expect.equal(r.entries[1].status, "Alive")
	end)

	t.test("leaving: a usable way out, a living carrier of the evidence, every living agent aboard", function()
		local r = roster({ "Alive", "Alive" })
		expect.equal(Expedition.Eligibility(r, exit(1, { 1, 2 })), nil)
		expect.equal(Expedition.Eligibility(r, exit(1, { 1, 2 }, "sealed")), "sealed")
		expect.equal(Expedition.Eligibility(r, exit(nil, { 1, 2 })), "cargo") -- not taken, or dropped
		expect.equal(Expedition.Eligibility(r, exit(99, { 1, 2 })), "cargo") -- not a participant
		expect.equal(Expedition.Eligibility(r, exit(1, { 1 })), "aboard") -- a teammate outside
		expect.equal(Expedition.Eligibility(r, exit(1, { 2 })), "aboard") -- the carrier outside
		expect.equal(Expedition.Eligibility(Expedition.NewRoster(), exit(1, {})), "cargo")
	end)

	t.test("leaving without cargo: the way down asks for everyone alone, and for at least one", function()
		local down: any = { cargo = false, aboard = { [1] = true } }
		local r = roster({ "Alive", "Alive" })
		expect.equal(Expedition.Eligibility(r, down), "aboard")
		expect.equal(table.concat(Expedition.Missing(r, down.aboard), ","), r.entries[2].name)
		down.aboard[2] = true
		expect.equal(Expedition.Eligibility(r, down), nil)
		expect.equal(#Expedition.Missing(r, down.aboard), 0)
		expect.equal(Expedition.Eligibility(roster({ "Dead" }), down), "aboard") -- never an empty car
		r.entries[2].status = "Returning"
		expect.equal(Expedition.Eligibility(r, down), "aboard") -- a body on its way holds everybody up
		expect.equal(#Expedition.Missing(r, down.aboard), 1)
	end)

	t.test("the dead, the failed and the departed never block extraction; a dead carrier does", function()
		local r = roster({ "Alive", "Dead", "Failed", "Alive" })
		Expedition.Leave(r, 4)
		expect.equal(Expedition.Eligibility(r, exit(1, { 1 })), nil)
		expect.equal(Expedition.Eligibility(r, exit(2, { 1 })), "cargo")
		expect.equal(Expedition.Eligibility(r, exit(4, { 1 })), "cargo")
	end)

	t.test("countdown: eligibility loss cancels at once, the lift leaves at the departure time", function()
		local r = roster({ "Alive" })
		expect.equal(depart(r, 5, true), nil)
		expect.equal(depart(r, 10, true), "Extract")
		expect.equal(depart(r, 5, false), "Cancel")
		expect.equal(depart(r, 10, false), "Cancel") -- a stale countdown never finalizes
		expect.equal(decide(r, "Expedition", nil, 99), nil) -- no countdown: nothing
	end)

	t.test("a wipe or an abandonment wins over a pending departure", function()
		expect.equal(depart(roster({ "Dead", "Failed" }), 10, true), "Results")
		local gone = roster({ "Dead" })
		Expedition.Leave(gone, 1)
		expect.equal(depart(gone, 10, true), "Reset")
	end)

	t.test("extraction is final: extracted agents cannot die or leave the record", function()
		local r = roster({ "Alive", "Dead" })
		expect.truthy(Expedition.Mark(r, 1, "Extracted"))
		expect.falsy(Expedition.Mark(r, 1, "Dead"))
		expect.falsy(Expedition.Mark(r, 1, "Alive"))
		expect.falsy(Expedition.Mark(r, 2, "Extracted")) -- the dead stay dead
		Expedition.Leave(r, 1)
		expect.equal(r.entries[1].status, "Extracted")
		expect.equal(Expedition.Count(r, "Extracted"), 1)
	end)

	t.test("admission closes at the deadline or a full roster, and abandons when empty", function()
		expect.equal(decide(roster({ "Pending" }), "Preparing", "Admit", 5), nil)
		expect.equal(decide(roster({ "Pending" }), "Preparing", "Admit", 10), "Spawn")
		expect.equal(decide(roster({ "Pending", "Pending", "Pending", "Pending" }), "Preparing", "Admit", 1), "Spawn")
		expect.equal(decide(roster({ "Pending" }), "Preparing", "Admit", 1, 0), "Reset")
	end)

	t.test("spawning waits for every pending agent until the deadline", function()
		expect.equal(decide(roster({ "Alive", "Pending" }), "Preparing", "Spawn", 5), nil)
		expect.equal(decide(roster({ "Alive", "Pending" }), "Preparing", "Spawn", 10), "Timeout")
		expect.equal(decide(roster({ "Alive", "Failed" }), "Preparing", "Spawn", 5), "Start")
		expect.equal(decide(roster({ "Failed", "Left" }), "Preparing", "Spawn", 5), "Reset")
	end)

	t.test("a death or departure while preparing never produces results", function()
		expect.equal(decide(roster({ "Dead" }), "Preparing", "Spawn", 5), "Reset")
		expect.equal(decide(roster({ "Dead", "Left" }), "Preparing", "Spawn", 5), "Reset")
	end)

	t.test("expedition: a wipe goes to results, an abandoned one resets", function()
		expect.equal(decide(roster({ "Alive", "Dead" }), "Expedition", nil, 99), nil)
		expect.equal(decide(roster({ "Dead", "Failed" }), "Expedition", nil, 99), "Results")
		local gone = roster({ "Dead", "Left" })
		Expedition.Leave(gone, 1)
		expect.equal(decide(gone, "Expedition", nil, 99), "Reset")
	end)

	t.test("results last until the deadline unless everyone leaves", function()
		local r = roster({ "Dead" })
		expect.equal(decide(r, "Results", nil, 5), nil)
		expect.equal(decide(r, "Results", nil, 10), "Reset")
		expect.equal(decide(r, "Results", nil, 5, 0), "Reset")
	end)

	t.test("admission window: long from idle, short after, backing off after failed starts", function()
		expect.equal(Expedition.AdmitTime(true, 3, Round), Round.AdmitFirst)
		expect.equal(Expedition.AdmitTime(false, 0, Round), Round.AdmitNext)
		expect.equal(Expedition.AdmitTime(false, 1, Round), Round.AdmitNext + Round.FailedStartBackoff)
		expect.equal(Expedition.AdmitTime(false, 100, Round), Round.AdmitNext + Round.FailedStartBackoffMax)
	end)

	t.test("the results snapshot is frozen and unaffected by later roster changes", function()
		local r = roster({ "Dead", "Alive" })
		local snapshot = Expedition.Snapshot(r, "Failed", 3, 42)
		Expedition.Mark(r, 2, "Dead")
		Expedition.Leave(r, 1)
		expect.truthy(table.isfrozen(snapshot))
		expect.truthy(table.isfrozen(snapshot.agents))
		expect.truthy(table.isfrozen(snapshot.agents[1]))
		expect.equal(snapshot.agents[2].status, "Alive")
		expect.truthy(snapshot.agents[1].connected)
		expect.equal(snapshot.epoch, 3)
		expect.equal(snapshot.duration, 42)
		expect.throws(function()
			(snapshot :: any).outcome = "Extracted"
		end)
		expect.equal(snapshot.cargo, nil)
	end)

	t.test("a death stays recorded when the agent disconnects before the results", function()
		local r = roster({ "Alive", "Alive" })
		expect.truthy(Expedition.Mark(r, 1, "Dead"))
		Expedition.Leave(r, 1)
		expect.falsy(Expedition.Mark(r, 1, "Left")) -- Dead is final
		expect.truthy(Expedition.Mark(r, 2, "Extracted"))
		Expedition.Leave(r, 2) -- Extracted is final too; only the connection changes
		local snapshot =
			Expedition.Snapshot(r, "Success", 5, 60, { id = "a", name = "A", rarity = "Rare", carrier = 2 })
		expect.equal(snapshot.agents[1].status, "Dead")
		expect.falsy(snapshot.agents[1].connected)
		expect.equal(snapshot.agents[2].status, "Extracted")
		expect.equal((snapshot.cargo :: any).carrier, snapshot.agents[2].userId)
	end)

	t.test("a success snapshot freezes the evidence's carrier, an optional artifact and the personnel", function()
		local r = roster({ "Extracted", "Dead" })
		local cargo = { id = "a", name = "A", rarity = "Rare", carrier = 1 }
		local run = { id = "run-1", facts = { "escaped" }, returns = 0, carrier = 1 }
		expect.equal(Expedition.Snapshot(r, "Success", 4, 300, nil, run).cargo, nil)
		local snapshot = Expedition.Snapshot(r, "Success", 4, 300, cargo, run)
		run.carrier = 2
		expect.equal((snapshot.run :: any).carrier, 1)
		cargo.id = "changed"
		expect.equal(snapshot.outcome, "Success")
		expect.equal((snapshot.cargo :: any).id, "a")
		expect.equal((snapshot.cargo :: any).carrier, 1)
		expect.truthy(table.isfrozen(snapshot.cargo :: any))
		expect.equal(snapshot.agents[1].status, "Extracted")
		expect.equal(snapshot.agents[2].status, "Dead")
		expect.throws(function()
			(snapshot.cargo :: any).carrier = 2
		end)
	end)

	t.test("the run record is frozen with the results and stays out of a record without one", function()
		local run = { id = "run-1", facts = { "duet" }, escape = "Venting", returns = 2 }
		local snapshot: any = Expedition.Snapshot(roster({ "Dead" }), "Failed", 1, 10, nil, run)
		run.returns = 9
		table.insert(run.facts, "evidence")
		expect.equal(snapshot.run.id, "run-1")
		expect.equal(snapshot.run.returns, 2)
		expect.equal(#snapshot.run.facts, 1)
		expect.truthy(table.isfrozen(snapshot.run))
		expect.truthy(table.isfrozen(snapshot.run.facts))
		expect.equal(Expedition.Snapshot(roster({ "Dead" }), "Failed", 1, 10).run, nil)
	end)

	t.test("subsystem seeds are deterministic, distinct and in range", function()
		local a = Expedition.Derive(123456, "loot")
		expect.equal(a, Expedition.Derive(123456, "loot"))
		expect.truthy(a ~= Expedition.Derive(123456, "electrical"))
		expect.truthy(a ~= Expedition.Derive(123457, "loot"))
		for _, seed in { 1, 2 ^ 31 - 1, 987654321 } do
			for _, name in { "loot", "electrical", "listener" } do
				local value = Expedition.Derive(seed, name)
				expect.truthy(value >= 1 and value <= 2 ^ 31 - 1 and value % 1 == 0)
			end
		end
	end)
end
