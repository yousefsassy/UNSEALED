--!strict
-- Contract: src/shared/Debrief.luau (debrief text) over the record RoundService replicates (Expedition.Snapshot as
-- JSON in Workspace Results). Records are built by the real Snapshot and sent through a JSON round trip.
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Debrief = require(ReplicatedStorage.Shared.Debrief)
local Expedition = require(ServerScriptService.Server.Expedition)

return function(t: any)
	local expect = t.expect

	local function record(statuses: { string }, outcome: string, cargo: any?, left: { number }?, carrier: number?): any
		local r = Expedition.NewRoster()
		for i, status in statuses do
			Expedition.Admit(r, -i, `Agent{i}`, 4) -- Studio test players have negative ids
			r.entries[-i].status = status :: any
		end
		for _, i in left or {} do
			Expedition.Leave(r, -i)
		end
		local run = if carrier then { id = "x", facts = {}, returns = 0, carrier = carrier } else nil
		local snapshot = Expedition.Snapshot(r, outcome :: any, 7, 461.8, cargo, run)
		return HttpService:JSONDecode(HttpService:JSONEncode(snapshot))
	end

	local function row(view: any, key: string): string?
		for _, pair in view.rows do
			if pair[1] == key then
				return pair[2]
			end
		end
		return nil
	end

	t.test("clock and serial formats", function()
		expect.equal(Debrief.Clock(0), "00:00")
		expect.equal(Debrief.Clock(59.9), "00:59")
		expect.equal(Debrief.Clock(461.8), "07:41")
		expect.equal(Debrief.Clock(3725), "62:05")
		expect.equal(Debrief.Clock(-3), "00:00")
		expect.equal(Debrief.Serial(7), "0007")
		expect.equal(Debrief.Serial(12345), "12345")
	end)

	t.test("success: the evidence and its carrier by user id, the artifact, statuses and personnel", function()
		local cargo = { id = "x", name = "Hollow Compass", rarity = "Rare", carrier = -1 }
		local view = Debrief.Build(record({ "Extracted", "Extracted", "Dead" }, "Success", cargo, nil, -2)) :: any
		expect.truthy(view)
		expect.truthy(view.success)
		expect.equal(view.serial, "0007")
		expect.equal(view.outcome, "EXTRACTION COMPLETE")
		expect.equal(row(view, "DURATION"), "07:41")
		expect.equal(row(view, "EVIDENCE"), "RECOVERED")
		expect.equal(row(view, "ARTIFACT"), "HOLLOW COMPASS · CLASS RARE")
		expect.equal(row(view, "CARRIER"), "Agent2")
		expect.equal(row(view, "PERSONNEL RECOVERED"), "2 / 3")
		expect.equal(view.agents[1][2], "EXTRACTED")
		expect.equal(view.agents[3][1], "Agent3")
		expect.equal(view.agents[3][2], "KIA")
	end)

	t.test("success without an artifact is a success", function()
		local view = Debrief.Build(record({ "Extracted" }, "Success", nil, nil, -1)) :: any
		expect.truthy(view.success)
		expect.equal(row(view, "EVIDENCE"), "RECOVERED")
		expect.equal(row(view, "ARTIFACT"), "NOT RECOVERED")
	end)

	t.test("failure discloses no loot and has no carrier", function()
		local view = Debrief.Build(record({ "Dead", "Dead" }, "Failed")) :: any
		expect.falsy(view.success)
		expect.equal(view.outcome, "EXPEDITION FAILED")
		expect.equal(row(view, "EVIDENCE"), "NOT RECOVERED")
		expect.equal(row(view, "ARTIFACT"), "NOT RECOVERED")
		expect.equal(row(view, "CARRIER"), nil)
		expect.equal(row(view, "PERSONNEL RECOVERED"), "0 / 2")
	end)

	t.test(
		"a death stays KIA after a disconnect; a departure is DISCONNECTED; a failed spawn is not deployed",
		function()
			local view = Debrief.Build(record({ "Dead", "Alive", "Failed" }, "Failed", nil, { 1, 2 })) :: any
			expect.equal(view.agents[1][2], "KIA")
			expect.equal(view.agents[2][2], "DISCONNECTED")
			expect.equal(view.agents[3][2], "NOT DEPLOYED")
			expect.equal(row(view, "PERSONNEL RECOVERED"), "0 / 2")
		end
	)

	t.test("returns used are shown when the record has them", function()
		local r = Expedition.NewRoster()
		Expedition.Admit(r, 1, "Agent1", 4)
		local snapshot = Expedition.Snapshot(r, "Failed", 7, 1, nil, { id = "x", facts = {}, returns = 3 })
		local view = Debrief.Build(HttpService:JSONDecode(HttpService:JSONEncode(snapshot))) :: any
		expect.equal(row(view, "RETURNS USED"), "3")
		expect.equal(row(Debrief.Build(record({ "Dead" }, "Failed")), "RETURNS USED"), nil)
	end)

	t.test("malformed or missing records build nothing", function()
		expect.equal(Debrief.Build(nil), nil)
		expect.equal(Debrief.Build("x"), nil)
		expect.equal(Debrief.Build({ epoch = 1, duration = 2 }), nil)
		expect.equal(Debrief.Status("Alive"), "UNACCOUNTED")
	end)
end
