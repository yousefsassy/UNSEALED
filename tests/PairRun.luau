--!nocheck
-- C1a.7: what needs two people, in one short session (Test with one server and two clients, MournerEnabled = true,
-- RoundAdmitTime and RoundReturnDelay = 1). Not a spec. Two clients at most (CLAUDE.md); watch the memory.
--   Server:       _G.R = require(game.ServerStorage.Tests.PairRun)  return _G.R.Offer()
--   Each client:  return require(game.ReplicatedStorage:WaitForChild("PairRun", 10))
--   Server:       return _G.R.All()        -- or one of them: _G.R.Decoy()
-- Bodies are placed and requests made by hook; her senses, rules, warnings and both screens are the real, networked ones.
-- A window in the background runs at 5 FPS: that is also the slow client.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

-- What this screen shows, for the server to ask.
if not RunService:IsServer() then
	ReplicatedStorage:WaitForChild("PairAsk").OnClientInvoke = function(command, arg)
		if command == "Closet" then
			local model = workspace.M8Night.Closets[arg]
			return { figure = model.Figure.Transparency, open = (model.Left.Position - model.Right.Position).Magnitude }
		end
		return ReplicatedStorage.MournerInspect:Invoke(command)
	end
	return "pair ready"
end

local ServerStorage = game:GetService("ServerStorage")
local MournerRun = require(script.Parent.MournerRun)

local V = Vector3.new
local G, U = -36, -24
local OPEN = MournerRun.Open
local hook, count, until_ = MournerRun.Hook, MournerRun.Count, MournerRun.Until

local PairRun = {}

function PairRun.Offer()
	local ask = Instance.new("RemoteFunction")
	ask.Name = "PairAsk"
	ask.Parent = ReplicatedStorage
	script:Clone().Parent = ReplicatedStorage
	return "offered"
end

local function ask(player, command, arg)
	return ReplicatedStorage.PairAsk:InvokeClient(player, command, arg)
end

local function pair()
	local function both()
		local all = Players:GetPlayers()
		return #all == 2
			and all[1]:GetAttribute("Agent") == "Alive"
			and all[2]:GetAttribute("Agent") == "Alive"
			and hook().Present
	end
	if not until_(20, both) then
		ServerStorage.RoundTest:Invoke("Reset") -- the second one joined after the start, or somebody is out
	end
	assert(until_(40, both), "not two players alive")
	task.wait(1)
	local all = Players:GetPlayers()
	table.sort(all, function(x, y)
		return x.UserId < y.UserId
	end)
	return all[1], all[2]
end

local function put(player, floor, toward)
	MournerRun.Out(player)
	local at = floor + V(0, 3, 0)
	hook("MovePlayer", { player, if toward then CFrame.lookAt(at, V(toward.X, at.Y, toward.Z)) else CFrame.new(at) })
	player.Character:SetAttribute("Stance", "Walk")
	player.Character:SetAttribute("Flashlight", nil)
end

-- Both out of the way (the road behind the gatehouse) and settled, she stands at `her`, nothing on either screen.
local function scene(her, facing)
	local a, b = pair()
	put(a, V(-10, G, 150))
	put(b, V(10, G, 150))
	hook("Place", { her, facing })
	task.wait(1)
	ask(a, "Clear")
	ask(b, "Clear")
	hook("Clear")
	return a, b
end

local function cues(player)
	local kinds = {}
	for _, entry in ask(player).record do
		table.insert(kinds, entry.kind)
	end
	return table.concat(kinds, " ")
end

local function told(kind, player)
	local n = 0
	for _, entry in hook().Log do
		if entry.what == "cue" and entry.kind == kind and entry.player == player.Name then
			n += 1
		end
	end
	return n
end

local function line(name, ok, text)
	return `{if ok then "ok" else "UNEXPECTED"} {name}: {text}`
end

-- One in the yard, one upstairs in the house: only the one she turns to is warned; both read the same quiet sign.
function PairRun.Apart()
	local a, b = scene(OPEN, Vector3.xAxis)
	put(b, V(-70, U, 88))
	put(a, OPEN + V(22, 0, 0), OPEN)
	local hunted = until_(12, function()
		return hook().State == "Hunt"
	end)
	task.wait(1)
	local mine, theirs = ask(a), ask(b)
	put(a, V(-10, G, 150))
	local ok = hunted
		and mine.shown == "Warning"
		and #theirs.record == 0
		and theirs.shown == nil
		and mine.sign == theirs.sign
	return line(
		"apart",
		ok,
		`hunted {hunted}, A sees {mine.shown}, B sees {theirs.shown}, signs "{mine.sign}" "{theirs.sign}"`
	)
end

-- A stands where she cannot get at them. Then B comes within reach: she turns to B, who has a full warning of their own.
function PairRun.Decoy()
	local a, b = scene(V(-12, G, 84), -Vector3.xAxis)
	put(a, V(-30, G + 7, 84), V(-12, G, 84))
	local below = until_(20, function()
		return hook().Below
	end)
	local s = hook()
	local spot = s.Position - s.Gaze * 4.5 -- behind her, so close that she notices
	local t = os.clock()
	put(b, V(spot.X, G, spot.Z), s.Position)
	local turned = until_(10, function()
		return hook().Target == b.Name
	end)
	local after = os.clock() - t
	local struck = until_(12, function()
		return count(hook().Log, "strike") > 0
	end)
	task.wait(0.5)
	local blow
	for _, entry in hook().Log do
		blow = if entry.what == "strike" then entry else blow
	end
	local shownA, cuesB = ask(a).shown, cues(b)
	local ok = below and turned and struck and blow.player == b.Name and blow.confirmed and blow.sinceAnswer >= 3
	ok = ok and shownA == nil and a:GetAttribute("Agent") == "Alive"
	return line(
		"decoy on a tank",
		ok,
		`below {below}, turns to B after {math.round(after * 10) / 10} s, strike on {blow and blow.player == b.Name and "B"} `
			.. `{blow and blow.result}, {blow and math.round((blow.sinceAnswer or 0) * 100) / 100} s after B's own answer, `
			.. `B saw "{cuesB}", A's warning gone {shownA == nil}`
	)
end

-- She runs after A, who gets away out of her sight. B stands there instead: a hunt of its own, with its own full warning.
function PairRun.Instead()
	local a, b = scene(OPEN, Vector3.xAxis)
	put(a, OPEN + V(24, 0, 0), OPEN)
	local first = until_(12, function()
		return hook().Target == a.Name
	end)
	put(a, V(-104, G, 60))
	put(b, OPEN + V(34, 0, 6), OPEN)
	local turned = until_(20, function()
		return hook().Target == b.Name
	end)
	local struck = until_(12, function()
		return count(hook().Log, "strike") > 0
	end)
	task.wait(0.5)
	local blow
	for _, entry in hook().Log do
		blow = if entry.what == "strike" then entry else blow
	end
	local ok = first and turned and struck and blow.player == b.Name and blow.confirmed and blow.sinceAnswer >= 3
	ok = ok and told("Warning", b) == 1 and told("Clear", a) == 1
	return line(
		"another one instead",
		ok,
		`A first {first}, then B {turned}, B's own warnings {told("Warning", b)}, A's ended {told("Clear", a)}, blow on B `
			.. `{blow and math.round((blow.sinceAnswer or 0) * 100) / 100} s after B's answer`
	)
end

-- One closet, two people in the same moment. The one outside sees that it is taken and hides elsewhere; both are safe.
function PairRun.Taken()
	local a, b = scene(V(-104, G, 60), Vector3.zAxis)
	put(a, V(-77, G, 121))
	put(b, V(-74, G, 121))
	task.wait(0.5)
	local mine, theirs = hook("Enter", { a, "Parlour" }), hook("Enter", { b, "Parlour" })
	task.wait(2.5)
	local view = ask(b, "Closet", "Parlour")
	put(b, V(-80, G, 107))
	task.wait(0.5)
	local other = hook("Enter", { b, "Stairs" })
	task.wait(2)
	hook("Clear")
	hook("Walk", V(-77, G + 3, 120))
	task.wait(10)
	hook("Walk", V(-80, G + 3, 107))
	task.wait(8)
	local log = hook().Log
	local found = count(log, "visit") + count(log, "strike") + count(log, "empty")
	local ok = mine == nil and theirs == "occupied" and other == nil and view.figure < 1 and found == 0
	MournerRun.Out(a)
	MournerRun.Out(b)
	return line(
		"one closet",
		ok,
		`A {mine or "in"}, B {theirs or "in"}, B sees somebody in it {view.figure < 1}, B next door {other or "in"}, `
			.. `she stood before both: opened or found {found}`
	)
end

-- She saw A go in. A slips out and B in, both unseen: she stops before it, leaves it shut and searches the room.
function PairRun.Wrong()
	local a, b = scene(V(-104, G, 60), Vector3.zAxis)
	put(a, V(-77, G, 121))
	put(b, V(-74, G, 124))
	task.wait(0.5)
	local sight = MournerRun.Config.Sight
	local blind = table.clone(sight)
	blind.Range, blind.Close = { Crouch = 0, Walk = 0, Sprint = 0, Light = 0 }, 0
	hook("Set", { "Sight", blind })
	hook("Enter", { a, "Parlour" })
	task.wait(2)
	hook("Place", { V(-60, G, 104), -Vector3.xAxis })
	hook("Watched", { a, "Parlour" })
	hook("Leave", a)
	until_(5, function()
		return a:GetAttribute("Closet") == nil
	end)
	put(a, V(-10, G, 150))
	local entered = hook("Enter", { b, "Parlour" })
	local wrong = until_(25, function()
		return count(hook().Log, "wrong") > 0
	end)
	task.wait(1)
	local s = hook()
	local opened = count(s.Log, "visit") + count(s.Log, "empty") + count(s.Log, "strike")
	local still = b:GetAttribute("Closet") == "Parlour" and b:GetAttribute("Agent") == "Alive"
	hook("Set", { "Sight", sight })
	MournerRun.Out(b)
	return line(
		"somebody else in it",
		entered == nil and wrong and opened == 0 and still and s.State == "Search",
		`B {entered or "in"}, she knows it is another {wrong}, opened {opened}, then {s.State}, B still hidden {still}`
	)
end

-- She looks for A between the coats; B, behind her, lights the wall beside the closet once: one look longer there.
function PairRun.Light()
	local a, b = scene(V(-104, G, 60), Vector3.zAxis)
	put(a, V(-80, G, 107))
	task.wait(0.5)
	hook("Enter", { a, "Stairs" })
	until_(4, function()
		return hook("Rail", a) ~= nil
	end)
	hook("Place", { V(-80, G, 111), -Vector3.zAxis })
	hook("Watched", { a, "Stairs" })
	local came = until_(10, function()
		return count(hook().Log, "visit") > 0
	end)
	put(b, V(-75, G, 110.3), V(-81.5, G, 102.5))
	b.Character:SetAttribute("Flashlight", true)
	local drawn = until_(4, function()
		return count(hook().Log, "distracted") > 0
	end)
	b.Character:SetAttribute("Flashlight", nil)
	put(b, V(10, G, 150))
	local target = hook().Target
	MournerRun.Out(a)
	put(a, V(-10, G, 150))
	return line(
		"a friend's light",
		came and drawn and target == a.Name,
		`at the closet {came}, drawn {drawn}, still after A {target == a.Name}`
	)
end

-- She is after A, who stands in the open, while B goes in and out of a closet before her eyes: A gains nothing by it, B is
-- not warned. The second time A gets away: now she comes for the closet she saw B go into.
function PairRun.Meanwhile()
	local her = V(-48, G, 86)
	local function begin()
		local a, b = scene(her, -Vector3.zAxis)
		put(a, V(-44, G, 75), her)
		put(b, V(-48, G, 66), her)
		return a, b, until_(12, function()
			return hook().Target == a.Name
		end)
	end
	local a, b, first = begin()
	local from, times = os.clock(), 0
	local struck = until_(14, function()
		if b:GetAttribute("Closet") then
			hook("Leave", b)
		elseif hook("Enter", { b, "TestWide" }) == nil then
			times += 1
		end
		return count(hook().Log, "strike") > 0
	end)
	local after = os.clock() - from
	local blow
	for _, entry in hook().Log do
		blow = if entry.what == "strike" then entry else blow
	end
	local mine, theirs = told("Warning", a), told("Warning", b)
	MournerRun.Out(b)
	local a2, b2, again = begin()
	hook("Enter", { b2, "TestWide" })
	task.wait(1)
	local still = hook().Target == a2.Name
	put(a2, V(-10, G, 150))
	local next_ = until_(15, function()
		return hook().State == "Closet" and hook().Target == b2.Name
	end)
	local warned = told("Warning", b2)
	MournerRun.Out(b2)
	put(b2, V(10, G, 150))
	local ok = first and struck and blow.player == a.Name and mine == 1 and theirs == 0
	ok = ok and again and still and next_ and warned == 1
	return line(
		"in and out meanwhile",
		ok,
		`B {times} times in and out: blow on {blow and (blow.player == a.Name and "A" or "B")} after `
			.. `{math.round(after * 10) / 10} s, warnings A {mine}, B {theirs}. Then B stays in, she keeps to A {still}; A gone, `
			.. `she comes for B's closet {next_}, B warned {warned} time(s)`
	)
end

-- Both reach for the photograph in one frame. The carrier, hunted, loses the connection: it lies where they stood, B can
-- take it up and put it back, and she is after nobody. Last: it removes a player.
function PairRun.Carrier()
	local a, b = scene(V(-104, G, 60), Vector3.zAxis)
	local photograph = ServerStorage:FindFirstChild("PhotographTest")
	put(a, V(-73.4, G, 81), V(-74, G, 70))
	put(b, V(-71.6, G, 81), V(-74, G, 70))
	task.wait(1.5)
	local mine, theirs = photograph:Invoke("Take", a), photograph:Invoke("Take", b)
	local holder = photograph:Invoke().Holder
	put(b, V(10, G, 150))
	put(a, OPEN + V(18, 0, 0), OPEN)
	task.wait(1)
	hook("Place", { OPEN, Vector3.xAxis })
	local hunted = until_(12, function()
		return hook().Target == a.Name
	end)
	a:Kick("test")
	until_(20, function()
		return a.Parent == nil
	end)
	task.wait(1)
	local s, now = hook(), photograph:Invoke()
	local lies = (now.Position - (OPEN + V(18, 0, 0))).Magnitude
	put(b, now.Position * V(1, 0, 1) + V(2, G, 0), now.Position)
	hook("Place", { V(-104, G, 60), Vector3.zAxis })
	task.wait(1.5)
	local up = photograph:Invoke("Take", b)
	put(b, V(-73, G, 81), V(-74, G, 70))
	task.wait(1.5)
	local back = photograph:Invoke("Back", b)
	local ok = mine.Answer == nil and theirs.Answer == "state" and holder == a.Name and hunted and s.Target == nil
	ok = ok and now.State == "Dropped" and lies < 8 and up.State == "Held" and back.State == "Cabinet"
	return line(
		"carrier gone",
		ok,
		`A {mine.Answer or "has it"}, B {theirs.Answer or "has it"}, hunted {hunted}, after the kick she is after `
			.. `{s.Target or "nobody"} ({s.State}), it is {now.State} {math.round(lies)} studs from there, B takes it up `
			.. `{up.State == "Held"} and puts it back {back.State == "Cabinet"} ({back.Answer or "-"})`
	)
end

function PairRun.All()
	local out = {}
	for _, name in { "Apart", "Taken", "Wrong", "Light", "Decoy", "Instead", "Meanwhile" } do
		local ok, text = pcall(PairRun[name])
		table.insert(out, if ok then text else `FAILED {name}: {text}`)
	end
	return table.concat(out, "\n")
end

return PairRun
