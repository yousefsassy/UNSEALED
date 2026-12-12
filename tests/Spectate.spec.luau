--!strict
-- Contract: src/shared/Spectate.luau (spectator target rules, view-sample checks and view replay).
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Spectate = require(ReplicatedStorage.Shared.Spectate)

return function(t: any)
	local expect = t.expect

	t.test("only the dead and the waiting spectate, and only during the expedition", function()
		expect.truthy(Spectate.Active("Expedition", "Dead"))
		expect.truthy(Spectate.Active("Expedition", "Waiting"))
		expect.falsy(Spectate.Active("Expedition", "Alive"))
		expect.falsy(Spectate.Active("Expedition", "Pending"))
		expect.falsy(Spectate.Active("Expedition", nil))
		for _, phase in { "Idle", "Resetting", "Preparing", "Results", nil } do
			expect.falsy(Spectate.Active(phase, "Dead"))
			expect.falsy(Spectate.Active(phase, "Waiting"))
		end
	end)

	t.test("no candidate: nobody to watch, whatever the input", function()
		expect.equal(Spectate.Pick({}, nil, 0), nil)
		expect.equal(Spectate.Pick({}, 5, 1), nil)
		expect.equal(Spectate.Pick({}, 5, -1), nil)
	end)

	t.test("first pick is the lowest id; step 0 keeps a valid target", function()
		expect.equal(Spectate.Pick({ 3, 7, 9 }, nil, 0), 3)
		expect.equal(Spectate.Pick({ 3, 7, 9 }, 7, 0), 7)
		expect.equal(Spectate.Pick({ 4 }, 4, 0), 4)
	end)

	t.test("cycling wraps both ways; a single target stays put", function()
		local ids = { 3, 7, 9 }
		expect.equal(Spectate.Pick(ids, 3, 1), 7)
		expect.equal(Spectate.Pick(ids, 9, 1), 3)
		expect.equal(Spectate.Pick(ids, 3, -1), 9)
		expect.equal(Spectate.Pick(ids, 7, -1), 3)
		expect.equal(Spectate.Pick({ 4 }, 4, 1), 4)
		expect.equal(Spectate.Pick({ 4 }, 4, -1), 4)
		-- a full lap returns to the start
		local id = 3
		for _ = 1, 3 do
			id = Spectate.Pick(ids, id, 1) :: number
		end
		expect.equal(id, 3)
	end)

	t.test("a lost target moves on to the next one after it, wrapping", function()
		expect.equal(Spectate.Pick({ 3, 9 }, 7, 0), 9) -- 7 died or left
		expect.equal(Spectate.Pick({ 3, 7 }, 9, 0), 3) -- the last one went: wrap
		expect.equal(Spectate.Pick({ 3, 9 }, 7, 1), 9) -- a switch pressed as the target was lost
		expect.equal(Spectate.Pick({ 9 }, 7, -1), 9)
		expect.equal(Spectate.Pick({ -2, -1 }, -3, 0), -2) -- Studio test players have negative ids
	end)

	local function near(actual: any, expected: number, tolerance: number?)
		if type(actual) ~= "number" or math.abs(actual - expected) > (tolerance or 1e-6) then
			error(`expected about {expected}, got {tostring(actual)}`, 2)
		end
	end

	t.test("view angles: only finite numbers in range pass", function()
		local nan = 0 / 0
		for _, check in { Spectate.IsFinite, Spectate.IsYaw, Spectate.IsPitch } do
			expect.truthy(check(0))
			for _, bad in { nan, math.huge, -math.huge, "0", true, {}, Vector3.zero } :: { any } do
				expect.falsy(check(bad))
			end
			expect.falsy(check(nil))
		end
		expect.truthy(Spectate.IsYaw(-math.pi))
		expect.truthy(Spectate.IsYaw(select(2, CFrame.Angles(0, math.pi, 0):ToOrientation())))
		expect.falsy(Spectate.IsYaw(3.2))
		expect.truthy(Spectate.IsPitch(math.rad(-80)))
		expect.falsy(Spectate.IsPitch(1.6))
	end)

	t.test("a sample must be newer than the last and near the server clock", function()
		expect.truthy(Spectate.IsFresh(100, 100.1, nil, 2))
		expect.truthy(Spectate.IsFresh(100, 100.1, 99.95, 2))
		expect.falsy(Spectate.IsFresh(100, 100.1, 100, 2)) -- repeated
		expect.falsy(Spectate.IsFresh(100, 100.1, 100.05, 2)) -- reordered
		expect.falsy(Spectate.IsFresh(97, 100, nil, 2)) -- too old
		expect.falsy(Spectate.IsFresh(103, 100, nil, 2)) -- from the future
	end)

	t.test("view replay: none without samples, then interpolated behind the newest", function()
		local track = Spectate.NewTrack()
		expect.equal(Spectate.View(track, 0, 0.1), nil)
		Spectate.Push(track, 10, 0.2, -0.4)
		local yaw, pitch = Spectate.View(track, 0, 0.1)
		near(yaw, 0.2)
		near(pitch, -0.4)
		Spectate.Push(track, 10.2, 0.6, 0.4)
		track.head = 10.1
		yaw, pitch = Spectate.View(track, 0, 0.1)
		near(yaw, 0.4)
		near(pitch, 0)
	end)

	t.test("view replay: yaw takes the short way across a half turn", function()
		local track = Spectate.NewTrack()
		Spectate.Push(track, 10, math.rad(170), 0)
		Spectate.Push(track, 10.2, math.rad(-170), 0)
		track.head = 10.1
		near(Spectate.View(track, 0, 0.1), math.pi)
	end)

	t.test("view replay: late and repeated samples are dropped, and the history is bounded", function()
		local track = Spectate.NewTrack()
		Spectate.Push(track, 10, 0, 0)
		Spectate.Push(track, 10, 1, 1)
		Spectate.Push(track, 9, 1, 1)
		expect.equal(#track.samples, 1)
		for index = 1, 100 do
			Spectate.Push(track, 10 + index, 0, 0)
		end
		expect.truthy(#track.samples <= 20)
		expect.equal(track.samples[#track.samples].at, 110)
	end)

	t.test("view replay: holds the last view when samples stop, then resumes after a long stall", function()
		local track = Spectate.NewTrack()
		Spectate.Push(track, 10, 0, 0)
		Spectate.Push(track, 10.05, 0.5, 0.3)
		local yaw, pitch
		for _ = 1, 300 do
			yaw, pitch = Spectate.View(track, 1 / 60, 0.1)
		end
		near(yaw, 0.5)
		near(pitch, 0.3)
		Spectate.Push(track, 15, 1, 0)
		Spectate.Push(track, 15.05, 1, 0)
		Spectate.Push(track, 15.2, 1, 0)
		near(Spectate.View(track, 1 / 60, 0.1), 1)
	end)

	t.test("view replay: a steady turn stays smooth under jitter, reordering and 5% loss", function()
		local random = Random.new(49)
		local rate = 1.5 -- rad/s
		local arrivals = {}
		for index = 0, 400 do
			if random:NextNumber() >= 0.05 then
				local at = index * 0.05
				table.insert(arrivals, { at = at, arrives = at + 0.08 + random:NextNumber() * 0.06 })
			end
		end
		table.sort(arrivals, function(a, b)
			return a.arrives < b.arrives
		end)
		local track, nextIndex, last = Spectate.NewTrack(), 1, nil :: number?
		local still, worst, lag = 0, 0, 0
		for frame = 1, 60 * 19 do
			local now = frame / 60
			while arrivals[nextIndex] and arrivals[nextIndex].arrives <= now do
				local at = arrivals[nextIndex].at
				Spectate.Push(track, at, (at * rate + math.pi) % (2 * math.pi) - math.pi, 0)
				nextIndex += 1
			end
			local yaw = Spectate.View(track, 1 / 60, 0.1)
			if yaw and last and now > 2 then
				local turned = (yaw - last + math.pi) % (2 * math.pi) - math.pi
				expect.truthy(turned >= -1e-6) -- never turns back
				worst = math.max(worst, turned)
				still += if turned < 1e-6 then 1 else 0
				lag = math.max(lag, now - track.head)
			end
			last = yaw
		end
		expect.truthy(worst < 2 * rate / 60) -- no frame turns more than twice the true step
		expect.truthy(still < 60 * 17 * 0.02) -- fewer than 2% of frames hold
		expect.truthy(lag < 0.35)
	end)

	t.test("follow camera easing: frame-rate independent and never past the goal", function()
		local function run(frames: number): number
			local value = 0
			for _ = 1, frames do
				value = Spectate.Ease(value, 10, 6, 1 / frames)
			end
			return value
		end
		local at30, at60, at240 = run(30), run(60), run(240)
		expect.truthy(math.abs(at30 - at60) < 1e-6 and math.abs(at60 - at240) < 1e-6)
		expect.truthy(math.abs(at60 - 10 * (1 - math.exp(-6))) < 1e-6)
		expect.equal(Spectate.Ease(3, 7, 12, 0), 3)
		expect.truthy(Spectate.Ease(3, 7, 12, 5) <= 7)
		expect.truthy(Spectate.Ease(7, 3, 12, 5) >= 3)
	end)

	t.test("follow camera yaw eases the short way across a half turn", function()
		local from, goal = math.pi - 0.1, -math.pi + 0.1 -- 0.2 apart through the back
		local eased = Spectate.EaseAngle(from, goal, 1000, 1)
		local miss = (eased - goal + math.pi) % (2 * math.pi) - math.pi
		expect.truthy(math.abs(miss) < 1e-6)
		local partway = Spectate.EaseAngle(from, goal, 1, 0.1)
		expect.truthy(partway > from and partway < from + 0.2) -- moved forward through pi, not back through 0
	end)

	t.test("camera boom: an obstruction shortens it at once, room lets it ease back without overshoot", function()
		expect.equal(Spectate.Boom(6, 2.5, 3, 1 / 60), 2.5) -- a wall: the camera never enters it
		expect.equal(Spectate.Boom(6, 6, 3, 1 / 60), 6)
		local boom, last = 1, 1
		for _ = 1, 600 do
			boom = Spectate.Boom(boom, 6, 3, 1 / 60)
			expect.truthy(boom >= last and boom <= 6) -- grows steadily, never past the free length
			last = boom
		end
		expect.truthy(boom > 5.99)
		expect.truthy(Spectate.Boom(1, 6, 3, 1 / 60) < 1.3) -- no snap outwards: about 5% of the gap per frame at 60 FPS
	end)
end
