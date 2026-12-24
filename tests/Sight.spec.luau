--!strict
-- Contract: src/server/Sight.luau, plan R1. She sees all she faces; light carries a body farther, never proves one.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Config = require(ReplicatedStorage.Shared.Config.Mourner).Sight
local Sight = require(ServerScriptService.Server.Sight)

return function(t: any)
	local expect = t.expect

	local function rate(changes: { [string]: any }): number
		local view: any = {
			distance = 20,
			dot = 1,
			share = 1,
			stance = "Walk",
			lens = false,
			lit = false,
			indoors = false,
		}
		for key, value in changes do
			view[key] = value
		end
		return Sight.Rate(view, Config)
	end

	t.test("the range follows what the player does", function()
		for stance, range in { Crouch = 12, Walk = 30, Sprint = 45 } do
			expect.truthy(rate({ stance = stance, distance = range - 0.1 }) > 0)
			expect.equal(rate({ stance = stance, distance = range + 0.1 }), 0)
		end
	end)

	t.test("a flashlight pointing at her shows the person behind it from farther away", function()
		expect.equal(rate({ stance = "Crouch", distance = 60 }), 0)
		expect.truthy(rate({ stance = "Crouch", distance = 60, lens = true }) > 0)
		expect.equal(rate({ distance = 71, lens = true }), 0)
	end)

	t.test("a light with no body in sight adds no certainty", function()
		expect.equal(rate({ share = 0, lens = true, distance = 5 }), 0)
	end)

	t.test("behind her nobody is seen, unless within arm's reach", function()
		expect.equal(rate({ dot = -1, distance = 6 }), 0)
		expect.truthy(rate({ dot = -1, distance = 4 }) > 0)
		expect.equal(rate({ dot = math.cos(math.rad(56)) }), 0)
		expect.truthy(rate({ dot = math.cos(math.rad(54)) }) > 0)
	end)

	t.test("certainty comes sooner the closer and the more of the body she sees", function()
		local range = 30
		expect.truthy(math.abs(1 / rate({ distance = 0 }) - 0.5) < 1e-6)
		expect.truthy(math.abs(1 / rate({ distance = range / 2 }) - 2) < 1e-6)
		expect.truthy(math.abs(1 / rate({ distance = range }) - 4) < 1e-6)
		expect.truthy(rate({ share = 1 / 3 }) < rate({}))
	end)

	t.test("lamp light widens the range", function()
		expect.equal(rate({ distance = 40 }), 0)
		expect.truthy(rate({ distance = 40, lit = true }) > 0)
	end)
end
