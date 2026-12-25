--!nocheck
-- The duet live, in Play (M8-C1a step 2; not a spec). MournerEnabled = true, RoundAdmitTime = 1, a normal frame rate.
--   Server:  D = require(game.ServerStorage.Tests.DuetRun)  D.Go({ "far", "window", "hunt", "closet" })   -- runs on; poll:
--            return D.Lines()
--   Cases of recognition, each a new expedition: far, window, hunt, closet, blow (the windup is out), found (Final is out);
--     death, reset, blocked stop or disturb it.
--   Others: wrong (she comes to see), hut (called again by hand), alone (the repeat switch for five minutes), waitreset,
--     light, panel (walking away drops the half answer, an old number is refused).
-- Simulated: the body is put in place (MournerTest), prompts and keys go through PianoTest, which runs every server check.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local Melody = require(ReplicatedStorage.Shared.Config.Melody)

local V = Vector3.new
local G = -36
local AT_PIANO = CFrame.lookAlong(V(-72.25, G + 3, 124.2), V(0, 0, 1))
local AT_HUT = CFrame.lookAlong(V(-61, G + 3, 32), V(0, 0, -1))
local D = {}
local lines = {}

local function her(command, arg)
	return ServerStorage.MournerTest:Invoke(command, arg)
end
local function piano(command, player, arg)
	return ServerStorage.PianoTest:Invoke(command, player, arg)
end
local function until_(limit, check)
	local from = os.clock()
	repeat
		if check() then
			return true, os.clock() - from
		end
		task.wait()
	until os.clock() - from > limit
	return false, limit
end
local function ask(command, player, arg)
	local answer
	for _ = 1, 10 do
		answer = piano(command, player, arg)
		if answer.Result ~= "rate" then
			break
		end
		task.wait(0.4)
	end
	return answer
end
local function put(player, at)
	her("MovePlayer", { player, at })
	task.wait(0.25)
end

-- A new expedition with everything but the duet done; the player stands where told. Returns the player.
function D.Fresh(facts)
	ServerStorage.RoundTest:Invoke("Reset")
	local player
	assert(
		until_(20, function()
			player = Players:GetPlayers()[1]
			return player and player:GetAttribute("Agent") == "Alive" and player.Character and her().Present
		end),
		"no new expedition"
	)
	task.wait(0.5)
	for _, fact in facts or { "stationPower", "hisCall", "hammers" } do
		ServerStorage.ChapterTest:Invoke("Complete", fact)
	end
	her("Clear")
	return player
end

local function door()
	return if workspace.M8Blockout.Doors.WorkroomMain.CanCollide then "shut" else "open"
end

-- What she did since the last Clear, in one line.
local function story(from)
	local out = {}
	for _, entry in her().Log do
		if entry.t >= from then
			local at = string.format("%.1f", entry.t - from)
			if entry.what == "scene" or entry.what == "sceneends" then
				table.insert(out, `{at} {entry.what} {entry.name}`)
			elseif entry.what == "motif" then
				table.insert(out, `{at} hums {entry.notes}`)
			elseif entry.what == "hand" then
				table.insert(out, `{at} hand {entry.kind}{if entry.reaches then "" else " OUT OF REACH"}`)
			elseif entry.what == "strike" then
				table.insert(out, `{at} STRIKE {entry.where} {entry.result}`)
			elseif entry.what == "unreachable" or entry.what == "stuck" then
				table.insert(out, `{at} {entry.what}`)
			elseif entry.what == "state" and entry.to ~= "Routine" then
				table.insert(out, `{at} {entry.to}`)
			end
		end
	end
	return table.concat(out, ", ")
end

-- Plays her answer and follows recognition to the open door. during: called every frame.
local function recognise(player, during)
	local before = os.clock()
	local answer = ask("Play", player, Melody.Answer)
	local shutAt = door()
	local began, opened, ended, lit = nil, nil, nil, nil
	local lamp = nil
	for _, light in workspace.M8Blockout.Residence:GetDescendants() do
		if light:IsA("Light") and (light.Parent.Position - V(-58.5, -30, 108.8)).Magnitude < 1 then
			lamp = light
		end
	end
	until_(100, function()
		local s = her()
		local now = os.clock() - before
		began = began or (s.Scene == "Recognition" and now or nil)
		lit = lit or (lamp and lamp.Brightness > 1 and now or nil)
		opened = opened or (door() == "open" and now or nil)
		if began and s.Scene ~= "Recognition" then
			ended = now
		end
		if during then
			during(now, s)
		end
		return ended or not s.Present or (opened and not began and now > 5)
	end)
	local function at(x)
		return if x then string.format("%.1f", x) else "never"
	end
	return `answer {answer.Result or "accepted"}, door {shutAt} at first; begins {at(began)}, hall lamp {at(lit)}, `
		.. `door opens {at(opened)}, ends {at(ended)}; held {piano().Held}, alive {player:GetAttribute("Agent") == "Alive"}\n`
		.. `    {story(before)}`
end

local cases = {}

local function called(player)
	put(player, AT_HUT)
	local sent = ask("hisCall", player)
	assert(sent.Waiting, `not sent: {sent.Result}`)
	return sent
end

function cases.far()
	local player = D.Fresh()
	her("Place", { V(66, G, 86), V(1, 0, 0) })
	called(player)
	put(player, AT_PIANO)
	her("Place", { V(66, G, 86), V(1, 0, 0) })
	return recognise(player)
end

function cases.window()
	local player = D.Fresh()
	her("Place", { V(-20, G, 110), V(1, 0, 0) })
	called(player)
	put(player, AT_PIANO)
	local ok, after = until_(20, function()
		local s = her()
		return s.Scene == "Window" and s.Beat >= 4 -- she hums
	end)
	task.wait(5)
	return `she stands at the window {ok} after {math.round(after)} s; ` .. recognise(player)
end

local function hunted(player)
	her("Place", { V(-72, G, 114), V(0, 0, 1) })
	player.Character:SetAttribute("Flashlight", true)
	return until_(10, function()
		return her().State == "Hunt"
	end)
end

function cases.hunt()
	local player = D.Fresh()
	called(player)
	put(player, AT_PIANO)
	local ok = hunted(player)
	return `hunt {ok}; ` .. recognise(player)
end

function cases.blow() -- the windup is out when the fourth note sounds
	local player = D.Fresh()
	called(player)
	put(player, AT_PIANO)
	hunted(player)
	for i = 1, 3 do
		if i == 1 then
			ask("Piano", player)
		end
		piano("Key", player, { piano().Session, Melody.Answer[i] })
	end
	local out = until_(10, function()
		for _, entry in her().Log do
			if entry.what == "cue" and entry.kind == "Windup" then
				return true
			end
		end
		return false
	end)
	local from = os.clock()
	local answer = piano("Key", player, { piano().Session, Melody.Answer[4] })
	local first = her()
	local began, after = until_(5, function()
		return her().Scene == "Recognition"
	end)
	task.wait(1)
	return `windup out {out}, answer {answer.Result or "accepted"}, pending {first.Pending} in {first.State}; recognition {began} `
		.. string.format("after %.2f s; ", after)
		.. `alive {player:GetAttribute("Agent") == "Alive"}\n    {story(from - 2)}`
end

local function inCloset(player, found)
	her("Place", { V(-72, G, 119), V(-1, 0, 0) })
	her("Enter", { player, "Parlour" })
	task.wait(1)
	her("Watched", { player, "Parlour" })
	return until_(30, function()
		local s = her()
		return if found then s.Committed else s.Stage == "Visit"
	end)
end

-- Somebody in the closet cannot play: the answer comes from the service's own function, as from a second player.
function cases.closet()
	local player = D.Fresh()
	called(player)
	put(player, CFrame.new(-77, G + 3, 118))
	local ok = inCloset(player, false)
	return `at the closet {ok}; ` .. D.Second(player)
end

function cases.found()
	local player = D.Fresh()
	called(player)
	put(player, CFrame.new(-77, G + 3, 118))
	local ok = inCloset(player, true)
	return `found {ok}; ` .. D.Second(player)
end

-- A second player's right answer while the only one sits in the closet (simulated: PianoTest "Second").
function D.Second(player)
	local from = os.clock()
	local answer = piano("Second", player)
	local first = her()
	local began, after = until_(8, function()
		return her().Scene == "Recognition"
	end)
	local open, opened = until_(90, function()
		return door() == "open"
	end)
	until_(60, function()
		return her().Scene == nil
	end)
	return `answer {answer.Result or "accepted"}, pending {first.Pending} in {first.State}; recognition {began} `
		.. string.format("after %.2f s, door %s after %.1f s; ", after, tostring(open), opened)
		.. `alive {player:GetAttribute("Agent") == "Alive"}, closet {player:GetAttribute("Closet")}\n    {story(from)}`
end

function cases.death()
	local player = D.Fresh()
	called(player)
	put(player, AT_PIANO)
	return recognise(player, function(now)
		if now > 6 and player.Character then
			player.Character.Humanoid.Health = 0
		end
	end)
end

function cases.reset()
	local player = D.Fresh()
	called(player)
	put(player, AT_PIANO)
	ask("Play", player, Melody.Answer)
	task.wait(6)
	local before = her()
	ServerStorage.RoundTest:Invoke("Reset")
	local after = her()
	local p = piano()
	return `in {before.Scene} beat {before.Beat}, held; after the reset: scene {after.Scene}, present {after.Present}, `
		.. `held {p.Held}, waiting {p.Waiting}, operator {p.Operator}, workroom {door()}`
end

function cases.waitreset()
	local player = D.Fresh()
	her("Place", { V(-30, G, 121), V(1, 0, 0) })
	called(player)
	local ok = until_(20, function()
		return her().Beat >= 5
	end)
	ask("Repeat", player)
	local before = piano()
	ServerStorage.RoundTest:Invoke("Reset")
	local after, p = her(), piano()
	return `at the window {ok}, waiting {before.Waiting}, repeat {before.Repeating}; after: scene {after.Scene}, `
		.. `waiting {p.Waiting}, repeat {p.Repeating}, lamps {workspace.M8Chapter.Duet:GetAttribute("Waiting")}`
end

-- A player stands in the hall doorway to the parlour and does not move.
function cases.blocked()
	local player = D.Fresh()
	called(player)
	put(player, AT_PIANO)
	return recognise(player, function(now)
		if now > 1 and now < 90 and player.Character then
			player.Character:PivotTo(CFrame.new(-91, G + 3, 121.5))
		end
	end)
end

function cases.wrong()
	local player = D.Fresh()
	her("Place", { V(-20, G, 110), V(1, 0, 0) })
	called(player)
	put(player, AT_PIANO)
	until_(20, function()
		return her().Beat >= 5
	end)
	local from = os.clock()
	local answer = ask("Play", player, Melody.Call)
	put(player, CFrame.new(-106, G + 3, 82)) -- away, in the kitchen
	local nearest, when = math.huge, 0
	until_(30, function()
		local away = ((her().Position - V(-72, G + 4.5, 122)) * V(1, 0, 1)).Magnitude
		if away < nearest then
			nearest, when = away, os.clock() - from
		end
		return false
	end)
	return `answer {answer.Result or "taken"}, waiting {answer.Waiting}, workroom {door()}; she comes within `
		.. string.format("%.1f studs of the stool after %.1f s\n    ", nearest, when)
		.. story(from)
end

function cases.hut()
	local player = D.Fresh()
	her("Place", { V(-20, G, 110), V(1, 0, 0) })
	called(player)
	put(player, CFrame.new(-61, -21, 32)) -- on the roof, unseen
	her("MovePlayer", { player, CFrame.new(98, G + 3, 96) })
	local ok, after = until_(60, function()
		return her().Scene == nil
	end)
	put(player, AT_HUT)
	ask("Repeat", player)
	local from = os.clock()
	local again = ask("hisCall", player)
	put(player, CFrame.new(98, G + 3, 96))
	until_(45, function()
		return her().Scene == nil and os.clock() - from > 3
	end)
	local p = piano()
	return `waited {ok}, {math.round(after)} s in all; again {again.Result or "sent"}; repeat now {p.Repeating}, call waiting `
		.. `{p.Waiting}\n    {story(from)}`
end

-- The repeat switch on and nobody answering, for five minutes.
function cases.alone()
	local player = D.Fresh()
	her("Place", { V(-20, G, 110), V(1, 0, 0) })
	called(player)
	ask("Repeat", player)
	put(player, CFrame.new(98, G + 3, 96))
	local from, waits, inside, errands = os.clock(), 0, false, {}
	local spent = 0
	local last = os.clock()
	until_(300, function()
		local s = her()
		local now = os.clock()
		if s.Scene == "Window" then
			spent += now - last
			waits += if inside then 0 else 1
		elseif s.Errand then
			errands[s.Errand] = true
		end
		inside, last = s.Scene == "Window", now
		return false
	end)
	local names = {}
	for name in errands do
		table.insert(names, name)
	end
	return `waits at the window {waits}, {math.round(spent)} s of {math.round(os.clock() - from)}; errands since: `
		.. `{table.concat(names, " ")}; call still waiting {piano().Waiting}, repeat {piano().Repeating}`
end

function cases.panel()
	local player = D.Fresh()
	called(player)
	local far = piano("Play", player, Melody.Answer).Result
	put(player, AT_PIANO)
	task.wait(1)
	ask("Piano", player)
	local one = piano().Session
	piano("Key", player, { one, 2 })
	piano("Key", player, { one, 4 })
	local half = piano().Notes
	put(player, CFrame.new(-61, G + 3, 103)) -- walked away
	task.wait(0.3)
	local away = piano()
	put(player, AT_PIANO)
	task.wait(1)
	ask("Piano", player)
	local two = piano().Session
	local old = piano("Key", player, { one, 7 }).Result
	local now = piano()
	piano("Key", player, { two, 0 })
	local left = piano()
	return `from afar {far}; half {half}; away: operator {away.Operator}, notes {away.Notes}; an old number: {old}, notes `
		.. `{now.Notes}; left: operator {left.Operator}, panel {player:GetAttribute("OpenPanel")}, call waiting {left.Waiting}`
end

function cases.light()
	local player = D.Fresh()
	her("Place", { V(-30, G, 121), V(1, 0, 0) })
	called(player)
	put(player, CFrame.lookAt(V(-66, G + 3, 121), V(-57, G + 3, 120)))
	local from = os.clock()
	player.Character:SetAttribute("Flashlight", true)
	local ended = until_(40, function()
		return her().Scene ~= "Window" and os.clock() - from > 3
	end)
	task.wait(1)
	return `{ended}\n    {story(from)}`
end

function D.Go(names)
	table.clear(lines)
	task.spawn(function()
		for _, name in names do
			local began = os.clock()
			local ok, said = pcall(cases[name])
			table.insert(lines, `{if ok then "" else "STOPPED "}{name} ({math.round(os.clock() - began)} s): {said}`)
		end
		table.insert(lines, "DONE")
	end)
	return "running"
end

function D.Lines()
	return table.concat(lines, "\n")
end

return D
