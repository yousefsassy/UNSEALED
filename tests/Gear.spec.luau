--!strict
-- Contract: src/server/Gear.luau (flashlight ownership, the battery in it, spares).
local ServerScriptService = game:GetService("ServerScriptService")

local Gear = require(ServerScriptService.Server.Gear)

local CONFIG = { Life = 100, Start = 30, MaxSpares = 2 }

return function(t: any)
	local expect = t.expect

	t.test("nobody arrives with a light, and none can be lit before it is found", function()
		local gear = Gear.New()
		expect.equal(Gear.Light(gear, CONFIG), "nolight")
		expect.equal(Gear.Take(gear, "BatteryA", CONFIG), nil)
		expect.equal(Gear.Light(gear, CONFIG), "nolight") -- a battery alone lights nothing
		expect.equal(gear.spares, 1)
		expect.equal(Gear.Take(gear, "Flashlight", CONFIG), nil)
		expect.equal(Gear.Light(gear, CONFIG), nil)
		expect.equal(gear.charge, 30) -- the battery it was found with
		expect.equal(gear.spares, 1)
	end)

	t.test("a spot gives one player one thing, and a full pocket leaves the battery where it is", function()
		local gear = Gear.New()
		expect.equal(Gear.Take(gear, "BatteryA", CONFIG), nil)
		expect.equal(Gear.Take(gear, "BatteryA", CONFIG), "taken")
		expect.equal(Gear.Take(gear, "BatteryB", CONFIG), nil)
		expect.equal(Gear.Take(gear, "BatteryC", CONFIG), "full")
		expect.equal(gear.spares, 2)
		Gear.Take(gear, "Flashlight", CONFIG)
		expect.equal(Gear.Take(gear, "Flashlight", CONFIG), "taken") -- no second free charge
		Gear.Drain(gear, 30)
		Gear.Light(gear, CONFIG)
		expect.equal(Gear.Take(gear, "BatteryC", CONFIG), nil) -- still there once there is room
		expect.equal(Gear.Take(Gear.New(), "BatteryA", CONFIG), nil) -- and a teammate has their own
	end)

	t.test("the battery runs out once, and lighting an empty one loads a spare", function()
		local gear = Gear.New()
		Gear.Take(gear, "Flashlight", CONFIG)
		Gear.Take(gear, "BatteryA", CONFIG)
		expect.falsy(Gear.Drain(gear, 29))
		expect.truthy(Gear.Drain(gear, 5))
		expect.equal(gear.charge, 0)
		expect.falsy(Gear.Drain(gear, 5)) -- went out once
		expect.equal(Gear.Light(gear, CONFIG), nil)
		expect.equal(gear.charge, 100)
		expect.equal(gear.spares, 0)
		expect.equal(Gear.Light(gear, CONFIG), nil) -- switching it off and on costs nothing
		expect.equal(gear.charge, 100)
		Gear.Drain(gear, 1000)
		expect.equal(Gear.Light(gear, CONFIG), "flat")
	end)

	t.test("death leaves the spares behind, not the flashlight or its charge", function()
		local gear = Gear.New()
		Gear.Take(gear, "Flashlight", CONFIG)
		Gear.Take(gear, "BatteryA", CONFIG)
		Gear.Take(gear, "BatteryB", CONFIG)
		expect.equal(Gear.Drop(gear), 2)
		expect.equal(Gear.Drop(gear), 0) -- once
		expect.truthy(gear.light)
		expect.equal(gear.charge, 30)
		expect.equal(Gear.Take(gear, "BatteryA", CONFIG), "taken") -- dying does not refill the station
	end)

	t.test("a pile on the ground is shared out, never multiplied", function()
		local first, second = Gear.New(), Gear.New()
		Gear.Take(first, "BatteryA", CONFIG)
		expect.equal(Gear.Add(first, 2, CONFIG), 1) -- only one fits
		expect.equal(Gear.Add(first, 1, CONFIG), 0)
		expect.equal(Gear.Add(second, 1, CONFIG), 1)
		expect.equal(first.spares + second.spares, 3)
	end)
end
