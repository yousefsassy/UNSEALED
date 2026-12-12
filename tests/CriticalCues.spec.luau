--!strict
-- Contract: src/shared/CriticalCues.luau header and Config/ListenerAudio. One voice; priority Telegraph > Retarget >
-- Warning; expiry and catch-up; duplicates and epochs rejected; Cancel stops only its own telegraph; Clear voids all.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Audio = require(ReplicatedStorage.Shared.Config.ListenerAudio)
local Listener = require(ReplicatedStorage.Shared.Config.Listener)
local Cues = require(ReplicatedStorage.Shared.CriticalCues)

local function fresh()
	return Cues.new(Audio.Critical, Audio.CatchUpTail, Audio.StrikeGuard)
end

-- now and serverNow advance together in these specs (same offset), as on a client with a settled clock.
local function receive(s: any, at: number, kind: string, epoch: number, id: number, sentAt: number, attackId: number?)
	return Cues.Receive(s, at, at, kind, epoch, id, sentAt, attackId)
end

return function(t: any)
	local expect = t.expect

	t.test("config: 18 distinct uploaded sounds and the windup is exactly the attack windup", function()
		local seen: { [string]: boolean } = {}
		local n = 0
		local function add(id: string)
			expect.truthy(string.match(id, "^rbxassetid://%d+$"))
			expect.falsy(seen[id] and id ~= Audio.Critical.Telegraph.id) -- the windup file is shared by design
			seen[id] = true
			n += 1
		end
		for _, spec in Audio.Critical do
			add(spec.id)
		end
		for _, spec in Audio.Loops do
			add(spec.id)
		end
		add(Audio.Wake.id)
		add(Audio.PostKill.id)
		for _, id in Audio.Strikes.ids do
			add(id)
		end
		for _, id in Audio.Footsteps.ids do
			add(id)
		end
		expect.equal(#Audio.Strikes.ids, 3)
		expect.equal(#Audio.Footsteps.ids, 6)
		expect.equal(Audio.Critical.Telegraph.length, Listener.AttackWindup)
		expect.truthy(Audio.Critical.Warning.expiry < Listener.WarningLead)
		expect.equal(n, 18) -- the Windup file counts once as critical; the positional windup reuses it (not added)
	end)

	t.test("an on-time warning plays from the start", function()
		local s = fresh()
		local r = receive(s, 10, "Warning", 0, 1, 10)
		expect.equal(r.play.kind, "Warning")
		expect.equal(r.play.position, 0)
		expect.falsy(r.stop)
	end)

	t.test("a duplicate or older cue id is rejected", function()
		local s = fresh()
		receive(s, 10, "Warning", 0, 5, 10)
		expect.equal(receive(s, 10.1, "Warning", 0, 5, 10).rejected, "duplicate")
		expect.equal(receive(s, 10.2, "Retarget", 0, 4, 10.2).rejected, "duplicate")
	end)

	t.test("a stale epoch is rejected and a newer one resets ids and stops the voice", function()
		local s = fresh()
		receive(s, 10, "Warning", 1, 7, 10)
		expect.equal(receive(s, 10.1, "Warning", 0, 99, 10.1).rejected, "stale epoch")
		local r = receive(s, 10.5, "Warning", 2, 1, 10.5) -- a reset Listener starts its ids over
		expect.truthy(r.stop)
		expect.equal(r.play.kind, "Warning")
	end)

	t.test("a warning older than its expiry is not played; one inside it is", function()
		local s = fresh()
		expect.equal(Cues.Receive(s, 20, 22.6, "Warning", 0, 1, 20).rejected, "expired") -- 2.6 s late
		expect.truthy(Cues.Receive(s, 20, 22.4, "Retarget", 0, 2, 20).play) -- 2.4 s late
	end)

	t.test("a late telegraph joins at its true position, and is dropped once the strike is due", function()
		local s = fresh()
		local r = Cues.Receive(s, 5, 5.3, "Telegraph", 0, 1, 5, 11)
		expect.equal(math.floor(r.play.position * 100 + 0.5), 30)
		local s2 = fresh()
		local r2 = Cues.Receive(s2, 5, 5.7, "Telegraph", 0, 1, 5, 11) -- 0.7 late: only the last 0.2 s remain
		expect.equal(math.floor(r2.play.position * 100 + 0.5), 60)
		local s3 = fresh()
		expect.equal(Cues.Receive(s3, 5, 5.8, "Telegraph", 0, 1, 5, 11).rejected, "expired")
	end)

	t.test("a telegraph replaces a playing warning", function()
		local s = fresh()
		receive(s, 10, "Warning", 0, 1, 10)
		local r = receive(s, 10.5, "Telegraph", 0, 2, 10.5, 3)
		expect.truthy(r.stop)
		expect.equal(r.play.kind, "Telegraph")
		expect.equal(r.play.attackId, 3)
	end)

	t.test("a retarget replaces a warning; an equal-priority newer cue replaces the older", function()
		local s = fresh()
		receive(s, 10, "Warning", 0, 1, 10)
		expect.equal(receive(s, 10.2, "Retarget", 0, 2, 10.2).play.kind, "Retarget")
		local r = receive(s, 10.4, "Retarget", 0, 3, 10.4)
		expect.truthy(r.stop)
		expect.equal(r.play.kind, "Retarget")
	end)

	t.test("a lower-priority cue waits for the voice and plays when it ends", function()
		local s = fresh()
		receive(s, 10, "Telegraph", 0, 1, 10, 4)
		local r = receive(s, 10.2, "Warning", 0, 2, 10.2)
		expect.falsy(r.play)
		expect.falsy(r.stop)
		expect.truthy(Cues.Busy(s, 10.5))
		expect.falsy(Cues.Tick(s, 10.5, 10.5).play) -- the telegraph still sounds
		local after = Cues.Tick(s, 10.9, 10.9) -- ends at 10.8
		expect.equal(after.play.kind, "Warning")
	end)

	t.test("a waiting cue that expires is dropped", function()
		local s = fresh()
		receive(s, 10, "Telegraph", 0, 1, 10, 4)
		receive(s, 10.2, "Warning", 0, 2, 10.2)
		local r = Cues.Tick(s, 13, 13) -- sent at 10.2, 2.8 s old
		expect.equal(r.rejected, "expired")
		expect.falsy(Cues.Busy(s, 13))
	end)

	t.test("cancel stops only the telegraph of that attack", function()
		local s = fresh()
		receive(s, 10, "Telegraph", 0, 1, 10, 4)
		expect.falsy(receive(s, 10.1, "Cancel", 0, 0, 10.1, 9).stop) -- another attack
		expect.truthy(Cues.Busy(s, 10.2))
		local r = receive(s, 10.3, "Cancel", 0, 0, 10.3, 4)
		expect.truthy(r.stop)
		expect.falsy(Cues.Busy(s, 10.4))
	end)

	t.test("cancel never stops a warning or retarget", function()
		local s = fresh()
		receive(s, 10, "Retarget", 0, 1, 10)
		expect.falsy(receive(s, 10.1, "Cancel", 0, 0, 10.1, 1).stop)
		expect.truthy(Cues.Busy(s, 10.2))
	end)

	t.test("clear stops the voice and drops what waits; later cues play", function()
		local s = fresh()
		receive(s, 10, "Telegraph", 0, 1, 10, 4)
		receive(s, 10.1, "Warning", 0, 2, 10.1)
		expect.truthy(receive(s, 10.2, "Clear", 0, 0, 10.2).stop)
		expect.falsy(Cues.Busy(s, 10.3))
		expect.equal(receive(s, 11, "Retarget", 0, 3, 11).play.kind, "Retarget")
	end)

	t.test("an unknown kind is rejected", function()
		expect.equal(receive(fresh(), 1, "Roar", 0, 1, 1).rejected, "unknown kind")
	end)

	-- Showing drives the caption and visual twin: it must follow the audible voice exactly.
	t.test("showing follows the audible cue and ends with it", function()
		local s = fresh()
		expect.equal(Cues.Showing(s, 1), nil)
		receive(s, 10, "Warning", 0, 1, 10)
		local kind, endsAt = Cues.Showing(s, 10.5)
		expect.equal(kind, "Warning")
		expect.equal(endsAt, 10 + Audio.Critical.Warning.length)
		expect.equal(Cues.Showing(s, 10 + Audio.Critical.Warning.length), nil)
		receive(s, 20, "Telegraph", 0, 2, 19.5, 7) -- 0.5 s late: shown only for the windup that remains
		local _, telegraphEnds = Cues.Showing(s, 20)
		expect.equal(telegraphEnds, 20 + Audio.Critical.Telegraph.length - 0.5)
	end)

	t.test("showing switches on replacement, waits with the voice, and stops on cancel, clear and reset", function()
		local s = fresh()
		receive(s, 10, "Warning", 0, 1, 10)
		receive(s, 10.2, "Telegraph", 0, 2, 10.2, 3)
		expect.equal(Cues.Showing(s, 10.3), "Telegraph") -- replaced, never two at once
		receive(s, 10.4, "Retarget", 0, 3, 10.4) -- lower priority: waits, not shown
		expect.equal(Cues.Showing(s, 10.5), "Telegraph")
		Cues.Tick(s, 11.1, 11.1)
		expect.equal(Cues.Showing(s, 11.1), "Retarget") -- shown only once it is heard
		receive(s, 11.2, "Clear", 0, 0, 11.2)
		expect.equal(Cues.Showing(s, 11.2), nil)
		receive(s, 12, "Telegraph", 0, 4, 12, 5)
		receive(s, 12.1, "Cancel", 0, 0, 12.1, 5)
		expect.equal(Cues.Showing(s, 12.1), nil)
		receive(s, 13, "Warning", 0, 5, 13)
		receive(s, 13.1, "Clear", 1, 0, 13.1) -- a Reset (new epoch) voids it
		expect.equal(Cues.Showing(s, 13.1), nil)
	end)

	t.test("rejected cues are never shown", function()
		local s = fresh()
		receive(s, 10, "Warning", 0, 1, 10 - Audio.Critical.Warning.expiry - 0.1) -- expired on arrival
		expect.equal(Cues.Showing(s, 10), nil)
		receive(s, 11, "Telegraph", 0, 2, 11 - Audio.Critical.Telegraph.length, 1) -- strike already due
		expect.equal(Cues.Showing(s, 11), nil)
		receive(s, 12, "Warning", 0, 3, 12)
		receive(s, 12.1, "Clear", 0, 0, 12.1)
		receive(s, 12.2, "Warning", 0, 3, 12.2) -- duplicate id
		expect.equal(Cues.Showing(s, 12.2), nil)
	end)
end
