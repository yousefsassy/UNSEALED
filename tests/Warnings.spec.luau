--!strict
-- Contract: docs/m8_c1a/ACCEPTANCE_NOTES_088B.md section 2. Players are plain tables; time is explicit.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Config = require(ReplicatedStorage.Shared.Config.Mourner)
local Warnings = require(ServerScriptService.Server.Warnings)

return function(t: any)
	local expect = t.expect
	local alice, bob = {}, {}
	local LEAD, WAIT = Config.Cues.Warning.Lead, Config.Cues.Warning.Wait

	local function fresh(): any
		return Warnings.new(Config.Cues, Config.Allowance)
	end

	local function near(a: number, b: number)
		expect.truthy(math.abs(a - b) < 1e-6)
	end

	t.test("an answer in time starts the full lead", function()
		local w = fresh()
		local entry = Warnings.Send(w, "Warning", alice, 100)
		expect.equal(Warnings.Answer(w, alice, entry.id, 100.4), nil)
		near(entry.due, 100.4 + LEAD)
		expect.falsy(Warnings.Confirmed(w, entry, 100.4 + LEAD - 0.01))
		expect.truthy(Warnings.Confirmed(w, entry, 100.4 + LEAD))
	end)

	t.test("no answer: due after the wait and the lead, and never confirmed", function()
		local w = fresh()
		local entry = Warnings.Send(w, "Warning", alice, 100)
		near(entry.due, 100 + WAIT + LEAD)
		expect.falsy(Warnings.Confirmed(w, entry, 1000))
	end)

	t.test("a late answer still gets the full lead, once in a while", function()
		local w = fresh()
		local entry = Warnings.Send(w, "Warning", alice, 100)
		expect.equal(Warnings.Answer(w, alice, entry.id, 102.5), nil)
		near(entry.due, 102.5 + LEAD)
		expect.truthy(Warnings.Confirmed(w, entry, entry.due))
	end)

	t.test(
		"answering late on purpose runs dry: the total gain is bounded, and the shortened lead is not confirmed",
		function()
			local w = fresh()
			local gained, unconfirmed = 0, 0
			for i = 1, 20 do
				local at = i * 100
				local entry = Warnings.Send(w, "Warning", alice, at)
				Warnings.Answer(w, alice, entry.id, at + 3.9)
				gained += entry.due - (at + WAIT + LEAD)
				if not Warnings.Confirmed(w, entry, entry.due) then
					unconfirmed += 1
				end
			end
			near(gained, Config.Allowance)
			expect.equal(unconfirmed, 19)
		end
	)

	t.test("one player's allowance is not another's", function()
		local w = fresh()
		w.spent[alice] = Config.Allowance
		local entry = Warnings.Send(w, "Warning", bob, 0)
		Warnings.Answer(w, bob, entry.id, 2)
		near(entry.due, 2 + LEAD)
	end)

	t.test("wrong answers change nothing", function()
		local w = fresh()
		local entry = Warnings.Send(w, "Warning", alice, 100)
		local due = entry.due
		expect.equal(Warnings.Answer(w, alice, entry.id + 1, 100.1), "unknown")
		expect.equal(Warnings.Answer(w, bob, entry.id, 100.1), "notyours")
		expect.equal(Warnings.Answer(w, alice, entry.id, due), "late")
		near(entry.due, due)
		expect.equal(entry.answeredAt, nil)
		expect.equal(Warnings.Answer(w, alice, entry.id, 100.2), nil)
		expect.equal(Warnings.Answer(w, alice, entry.id, 100.3), "twice")
		near(entry.due, 100.2 + LEAD)
	end)

	t.test("a closed cue can no longer be answered", function()
		local w = fresh()
		local entry = Warnings.Send(w, "Warning", alice, 100)
		Warnings.Close(w, entry)
		expect.equal(Warnings.Answer(w, alice, entry.id, 100.1), "unknown")
	end)

	t.test("no cue is ever due before its lead, whenever and however it is answered", function()
		local rng = Random.new(3)
		for kind, rule in Config.Cues do
			for _ = 1, 200 do
				local w = fresh()
				local entry = Warnings.Send(w, kind, alice, 0)
				local at = rng:NextNumber(0, 6)
				Warnings.Answer(w, alice, entry.id, at)
				expect.truthy(entry.due >= rule.Least - 1e-9)
				expect.truthy(entry.due >= rule.Lead - 1e-9)
				if entry.answeredAt then -- first late answer: always within the allowance
					expect.truthy(entry.due - at >= rule.Lead - 1e-9)
				end
				expect.truthy(entry.due <= math.max(rule.Wait + rule.Lead, rule.Least) + Config.Allowance + 1e-9)
			end
		end
	end)
end
