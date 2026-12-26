--!nocheck
-- The duet live, in Play (M8-C1a step 2; not a spec). MournerEnabled = true, RoundAdmitTime = 1, a normal frame rate.
--   Server:  D = require(game.ServerStorage.Tests.DuetRun)  D.Go({ "far", "window", "hunt", "closet" })   -- runs on; poll:
--            return D.Lines()
--   Cases of recognition, each a new expedition: far, window, hunt, closet, blow (the windup is out), found (Final is out);
--     dodged (the open blow misses), missed (Final is out and the body slips away: no second one); death, reset, blocked stop or disturb it.
--     states: from everything else she may be doing.
--     disconnect kicks the only player: run it last, the session is over after it.
--   Others: wrong (she comes to see), hut (called again by hand), alone (the repeat switch for five minutes), waitreset,
--     clues (what the team has read), light, panel (walking away drops the half answer, an old number is refused), dead (without the hammers), spam.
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
			elseif entry.what == "says" then
				table.insert(out, `{at} SAYS {entry.line or "-"}`)
			elseif entry.what == "hand" then
				table.insert(out, `{at} hand {entry.kind}{if entry.reaches then "" else " OUT OF REACH"}`)
			elseif entry.what == "strike" then
				table.insert(out, `{at} STRIKE {entry.where} {entry.result}`)
			elseif entry.what == "final" or entry.what == "caught" or entry.what == "step" or entry.what == "leave" then
				table.insert(out, `{at} closet: {entry.what}`)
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

function cases.blow(dodge) -- the windup is out when the fourth note sounds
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
	if dodge then
		put(player, CFrame.new(-61, G + 3, 103))
	end
	local began, after = until_(5, function()
		return her().Scene == "Recognition"
	end)
	task.wait(1)
	return `windup out {out}, answer {answer.Result or "accepted"}, pending {first.Pending} in {first.State}; recognition {began} `
		.. string.format("after %.2f s; ", after)
		.. `alive {player:GetAttribute("Agent") == "Alive"}\n    {story(from - 2)}`
end

function cases.dodged() -- the same, and the body is gone when it lands
	return cases.blow(true)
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

-- Final is out; the body slides to the other end of the rail before it is judged.
function cases.missed()
	local player = D.Fresh()
	called(player)
	put(player, CFrame.new(-77, G + 3, 118))
	local ok = inCloset(player, true)
	local eye = 0
	for _, entry in her().Log do
		if entry.what == "final" then
			eye = entry.u
		end
	end
	her("Want", { player, if eye > 0 then -1 else 1, true, false })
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

-- The other states she can be in, each provoked by what really leads to it, then a right answer.
function cases.states(only)
	local out = {}
	local safe = workspace.M8Night.Safe.Gatehouse.Position
	local function light(player) -- a flashlight in her eyes from far off, crouching. A body looks where its camera does
		put(player, CFrame.new(0, G + 3, 120))
		player.Character:SetAttribute("Stance", "Crouch")
		player.Character:SetAttribute("Flashlight", true)
		task.wait(0.5)
		local body = player.Character.HumanoidRootPart.CFrame
		local ahead = (body.LookVector * V(1, 0, 1)).Unit
		local at = body.Position + ahead * 25
		her("Place", { V(at.X, G, at.Z), -ahead })
	end
	local ways = {
		Routine = function() end,
		Search = function()
			her("Walk", V(-72, G + 3, 114))
		end,
		Alerted = light,
		Approach = light,
		Tend = function(player) -- the front door left open
			put(player, CFrame.new(-50, G + 3, 104))
			task.wait(1)
			her("Door", player)
			until_(3, function()
				return her().Door == "Open"
			end)
			put(player, CFrame.new(98, G + 3, 96))
			her("Place", { V(-72, G, 104), V(1, 0, 0) })
		end,
		Watch = function(player) -- hunted, then in a place she does not enter
			put(player, CFrame.new(safe.X, G + 3, safe.Z))
			her("Place", { V(safe.X, G, safe.Z + 14), V(0, 0, -1) })
			her("Watched", { player, "Parlour" })
			player.Character:SetAttribute("Flashlight", true)
		end,
	}
	for _, state in only or { "Routine", "Search", "Alerted", "Approach", "Tend", "Watch" } do
		local player = D.Fresh()
		called(player)
		put(player, CFrame.new(98, G + 3, 96))
		her("Place", { V(-20, G, 110), V(1, 0, 0) })
		ways[state](player)
		local there = until_(12, function()
			return her().State == state
		end)
		local from = os.clock()
		piano("Second", player)
		local first = her()
		local began, after = until_(5, function()
			return her().Scene == "Recognition"
		end)
		local how = string.format(
			"%s %s: from %s, %s after %.2f s",
			state,
			if there then "reached" else "NOT REACHED (proves nothing)", -- she may kill the body on the way there
			first.State,
			tostring(began),
			after
		)
		table.insert(out, `{how}, held {piano().Held}, workroom {door()}, {story(from)}`)
	end
	return "\n    " .. table.concat(out, "\n    ")
end

-- What the team's journal knows: only what somebody has read, and it goes with the expedition.
function cases.clues()
	D.Fresh({ "stationPower" })
	local out = { workspace:GetAttribute("Clues") }
	for _, fact in { "hisCall", "cluePhotograph", "clueSongbook", "clueInscription" } do
		local refusal = ServerStorage.ChapterTest:Invoke("Complete", fact).Refusal
		table.insert(out, `{fact} {refusal or ""} {workspace:GetAttribute("Clues")}`)
	end
	local at = piano().Layout.clues
	table.insert(out, `layout {at.cluePhotograph} {at.clueSongbook} {at.clueInscription}`)
	D.Fresh({})
	table.insert(out, `next expedition {workspace:GetAttribute("Clues")}`)
	return "\n    " .. table.concat(out, "\n    ")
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

-- Her words: nobody comes to the window (Where); the second wrong answer (Nerves), not the first.
function cases.voices()
	local player = D.Fresh()
	her("Place", { V(-20, G, 110), V(1, 0, 0) })
	called(player)
	put(player, CFrame.new(-77, G + 3, 118))
	her("Enter", { player, "Parlour" }) -- near the window and out of her sight
	local from = os.clock()
	until_(60, function()
		return her().Says == "Where"
	end)
	task.wait(9)
	her("Leave", player)
	task.wait(3)
	for _ = 1, 2 do
		if not piano().Waiting then
			called(player)
		end
		put(player, AT_PIANO)
		her("Place", { V(-45, G, 110), V(1, 0, 0) })
		ask("Play", player, Melody.Call)
		put(player, CFrame.new(-106, G + 3, 82))
		until_(30, function()
			return her().Says == "Nerves"
		end)
		task.wait(2)
	end
	return story(from)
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

-- Everything but the hammers: keys 4 and 7 are dead, the right answer is refused and his call goes on waiting.
function cases.dead()
	local player = D.Fresh({ "stationPower", "hisCall" })
	her("Place", { V(66, G, 86), V(1, 0, 0) })
	called(player)
	put(player, AT_PIANO)
	local site, heard = workspace.M8Chapter.Duet, {}
	local link = site:GetAttributeChangedSignal("Key"):Connect(function()
		local fields = string.split(site:GetAttribute("Key"), ";")
		table.insert(heard, fields[2] .. (if fields[4] == "1" then " dead" else ""))
	end)
	ask("Piano", player)
	for _, which in Melody.Answer do
		piano("Key", player, { piano().Session, which })
		task.wait(0.1)
	end
	link:Disconnect()
	local p = piano()
	return `keys {table.concat(heard, ", ")}; waiting {p.Waiting}, duet done {table.find(
		ServerStorage.ChapterTest:Invoke().Facts,
		"duet"
	) ~= nil}, ` .. `operator {p.Operator}, held {p.Held}, workroom {door()}`
end

-- The sender hammered for ten seconds, then once more after his answer.
function cases.spam()
	local player = D.Fresh()
	her("Place", { V(-20, G, 110), V(1, 0, 0) })
	put(player, AT_HUT)
	local from, sent, refused = os.clock(), 0, 0
	until_(10, function()
		if piano("hisCall", player).Result == "rate" then
			refused += 1
		else
			sent += 1
		end
		return false
	end)
	local scenes = 0
	for _, entry in her().Log do
		scenes += if entry.what == "scene" then 1 else 0
	end
	put(player, AT_PIANO)
	ask("Play", player, Melody.Answer)
	put(player, AT_HUT)
	task.wait(2)
	local again, switch = piano("hisCall", player), piano("Repeat", player)
	return `sent {sent}, refused {refused}, scenes begun {scenes}; after the answer: call {again.Result}, waiting `
		.. `{again.Waiting}, switch {switch.Result}, repeat {switch.Repeating}, scene {her().Scene}\n    {story(from)}`
end

function cases.disconnect()
	local player = D.Fresh()
	called(player)
	put(player, AT_PIANO)
	ask("Play", player, Melody.Answer)
	task.wait(5)
	ask("Piano", player) -- and at the keys once more
	local before, sat = her(), piano().Operator
	player:Kick("test")
	task.wait(0.3)
	local gone, p = her(), piano()
	local ended, after = until_(100, function()
		return her().Scene == nil
	end)
	return `in {before.Scene}, operator {sat}; at once: operator {p.Operator}, scene {gone.Scene}, held {p.Held}; `
		.. string.format("scene over %s after %.1f s, ", tostring(ended), after)
		.. `present {her().Present}, held {piano().Held}, workroom {door()}`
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

function D.Go(names, argument)
	table.clear(lines)
	task.spawn(function()
		for _, name in names do
			local began, frames = os.clock(), 0
			local link = game:GetService("RunService").Heartbeat:Connect(function()
				frames += 1
			end)
			local ok, said = pcall(cases[name], argument)
			link:Disconnect()
			local time = os.clock() - began -- below about 50 FPS the window was in the background: times count for nothing
			local how = `{math.round(time)} s, {math.round(frames / time)} FPS`
			table.insert(lines, `{if ok then "" else "STOPPED "}{name} ({how}): {said}`)
		end
		table.insert(lines, "DONE")
	end)
	return "running"
end

function D.Lines()
	return table.concat(lines, "\n")
end

return D
