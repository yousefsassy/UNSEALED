--!strict
-- Contract: a key may make `burst` calls at once, then gains `perSecond` calls per second, never above `burst`.
-- Keys are independent; Forget restores a full bucket; invalid limits are refused.
local ServerScriptService = game:GetService("ServerScriptService")

local RateLimit = require(ServerScriptService.Server.RateLimit)

return function(t: any)
	local expect = t.expect

	local function make(burst: number, perSecond: number)
		local clock = { now = 0 }
		local limiter = RateLimit.new(burst, perSecond, function()
			return clock.now
		end)
		return limiter, clock
	end

	-- Allows exactly `burst` calls in the same instant, then refuses.
	t.test("allows a burst then refuses", function()
		local limiter = make(3, 1)
		expect.truthy(limiter:Allow("a"))
		expect.truthy(limiter:Allow("a"))
		expect.truthy(limiter:Allow("a"))
		expect.falsy(limiter:Allow("a"))
	end)

	-- One second at 2/s refills two calls.
	t.test("refills at perSecond", function()
		local limiter, clock = make(2, 2)
		limiter:Allow("a")
		limiter:Allow("a")
		expect.falsy(limiter:Allow("a"))
		clock.now = 1
		expect.truthy(limiter:Allow("a"))
		expect.truthy(limiter:Allow("a"))
		expect.falsy(limiter:Allow("a"))
	end)

	-- A long idle period never stores more than `burst`.
	t.test("caps refill at burst", function()
		local limiter, clock = make(2, 10)
		limiter:Allow("a")
		clock.now = 100
		expect.truthy(limiter:Allow("a"))
		expect.truthy(limiter:Allow("a"))
		expect.falsy(limiter:Allow("a"))
	end)

	-- Spending one key's tokens does not affect another key.
	t.test("keys are independent", function()
		local limiter = make(1, 1)
		expect.truthy(limiter:Allow("a"))
		expect.falsy(limiter:Allow("a"))
		expect.truthy(limiter:Allow("b"))
	end)

	-- Forget gives the key a full bucket again.
	t.test("forget resets a key", function()
		local limiter = make(1, 1)
		limiter:Allow("a")
		limiter:Forget("a")
		expect.truthy(limiter:Allow("a"))
	end)

	-- Spamming 50 calls in one instant passes only `burst` of them.
	t.test("spam passes only the burst", function()
		local limiter = make(5, 2)
		local passed = 0
		for _ = 1, 50 do
			if limiter:Allow("a") then
				passed += 1
			end
		end
		expect.equal(passed, 5)
	end)

	-- A zero burst or rate is a configuration error.
	t.test("rejects invalid limits", function()
		expect.throws(function()
			RateLimit.new(0, 1)
		end)
		expect.throws(function()
			RateLimit.new(1, 0)
		end)
	end)
end
