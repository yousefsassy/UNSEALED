--!strict
-- Contract: src/server/Scenes.luau. How the brain plays them: tests/MournerBrain.spec.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Config = require(ReplicatedStorage.Shared.Config.Mourner)
local Duet = require(ServerScriptService.Server.Duet)
local Melody = require(ReplicatedStorage.Shared.Config.Melody)
local Scenes = require(ServerScriptService.Server.Scenes)

return function(t)
	local expect = t.expect
	local layout = Duet.Layouts()[5]
	local two, three, four = Duet.Performance(layout, 2), Duet.Performance(layout, 3), Duet.Performance(layout, 4)

	t.test("at the window: 25 to 30 seconds, whatever the seed, and the order of the beats varies", function()
		local orders, kinds = {}, 0
		for seed = 1, 300 do
			local scene = Scenes.Window(Random.new(seed), two)
			local stay, order, hums = 0, "", 0
			for i, beat in scene.beats do
				if i > 2 then -- she has arrived
					expect.equal(beat.kind, "Wait")
					stay += beat.time
				end
				hums += if beat.hum then 1 else 0
				order ..= if beat.heeds then "L" elseif beat.glance then "G" elseif beat.slide then "S" else "-"
			end
			expect.truthy(stay >= Config.Scenes.Window.Stay[1] - 1e-6 and stay <= Config.Scenes.Window.Stay[2] + 0.5)
			expect.equal(hums, 1)
			expect.falsy(scene.guarded)
			kinds += if orders[order] then 0 else 1
			orders[order] = true
		end
		expect.equal(kinds, 6)
	end)

	t.test("recognition: two, three, four, then the whole tune; lamp before lock; nothing without a limit", function()
		local scene = Scenes.Recognition(two, three, four)
		local hums, hands, before = {}, {}, 0
		for _, beat in scene.beats do
			if beat.hum then
				table.insert(hums, #beat.hum)
				expect.truthy(beat.kind ~= "Wait" or beat.time > #beat.hum * Melody.NoteTime)
			end
			if beat.hand then
				table.insert(hands, beat.hand)
			end
			expect.truthy((beat.kind == "Wait" and beat.time) or beat.limit)
			before += if #hands < 1 and beat.kind == "Wait" then beat.time else 0
		end
		expect.equal(table.concat(hums, " "), "3 3 4 4")
		expect.equal(table.concat(hands, " "), "hall workroom")
		expect.truthy(before < 15) -- long enough to hear it, short enough for the door
		expect.truthy(scene.guarded)
		expect.equal(scene.most, 90)
	end)

	t.test("in the hut she looks with ordinary eyes", function()
		local scene = Scenes.Hut()
		expect.truthy(scene.curious)
		expect.falsy(scene.guarded)
		expect.equal(scene.beats[3].hand, "repeat")
	end)
end
