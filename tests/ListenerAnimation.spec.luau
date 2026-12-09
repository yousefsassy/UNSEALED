--!strict
-- Contract: src/server/ListenerAnimation.luau header. Pure choice and hysteresis only; playback is checked in Play.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Config = require(ReplicatedStorage.Shared.Config.Listener)
local Anim = require(ServerScriptService.Server.ListenerAnimation)

local CLIPS = {
	"DormantIdle",
	"Wake",
	"Listen",
	"PatrolWalk",
	"InvestigateWalk",
	"HuntRun",
	"LostSearch",
	"PostKill",
	"AttackStrike",
}

return function(t: any)
	local expect = t.expect

	t.test("Choose maps states to the nine clips", function()
		expect.equal(Anim.Choose("Dormant", false, false), "DormantIdle")
		expect.equal(Anim.Choose("Listening", true, false), "Wake")
		expect.equal(Anim.Choose("Listening", false, true), "PatrolWalk")
		expect.equal(Anim.Choose("Investigating", false, true), "InvestigateWalk")
		expect.equal(Anim.Choose("Lost", false, true), "PatrolWalk")
		expect.equal(Anim.Choose("Hunting", false, true), "HuntRun")
		expect.equal(Anim.Choose("Lost", false, false), "LostSearch")
		expect.equal(Anim.Choose("Listening", false, false, true), "PostKill")
		expect.equal(Anim.Choose("Listening", false, true, true), "PatrolWalk") -- moving always wins
		for _, state in { "Listening", "Investigating", "Hunting" } do
			expect.equal(Anim.Choose(state, false, false), "Listen") -- pauses, arrival, windup
		end
	end)

	t.test("PostKill holds while standing after a kill and ends on movement", function()
		local rig = { tracks = {}, moving = false, struck = false, wakeDone = true, postKill = false } :: any
		Anim.Killed(rig)
		Anim.Update(rig, "Listening", false, nil, false, 0, Config.PatrolSpeed, Config)
		expect.equal(rig.base, "PostKill")
		Anim.Update(rig, "Listening", false, nil, true, 5, Config.PatrolSpeed, Config)
		expect.equal(rig.base, "PatrolWalk")
		Anim.Update(rig, "Listening", false, nil, false, 0, Config.PatrolSpeed, Config)
		expect.equal(rig.base, "Listen") -- the pause is over: no replay
	end)

	t.test("Attach skips a body without the custom rig (primitive fallback)", function()
		local model = Instance.new("Model")
		local humanoid = Instance.new("Humanoid")
		humanoid.Parent = model
		expect.equal(Anim.Attach(humanoid, Config), nil)
		expect.equal(humanoid:FindFirstChildOfClass("Animator"), nil)
		model:Destroy()
	end)

	t.test("Moving uses hysteresis and never moves without a goal", function()
		expect.falsy(Anim.Moving(false, 1.5, true, Config)) -- below MoveStart
		expect.truthy(Anim.Moving(false, 2.5, true, Config))
		expect.truthy(Anim.Moving(true, 1.5, true, Config)) -- above MoveStop: keeps walking through a turn
		expect.falsy(Anim.Moving(true, 0.5, true, Config))
		expect.falsy(Anim.Moving(true, 10, false, Config)) -- an intentional stop is a stop at once
	end)

	t.test("every configured clip has an asset id and locomotion has an authored speed", function()
		for name in Config.Animations do
			expect.truthy(table.find(CLIPS, name))
		end
		for _, name in CLIPS do
			expect.truthy(string.match(Config.Animations[name], "^rbxassetid://%d+$"))
		end
		expect.equal(Config.AnimationAuthoredSpeed.PatrolWalk, Config.PatrolSpeed)
		expect.equal(Config.AnimationAuthoredSpeed.HuntRun, Config.HuntSpeed)
		expect.equal(Config.AnimationAuthoredSpeed.InvestigateWalk, Config.InvestigateSpeed)
	end)
end
