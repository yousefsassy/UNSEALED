--!strict
-- Contract: src/server/ListenerAudio.luau header. Only the player a cue concerns is messaged; an attack that vanishes
-- unresolved is cancelled for its target; a resolved one is not; reset starts a new epoch and clears everyone.
local ServerScriptService = game:GetService("ServerScriptService")

local ListenerAudio = require(ServerScriptService.Server.ListenerAudio)

local function player(name: string): any
	return { Name = name }
end

local function relay()
	local sent: { any } = {}
	local r = ListenerAudio.new(function(p, kind, epoch, cueId, serverTime, attackId)
		table.insert(
			sent,
			{ player = p, kind = kind, epoch = epoch, id = cueId, time = serverTime, attackId = attackId }
		)
	end, function()
		return 42
	end)
	return r, sent
end

return function(t: any)
	local expect = t.expect

	t.test("warning, retarget and telegraph go to their own player only", function()
		local r, sent = relay()
		local a, b = player("A"), player("B")
		ListenerAudio.Cue(r, { name = "warning", id = 1, player = a })
		ListenerAudio.Cue(r, { name = "retarget", id = 2, player = b })
		ListenerAudio.Cue(r, { name = "telegraph", id = 3, player = b }, 7)
		expect.equal(#sent, 3)
		expect.equal(sent[1].player, a)
		expect.equal(sent[1].kind, "Warning")
		expect.equal(sent[2].player, b)
		expect.equal(sent[2].kind, "Retarget")
		expect.equal(sent[3].kind, "Telegraph")
		expect.equal(sent[3].attackId, 7)
		expect.equal(sent[3].id, 3)
		expect.equal(sent[3].time, 42)
	end)

	t.test("wake, hunt and lost cues are not relayed (they are positional, from replicated state)", function()
		local r, sent = relay()
		ListenerAudio.Cue(r, { name = "wake", id = 1, player = nil })
		ListenerAudio.Cue(r, { name = "hunt", id = 2, player = player("A") })
		ListenerAudio.Cue(r, { name = "lost", id = 3, player = nil })
		expect.equal(#sent, 0)
	end)

	t.test("a telegraph without its attack id is not relayed", function()
		local r, sent = relay()
		ListenerAudio.Cue(r, { name = "telegraph", id = 1, player = player("A") }, nil)
		expect.equal(#sent, 0)
	end)

	t.test("an attack that disappears unresolved cancels for its target, once", function()
		local r, sent = relay()
		local a = player("A")
		ListenerAudio.Attack(r, { id = 5, target = a }, nil)
		ListenerAudio.Attack(r, { id = 5, target = a }, nil) -- still in flight: nothing
		expect.equal(#sent, 0)
		ListenerAudio.Attack(r, nil, nil)
		ListenerAudio.Attack(r, nil, nil)
		expect.equal(#sent, 1)
		expect.equal(sent[1].kind, "Cancel")
		expect.equal(sent[1].attackId, 5)
		expect.equal(sent[1].player, a)
	end)

	t.test("a resolved strike (hit or miss) is not a cancel", function()
		local r, sent = relay()
		ListenerAudio.Attack(r, { id = 5, target = player("A") }, nil)
		ListenerAudio.Attack(r, nil, 5)
		expect.equal(#sent, 0)
	end)

	t.test("an attack replaced by another (retarget) cancels the old target's windup", function()
		local r, sent = relay()
		local a, b = player("A"), player("B")
		ListenerAudio.Attack(r, { id = 5, target = a }, nil)
		ListenerAudio.Attack(r, { id = 6, target = b }, nil)
		expect.equal(#sent, 1)
		expect.equal(sent[1].player, a)
		expect.equal(sent[1].attackId, 5)
		ListenerAudio.Attack(r, nil, 6)
		expect.equal(#sent, 1)
	end)

	t.test("reset starts a new epoch, clears every player and forgets the attack", function()
		local r, sent = relay()
		ListenerAudio.Attack(r, { id = 5, target = player("A") }, nil)
		ListenerAudio.Reset(r, 3, { player("A"), player("B") })
		expect.equal(#sent, 2)
		expect.equal(sent[1].kind, "Clear")
		expect.equal(sent[1].epoch, 3)
		ListenerAudio.Attack(r, nil, nil) -- the old attack must not produce a stale cancel
		expect.equal(#sent, 2)
		ListenerAudio.Cue(r, { name = "warning", id = 1, player = player("A") })
		expect.equal(sent[3].epoch, 3)
	end)

	t.test("clear messages one player", function()
		local r, sent = relay()
		local a = player("A")
		ListenerAudio.Clear(r, a)
		expect.equal(#sent, 1)
		expect.equal(sent[1].kind, "Clear")
		expect.equal(sent[1].player, a)
	end)
end
