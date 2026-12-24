--!strict
-- Contract: src/shared/Ride.luau (tickets and the car's geometry).
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Lift = require(ReplicatedStorage.Shared.Config.Lift)
local Ride = require(ReplicatedStorage.Shared.Ride)

return function(t: any)
	local expect = t.expect
	local LEVELS: { Ride.Level } = { "Top", "Bottom" }

	t.test("a ticket survives the attribute, to the millisecond", function()
		local ticket = { token = 12, swapAt = 1798102722.9063, up = true }
		local read = Ride.Read(Ride.Write(ticket)) :: Ride.Ticket
		expect.equal(read.token, 12)
		expect.truthy(math.abs(read.swapAt - ticket.swapAt) < 0.001)
		expect.equal(read.up, true)
		expect.equal((Ride.Read(Ride.Write({ token = 3, swapAt = 5, up = false })) :: Ride.Ticket).up, false)
	end)

	t.test("anything else is no ticket", function()
		for _, value in { false, 5, "", "1;2", "1;2;3", "x;2;1", "1;nan;1", "1;1.2.3;1", "-1;2;1" } :: { any } do
			expect.equal(Ride.Read(value), nil)
		end
		expect.equal(Ride.Read(nil), nil)
	end)

	t.test("the shift takes a place in one car to the same place in the other, and back", function()
		for _, level in LEVELS do
			local other = Ride.Other(level)
			for index = 1, 4 do
				local seat = Ride.Seat(level, index)
				expect.truthy(Ride.Within(level, seat) and Ride.Aboard(level, seat))
				expect.falsy(Ride.Within(other, seat))
				expect.equal(seat + Ride.Shift(other), Ride.Seat(other, index))
				expect.equal(seat + Ride.Shift(other) + Ride.Shift(level), seat)
			end
		end
	end)

	t.test("aboard means clear of the open door: south above, north below", function()
		local function at(level: Ride.Level, z: number): boolean
			return Ride.Aboard(level, Vector3.new(0, Lift.Floor[level] + 3, z))
		end
		expect.truthy(at("Top", Lift.North + 0.5))
		expect.falsy(at("Top", Lift.South - 0.5))
		expect.falsy(at("Bottom", Lift.North + 0.5))
		expect.truthy(at("Bottom", Lift.South - 0.5))
		expect.falsy(at("Top", Lift.South + 3)) -- outside
		expect.falsy(Ride.Within("Top", Vector3.new(0, Lift.Floor.Top - 1, 12))) -- under the floor
	end)
end
