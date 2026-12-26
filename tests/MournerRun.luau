--!strict
-- Live checks of the Mourner (M8-C1a), run on the server during Play with ServerStorage attribute MournerEnabled = true:
--   return require(game.ServerStorage.Tests.MournerRun).Places()
-- Everything goes through ServerStorage.MournerTest, so the real rules decide; bodies are moved, not walked, by the test.
-- Evidence: simulated. A Studio window that is not in front runs physics slower than real time: check `fps` first.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")

local Strike = require(ServerScriptService.Server.Strike)

local MournerRun = {}

local OPEN = Vector3.new(-10, -36, 121) -- free yard for 45 studs eastward
MournerRun.Open = OPEN

local function hook(command: string?, arg: any): any
	return (ServerStorage:FindFirstChild("MournerTest") :: BindableFunction):Invoke(command, arg)
end
MournerRun.Hook = hook

local function counter(): () -> number
	local frames, began = 0, os.clock()
	local connection = RunService.Heartbeat:Connect(function()
		frames += 1
	end)
	return function(): number
		connection:Disconnect()
		return math.round(frames / (os.clock() - began))
	end
end

local function until_(seconds: number, done: () -> boolean): boolean
	local ends = os.clock() + seconds
	while not done() do
		if os.clock() > ends then
			return false
		end
		task.wait(0.1)
	end
	return true
end
MournerRun.Until = until_

function MournerRun.Count(log: { any }, what: string): number
	local n = 0
	for _, entry in log do
		if entry.what == what then
			n += 1
		end
	end
	return n
end

-- Walks her to every search place and in front of every closet above ground, one after the other.
function MournerRun.Places(only: string?): string
	local fps = counter()
	local night = workspace:FindFirstChild("M8Night") :: Instance
	local goals: { { name: string, at: Vector3 } } = {}
	for _, place in (night:FindFirstChild("Places") :: Instance):GetChildren() do
		table.insert(goals, { name = place.Name, at = (place :: BasePart).Position + Vector3.new(0, 2.5, 0) })
	end
	for _, closet in (night:FindFirstChild("Closets") :: Instance):GetChildren() do
		local inside = closet:FindFirstChild("Inside") :: BasePart
		local at = (inside.CFrame * CFrame.new(0, -1, -inside.Size.Z / 2 - 3.2)).Position
		if at.Y > -60 then
			table.insert(goals, { name = `closet {closet.Name}`, at = at })
		end
	end
	table.sort(goals, function(a, b)
		return a.name < b.name
	end)
	local out = {}
	local reached = 0
	for _, goal in goals do
		if only and not string.find(goal.name, only) then
			continue
		end
		local began = os.clock()
		hook("Walk", goal.at)
		local ok = until_(90, function()
			local s = hook()
			local offset = s.Position - goal.at
			return Vector3.new(offset.X, 0, offset.Z).Magnitude < 3.2 and math.abs(offset.Y) < 4 or s.State ~= "Search"
		end)
		local s = hook()
		local offset = s.Position - goal.at
		if ok and offset.Magnitude < 5 then
			reached += 1
		else
			table.insert(out, `NOT {goal.name}: {s.State} at {s.Position} after {math.round(os.clock() - began)} s`)
		end
	end
	local s = hook()
	table.insert(out, 1, `reached {reached} of {#goals}; stuck {MournerRun.Count(s.Log, "stuck")}; fps {fps()}`)
	return table.concat(out, "\n")
end

-- Leaves her alone and reports what her evening was. Errands and doors are counted from the log and the attributes.
function MournerRun.Evening(seconds: number): string
	local fps = counter()
	local visits: { [string]: number } = {}
	local last: string? = nil
	local doors, state = 0, nil
	local furthest = 0
	local still, position = 0, nil
	local before = hook().Cost
	local unreachable, placed = before.unreachable, before.placed
	local ends = os.clock() + seconds
	while os.clock() < ends do
		local s = hook()
		if s.Present then
			local key = if s.Staying then `{s.Errand}{s.Stop}` else nil
			if key and key ~= last then
				visits[key] = (visits[key] or 0) + 1
			end
			last = key
			if s.Door ~= state then
				state = s.Door
				doors += if state == "Open" then 1 else 0
			end
			if position and (s.Position - position).Magnitude < 0.5 and not s.Staying then
				still += 1
				furthest = math.max(furthest, still)
			else
				still = 0
			end
			position = s.Position
		end
		task.wait(1)
	end
	local after = hook().Cost
	local list = {}
	for key, n in visits do
		table.insert(list, `{key} {n}`)
	end
	table.sort(list)
	if not (workspace:FindFirstChild("Mourner") :: any).PrimaryPart then
		return "her body is gone"
	end
	return `{seconds} s, fps {fps()}: {table.concat(list, ", ")} | door opened {doors} | unreachable `
		.. `{after.unreachable - unreachable}, placed {after.placed - placed}, failed ticks {after.failed}, longest stop on the way {furthest} s | step `
		.. `{string.format("%.3f", after.total / after.steps * 1000)} ms mean, {string.format("%.2f", after.most * 1000)} ms most`
end

-- Out of any closet first.
function MournerRun.Out(player: Player)
	hook("Leave", player)
	until_(5, function()
		return player:GetAttribute("Closet") == nil
	end)
end

-- Puts the player and her somewhere, clean, and waits for one of the states or a strike.
function MournerRun.Scene(her: Vector3, facing: Vector3, me: CFrame, crouch: boolean?)
	local player = MournerRun.Me()
	MournerRun.Out(player)
	hook("MovePlayer", { player, me })
	local character = player.Character :: Model
	character:SetAttribute("Stance", if crouch then "Crouch" else "Walk")
	hook("Place", { her, facing })
	hook("Clear")
end

-- Stands still in front of her in the open: every step from first notice to the strike, with its times.
function MournerRun.Caught(distance: number, seconds: number): string
	local player = MournerRun.Me()
	MournerRun.Scene(OPEN, Vector3.xAxis, CFrame.new(OPEN + Vector3.new(distance, 3, 0)))
	local ends = os.clock() + seconds
	local began = os.clock()
	local sure = nil
	repeat
		task.wait(0.05)
		local s = hook()
		local person = s.People[player.Name]
		if person and person.Certainty >= 1 and not sure then
			sure = os.clock() - began
		end
	until MournerRun.Count(s.Log, "strike") > 0 or os.clock() > ends
	local out = { `certain after {sure and math.round(sure * 100) / 100} s at {distance} studs` }
	for _, entry in hook().Log do
		local line = `{string.format("%.2f", entry.t - began)} {entry.what}`
		for key, value in entry do
			if key ~= "what" and key ~= "t" then
				line ..= ` {key}={if type(value) == "number" then math.round(value * 100) / 100 else tostring(value)}`
			end
		end
		table.insert(out, line)
	end
	return table.concat(out, "\n")
end

-- Plays one confrontation: the player is put into `closet`, she has seen it and comes. habit decides each tick what the
-- body wants, given her side and phase: (side, phase, u, now) -> direction, fast, lean. Returns what happened.
function MournerRun.Visit(closet: string, habit: (string?, string?, number, number) -> (number, boolean, boolean)): any
	local player = MournerRun.Me()
	local model = (workspace:FindFirstChild("M8Night") :: any).Closets[closet]
	local inside: BasePart = model.Inside
	MournerRun.Out(player)
	local front = inside.CFrame * CFrame.new(0, 0, -inside.Size.Z / 2 - 4)
	local floor = inside.Position.Y - 4
	hook("MovePlayer", { player, CFrame.new(front.X, floor + 3, front.Z) })
	task.wait(0.3)
	local far = inside.CFrame * CFrame.new(0, 0, -inside.Size.Z / 2 - 9)
	hook("Place", { Vector3.new(far.X, floor, far.Z), -inside.CFrame.LookVector })
	hook("Clear")
	local refusal = hook("Enter", { player, closet })
	if refusal then
		return { result = refusal }
	end
	until_(4, function()
		return hook("Rail", player) ~= nil
	end)
	hook("Watched", { player, closet })
	local began = os.clock()
	local result = "timeout"
	until_(60, function()
		local s = hook()
		local body = hook("Rail", player)
		if body then
			local d, fast, lean = habit(model:GetAttribute("Side"), model:GetAttribute("Phase"), body.u, os.clock())
			hook("Want", { player, d, fast, lean })
		end
		if MournerRun.Count(s.Log, "strike") > 0 then
			result = "caught"
		elseif MournerRun.Count(s.Log, "leave") > 0 then
			result = "survived"
		else
			return false
		end
		return true
	end)
	return { result = result, seconds = os.clock() - began, log = hook().Log }
end

-- Alive, above ground, and she is there. After a death this waits for the return or the next expedition.
function MournerRun.Ready(): Player?
	local ok = until_(90, function()
		local player = MournerRun.Me()
		return player ~= nil and player:GetAttribute("Agent") == "Alive" and hook().Present == true
	end)
	task.wait(0.5)
	return if ok then MournerRun.Me() else nil
end

local function strikeOf(log: { any }): any
	for i = #log, 1, -1 do
		if log[i].what == "strike" then
			return log[i]
		end
	end
	return nil
end

local function seconds(value: number?): string
	return if value then string.format("%.2f", value) else "none"
end

-- Every fault of the answer, in the open and inside a closet, against a player who does nothing to save themselves. The
-- victim's own screen is read afterwards on the client (ReplicatedStorage.MournerInspect): that is the evidence.
function MournerRun.Faults(faults: { number? }): string
	local out = {}
	for _, fault in faults :: { any } do
		for _, where in { "open", "closet" } do
			local player = MournerRun.Ready()
			if not player then
				table.insert(out, "not ready")
				continue
			end
			player:SetAttribute("TestAnswer", if fault == 0 then nil else fault)
			task.wait(0.5)
			local entry
			if where == "open" then
				MournerRun.Caught(15, 40)
				entry = strikeOf(hook().Log)
			else
				entry = strikeOf(MournerRun.Visit("Stairs", function()
					return 0, false, false
				end).log or {})
			end
			player:SetAttribute("TestAnswer", nil)
			table.insert(
				out,
				if entry
					then `fault {fault} {where}: {entry.result} {if entry.confirmed then "confirmed" else "UNCONFIRMED"}; `
						.. `since warning {seconds(entry.sinceWarning)}, its answer {seconds(entry.sinceAnswer)}; `
						.. `since last cue {seconds(entry.sinceLast)}, its answer {seconds(entry.sinceLastAnswer)}`
					else `fault {fault} {where}: no strike`
			)
		end
	end
	return table.concat(out, "\n")
end

-- Somebody she hunts disappears round a corner into a closet, unseen, and keeps still until her evening goes on.
function MournerRun.Unseen(names: { string }, seenAt: Vector3, her: Vector3): string
	local out = {}
	for _, name in names do
		local player = MournerRun.Ready()
		if not player then
			table.insert(out, "not ready")
			continue
		end
		local inside: BasePart = (workspace:FindFirstChild("M8Night") :: any).Closets[name].Inside
		local floor = inside.Position.Y - 4
		local front = (inside.CFrame * CFrame.new(0, 0, -inside.Size.Z / 2 - 4)).Position
		local facing = (seenAt - her) * Vector3.new(1, 0, 1)
		MournerRun.Scene(her, facing.Unit, CFrame.new(seenAt + Vector3.new(0, 3, 0)))
		local hunted = until_(15, function()
			return hook().State == "Hunt"
		end)
		hook("MovePlayer", { player, CFrame.new(front.X, floor + 3, front.Z) })
		local refusal = hook("Enter", { player, name })
		local nearest = math.huge
		local searched = false
		local calm = until_(90, function()
			local s = hook()
			searched = searched or s.State == "Search"
			nearest = math.min(nearest, (s.Position - inside.Position).Magnitude)
			return searched and (s.State == "Routine" or s.State == "Return")
		end)
		local log = hook().Log
		local bad = MournerRun.Count(log, "strike") + MournerRun.Count(log, "visit") + MournerRun.Count(log, "empty")
		table.insert(
			out,
			`{name}: hunted {hunted}, entry {refusal or "ok"}, seen entering {MournerRun.Count(log, "entered") > 0}, searched `
				.. `{searched}, over {calm}, she came within {math.round(nearest)}, doors opened or strikes {bad}, `
				.. `alive {player:GetAttribute("Agent") == "Alive"}, still hidden {player:GetAttribute("Closet") == name}`
		)
	end
	return table.concat(out, "\n")
end

MournerRun.Habits = {
	-- Watches her and goes where she cannot see; slowly, as somebody who knows the rule.
	careful = function(side: string?, _: string?, u: number): (number, boolean, boolean)
		if side == "Left" then
			return -1, false, false
		elseif side == "Right" then
			return 1, false, false
		elseif side == "Middle" then
			return if u >= 0 then 1 else -1, false, false
		end
		return 0, false, false
	end,
	still = function(): (number, boolean, boolean)
		return 0, false, false
	end,
	left = function(): (number, boolean, boolean)
		return -1, false, false
	end,
	pacing = function(_: string?, _: string?, _: number, now: number): (number, boolean, boolean)
		return if now % 4 < 2 then -1 else 1, true, false
	end,
	peeking = function(): (number, boolean, boolean)
		return 0, false, true
	end,
} :: { [string]: (string?, string?, number, number) -> (number, boolean, boolean) }

-- Live confrontations with fixed habits. Diagnosis, not a quota.
function MournerRun.Habit(closet: string, habit: string, times: number): string
	local lived, total, confirmedDeaths, deaths = 0, 0, 0, 0
	for _ = 1, times do
		if not MournerRun.Ready() then
			break
		end
		local r = MournerRun.Visit(closet, MournerRun.Habits[habit])
		if r.result == "survived" then
			lived += 1
			total += r.seconds
		elseif r.result == "caught" then
			deaths += 1
			local entry = strikeOf(r.log)
			confirmedDeaths += if entry and entry.confirmed then 1 else 0
			until_(5, function() -- the death takes a moment to reach the roster
				return MournerRun.Me():GetAttribute("Agent") ~= "Alive"
			end)
		else
			return `{closet} {habit}: {r.result}`
		end
	end
	local mean = if lived > 0 then string.format("%.1f s", total / lived) else "-"
	return `{closet} {habit}: lived {lived} of {times}, mean {mean}; {confirmedDeaths} of {deaths} deaths confirmed`
end

-- She walks up to every closet above ground and looks round in front of it while somebody unseen is inside.
-- habit "still": she must never find out. "peeking": she must.
function MournerRun.InFront(habit: string, only: { string }?): string
	local found, all, out = 0, 0, {}
	for _, model in (workspace:FindFirstChild("M8Night") :: any).Closets:GetChildren() do
		local inside: BasePart = model.Inside
		if inside.Position.Y < -60 or (only and not table.find(only, model.Name)) then
			continue
		end
		local player = MournerRun.Ready()
		if not player then
			return "not ready"
		end
		all += 1
		local floor = inside.Position.Y - 4
		local front = (inside.CFrame * CFrame.new(0, 0, -inside.Size.Z / 2 - 3.2)).Position
		MournerRun.Out(player)
		hook("MovePlayer", { player, CFrame.new(front.X, floor + 3, front.Z) })
		task.wait(0.2)
		hook("Place", { Vector3.new(-51, -36, 103), Vector3.xAxis }) -- outside, looking away
		hook("Clear")
		local refusal = hook("Enter", { player, model.Name })
		task.wait(1)
		local back = (inside.CFrame * CFrame.new(0, 0, -inside.Size.Z / 2 - 6)).Position
		hook("Place", { Vector3.new(back.X, floor, back.Z), -inside.CFrame.LookVector })
		hook("Walk", Vector3.new(front.X, floor + 3, front.Z))
		local ends = os.clock() + 9
		local seen = false
		while os.clock() < ends and not seen do
			local d, fast, lean = MournerRun.Habits[habit](nil, nil, 0, os.clock())
			hook("Want", { player, d, fast, lean })
			seen = hook().State == "Closet"
			task.wait(0.1)
		end
		if seen then
			found += 1
		end
		local log = hook().Log
		if refusal or MournerRun.Count(log, "strike") > 0 or (seen == (habit == "still")) then
			table.insert(out, `{model.Name}: entry {refusal or "ok"}, found {seen}`)
		end
	end
	return `{habit}: found {found} of {all}. Unexpected: {if #out > 0 then table.concat(out, "; ") else "none"}`
end

-- She goes out by the front door and back in, on her errands. In every frame the opening must give one answer to eyes,
-- bodies and strikes, and she must shut it behind her.
function MournerRun.Door(outside: string, within: string): string
	local player = MournerRun.Ready()
	if not player then
		return "not ready"
	end
	MournerRun.Out(player)
	hook("MovePlayer", { player, CFrame.new(-104, -33, 60) }) -- far from both sides
	local frames, wrong, states, order = 0, 0, {}, {}
	local connection = RunService.Heartbeat:Connect(function()
		local state = hook().Door
		if order[#order] ~= state then
			table.insert(order, state)
		end
		local her = workspace:FindFirstChild("Mourner")
		local from, to = Vector3.new(-53, -32, 103), Vector3.new(-60, -32, 103)
		local eyes = RaycastParams.new()
		eyes.FilterDescendantsInstances = { her :: any, player.Character :: any }
		local bodies = OverlapParams.new()
		bodies.FilterDescendantsInstances = { her :: any, player.Character :: any }
		bodies.RespectCanCollide = true
		local seen = workspace:Raycast(from, to - from, eyes) == nil
		local walked = #workspace:GetPartBoundsInBox(CFrame.new(-56.5, -32.5, 103), Vector3.new(4, 4, 2), bodies) == 0
		local struck = Strike.ClearLine(from, to, her)
		frames += 1
		states[state] = (states[state] or 0) + 1
		if seen ~= walked or walked ~= struck or seen == (state == "Shut") then
			wrong += 1
		end
	end)
	local out = {}
	for _, way in { { -66, 1, outside }, { -46, -1, within } } do
		local start, direction = way[1] :: number, way[2] :: number
		hook("Place", { Vector3.new(start, -36, 103), Vector3.new(direction, 0, 0) })
		hook("Errand", way[3])
		local through = until_(40, function()
			return (hook().Position.X + 56.5) * direction > 1
		end)
		local shut = until_(15, function()
			return hook().Door == "Shut"
		end)
		table.insert(out, `{way[3]}: through {through}, shut behind her {shut}`)
	end
	connection:Disconnect()
	return `{table.concat(out, "; ")} | states {table.concat(order, " ")} | {frames} frames, {wrong} with contradicting answers`
end

-- C1a.5. Something is out of order; she must find out by looking, set it right within reach and, the first time, search.
-- what: "door" (left open by a player), "photograph" (taken), "chair" (the dining room searched, nobody there; the lamp
-- follows). expected: false for the prevention: door shut again, photograph put back.
function MournerRun.Disturbed(what: string, expected: boolean): string
	local player = MournerRun.Ready()
	if not player then
		return "not ready"
	end
	MournerRun.Out(player)
	local photograph = ServerStorage:FindFirstChild("PhotographTest") :: BindableFunction
	local things = (workspace:FindFirstChild("M8Night") :: any).Things
	local chairAt = things.Chair.Seat.Position
	if what == "photograph" then
		hook("MovePlayer", { player, CFrame.lookAlong(Vector3.new(-72.6, -33, 81), -Vector3.zAxis) })
		task.wait(1.2) -- the rate limit, and the body on its feet
		local answer = photograph:Invoke("Take", player)
		if answer.State ~= "Held" then
			return `not taken: {answer.Answer}`
		elseif not expected then
			task.wait(1)
			answer = photograph:Invoke("Back", player)
			if answer.State ~= "Cabinet" then
				return `not put back: {answer.Answer}`
			end
		end
	elseif what == "door" then
		hook("MovePlayer", { player, CFrame.lookAlong(Vector3.new(-62, -33, 103), Vector3.xAxis) })
		task.wait(1.2)
		hook("Door", player)
		task.wait(1.5)
		if not expected then
			hook("Door", player)
			task.wait(1)
		end
	end
	hook("MovePlayer", { player, CFrame.new(-104, -33, 60) }) -- nobody in the house
	if what == "door" then
		hook("Place", { Vector3.new(-68, -36, 108), -Vector3.zAxis })
		hook("Errand", "window")
	elseif what == "photograph" then
		hook("Place", { Vector3.new(-66, -36, 91.5), -Vector3.zAxis })
		hook("Errand", "cabinet")
	else
		hook("Place", { Vector3.new(-68, -36, 100), -Vector3.zAxis })
		hook("Walk", (workspace:FindFirstChild("M8Night") :: any).Places.Dining.Position + Vector3.new(0, 2.5, 0))
	end
	hook("Clear")
	local began, states, silent, first = os.clock(), {}, 0, nil
	until_(40, function()
		local s = hook()
		if states[#states] ~= s.State then
			table.insert(states, s.State)
		end
		if s.State == "Tend" then
			first = first or os.clock() - began
			silent += if s.Hums then 0 else 0.1
		end
		return #states > 2 and (s.State == "Return" or s.State == "Routine") and first ~= nil
	end)
	local did = {}
	for _, entry in hook().Log do
		if entry.what == "hand" then
			table.insert(
				did,
				`{entry.kind} at {string.format("%.1f", entry.distance)}{if entry.reaches then "" else " OUT OF REACH"}`
			)
		end
	end
	local lamp = "?"
	for _, value in (workspace:FindFirstChild("M8Night") :: any).Lamps:GetChildren() do
		if value:GetAttribute("Dining") then
			lamp = tostring(value.Value.Brightness)
		end
	end
	local moved = (things.Chair.Seat.Position - chairAt).Magnitude
	local ok = (first ~= nil) == expected and (not expected or #did > 0)
	return `{if ok then "ok" else "UNEXPECTED"} {what} (expected {expected}): noticed after {seconds(first)} s, `
		.. `states {table.concat(states, " ")}, silent {math.round(silent)} s, hands: {table.concat(did, ", ")}; `
		.. `door {hook().Door}, chair moved {string.format("%.1f", moved)}, dining lamp {lamp}`
end

-- The front door left open and seen from the yard, `times` times in one run: only the first is an event, and each time
-- she has to end up shutting it. C1a.7: she once stopped in the opening and was in her own way.
function MournerRun.LeftOpen(times: number): string
	local player = MournerRun.Ready()
	if not player then
		return "not ready"
	end
	local lines = {}
	for i = 1, times do
		MournerRun.Out(player)
		hook("MovePlayer", { player, CFrame.lookAlong(Vector3.new(-62, -33, 103), Vector3.xAxis) })
		task.wait(1.2)
		if hook().Door ~= "Open" then
			hook("Door", player)
		end
		task.wait(1.5)
		hook("MovePlayer", { player, CFrame.new(-104, -33, 60) }) -- nobody about
		hook("Place", { Vector3.new(-38, -36, 103), -Vector3.xAxis })
		hook("Clear")
		local began, states = os.clock(), {}
		local shut = until_(30, function()
			local s = hook()
			if states[#states] ~= s.State then
				table.insert(states, s.State)
			end
			return s.Door == "Shut"
		end)
		until_(30, function() -- and she goes on with her evening
			local s = hook()
			if states[#states] ~= s.State then
				table.insert(states, s.State)
			end
			return s.State == "Routine"
		end)
		table.insert(
			lines,
			`{if shut then "ok" else "UNEXPECTED"} time {i}: door {hook().Door} after {seconds(os.clock() - began)}; `
				.. table.concat(states, " ")
		)
	end
	return table.concat(lines, "\n")
end

-- The exploits the plan wants tried on purpose (section 3). C1a.7.
-- The front door shut in her face again and again, while she hunts whoever stands behind it. late: seconds from the door
-- being open until the next request arrives; no player is faster than about 0.15 (their connection, twice, and a frame).
function MournerRun.DoorInFace(late: number, time: number): string
	local player = MournerRun.Ready()
	if not player then
		return "not ready"
	end
	MournerRun.Out(player)
	if hook().Door ~= "Open" then
		hook("MovePlayer", { player, CFrame.new(-61, -33, 103) })
		task.wait(1)
		hook("Door", player)
		task.wait(1)
	end
	MournerRun.Scene(Vector3.new(-34, -36, 103), -Vector3.xAxis, CFrame.new(-61, -33, 103))
	local hunted = until_(12, function()
		return hook().State == "Hunt" and hook().Position.X < -45
	end)
	hook("Door", player)
	local shuts, tries, inside, began, wasOpen = 1, 1, nil, os.clock(), false
	while os.clock() - began < time and not inside do
		task.wait()
		local s = hook()
		local open = s.Door == "Open"
		if open and not wasOpen then
			task.wait(late)
			tries += 1
			hook("Door", player)
			shuts += if hook().Door == "Shutting" then 1 else 0
		end
		wasOpen = open
		inside = if s.Position.X < -58 then os.clock() - began else nil
	end
	return `door in her face, {late} s late: hunted {hunted}, shut {shuts} of {tries} times, `
		.. (if inside then `she is in after {math.round(inside * 10) / 10} s` else `KEPT OUT for {time} s`)
end

-- In and out of a safe place in front of her eyes. How much of the time does one person at no risk keep her there?
function MournerRun.SafeDoor(time: number): string
	local player = MournerRun.Ready()
	if not player then
		return "not ready"
	end
	local within, without = CFrame.new(-5, -33, 141), CFrame.new(-5, -33, 131)
	MournerRun.Scene(Vector3.new(-5, -36, 108), Vector3.zAxis, without)
	local began, busy, last, warnings, nextMove, out = os.clock(), 0, os.clock(), 0, 0, false
	local story, state = {}, ""
	while os.clock() - began < time and player:GetAttribute("Agent") == "Alive" do
		task.wait(0.1)
		local s, now = hook(), os.clock()
		busy += if s.State == "Routine" or s.State == "Return" then 0 else now - last
		last = now
		if s.State ~= state then
			state = s.State
			table.insert(story, `{math.round(now - began)} {state}`)
		end
		-- Out until she turns to them, then back in for five seconds.
		if out and MournerRun.Count(s.Log, "cue") > warnings then
			warnings, out, nextMove = MournerRun.Count(s.Log, "cue") + 1, false, now + 5
			hook("MovePlayer", { player, within })
		elseif not out and now >= nextMove then
			warnings, out = MournerRun.Count(s.Log, "cue"), true
			hook("MovePlayer", { player, without })
		end
	end
	return `safe doorway: alive {player:GetAttribute("Agent") == "Alive"}, she was busy with them {math.round(
		busy / (os.clock() - began) * 100
	)} % of {time} s; {table.concat(story, ", ", 1, math.min(#story, 24))}`
end

-- Two lights in turn, at two places, nobody in view: how long does each one hold her?
function MournerRun.TwoLights(time: number): string
	local player = MournerRun.Ready()
	if not player then
		return "not ready"
	end
	local spots = { CFrame.new(-10, -33, 122), CFrame.new(-10, -33, 92) }
	MournerRun.Scene(Vector3.new(-40, -36, 107), Vector3.xAxis, CFrame.new(-104, -33, 60))
	local character = player.Character :: Model
	local began, busy, last, hunts, i = os.clock(), 0, os.clock(), 0, 1
	while os.clock() - began < time and player:GetAttribute("Agent") == "Alive" do
		-- Lit for two seconds facing away from her, dark and gone for three.
		hook("MovePlayer", { player, spots[i] * CFrame.Angles(0, -math.pi / 2, 0) })
		character:SetAttribute("Flashlight", true)
		task.wait(2)
		character:SetAttribute("Flashlight", false)
		hook("MovePlayer", { player, CFrame.new(-104, -33, 60) })
		for _ = 1, 30 do
			task.wait(0.1)
			local s = hook()
			busy += if s.State == "Routine" or s.State == "Return" then 0 else os.clock() - last
			last = os.clock()
			hunts += if s.State == "Hunt" then 1 else 0
		end
		i = 3 - i
	end
	return `two lights in turn: alive {player:GetAttribute("Agent") == "Alive"}, hunts {hunts}, busy {math.round(
		busy / (os.clock() - began) * 100
	)} % of {time} s`
end

-- Crouched behind her for a while: does she notice at that distance? She must not beyond Sight.Close.
function MournerRun.Behind(distance: number, time: number): string
	local player = MournerRun.Ready()
	if not player then
		return "not ready"
	end
	MournerRun.Scene(Vector3.new(4, -36, 120), Vector3.xAxis, CFrame.new(4 - distance, -33, 120), true)
	hook("Errand", "gate")
	local ends, noticed = os.clock() + time, false
	while os.clock() < ends and not noticed do
		task.wait(0.05)
		local s = hook()
		local character = player.Character :: Model
		local her = (workspace:FindFirstChild("Mourner") :: Model).PrimaryPart :: BasePart
		local back = her.Position - her.CFrame.LookVector * distance
		character:PivotTo(CFrame.new(back.X, character:GetPivot().Y, back.Z))
		noticed = s.State == "Alerted" or s.State == "Hunt"
	end
	return `crouched {distance} behind her for {time} s: noticed {noticed}`
end

-- The client says it crouches, 25 studs away in the open, and runs across. She must see a runner.
function MournerRun.Claim(): string
	local player = MournerRun.Ready()
	if not player then
		return "not ready"
	end
	local out = {}
	for _, speed in { 6, 20 } do
		MournerRun.Scene(OPEN, Vector3.xAxis, CFrame.new(OPEN + Vector3.new(26, 3, -14)), true)
		task.wait(1.5)
		local character = player.Character :: Model
		local ends, seen = os.clock() + 1.4, false
		local z = -14
		while os.clock() < ends do
			local dt = task.wait()
			z += speed * dt
			character:PivotTo(CFrame.new(OPEN + Vector3.new(26, 3, z)))
			character:SetAttribute("Stance", "Crouch")
			seen = seen or hook().People[player.Name] ~= nil
		end
		table.insert(out, `claims to crouch at {speed} studs per second: seen {seen}`)
	end
	return table.concat(out, "; ")
end

-- Somebody stands still in full view in every safe place while she stands outside it: she must never start a hunt.
function MournerRun.SafeRooms(): string
	local out = {}
	for _, zone in (workspace:FindFirstChild("M8Night") :: any).Safe:GetChildren() do
		local player = MournerRun.Ready()
		if not player then
			return "not ready"
		end
		MournerRun.Out(player)
		local floors = {} -- the culvert is an L: its middle has no floor
		for x = -0.4, 0.4, 0.1 do
			for z = -0.4, 0.4, 0.1 do
				local at = zone.Position + Vector3.new(zone.Size.X * x, 0, zone.Size.Z * z)
				local floor = workspace:Raycast(at, Vector3.new(0, -zone.Size.Y, 0))
				if floor and floor.Normal.Y > 0.99 then
					table.insert(floors, floor.Position)
				end
			end
		end
		local stand = floors[math.ceil(#floors / 2)]
		hook("MovePlayer", { player, CFrame.new(stand + Vector3.new(0, 3, 0)) })
		local spot = floors[1]
		for _, floor in floors do -- about six studs away on the same floor, looking straight at them
			if math.abs((floor - stand).Magnitude - 6) < math.abs((spot - stand).Magnitude - 6) then
				spot = floor
			end
		end
		hook("Place", { spot, (stand - spot).Unit })
		local hunts = 0
		local ends = os.clock() + 8
		while os.clock() < ends do
			local s = hook()
			hunts += if s.State == "Hunt" or s.State == "Attack" then 1 else 0
			task.wait(0.1)
		end
		local still = (hook().Position - stand).Magnitude < 40 and (player.Character :: Model):GetPivot().Y > stand.Y
		table.insert(out, `{zone.Name}: hunted {hunts > 0}, both still there {still}`)
	end
	return table.concat(out, "; ")
end

-- What she notices from her errands, by her real eyes: how much of the ground floor and of the yard, and how fast.
-- Diagnosis for tuning indoor and outdoor sight, not a criterion.
function MournerRun.SightMap(step: number): string
	local out = {}
	local night = workspace:FindFirstChild("M8Night") :: any
	local notice = require(ReplicatedStorage.Shared.Config.Mourner).Notice
	local areas = {
		house = { from = Vector3.new(-104, -36, 62), to = Vector3.new(-59, -36, 124) },
		yard = { from = Vector3.new(-50, -36, 60), to = Vector3.new(50, -36, 126) },
	}
	for _, view in { { "cabinet", "house" }, { "window", "house" }, { "step", "yard" }, { "gate", "yard" } } do
		local stop: BasePart = night.Errands[view[1]]["1"]
		local area = areas[view[2]]
		for _, stance in { "Walk", "Crouch" } do
			local points, seen, fast = 0, 0, 0
			for x = area.from.X, area.to.X, step do
				for z = area.from.Z, area.to.Z, step do
					local player = MournerRun.Me()
					local floor = workspace:Raycast(Vector3.new(x, -30, z), Vector3.new(0, -8, 0))
					if
						player:GetAttribute("Agent") ~= "Alive"
						or not floor
						or math.abs(floor.Position.Y + 36) > 0.5
					then
						continue
					end
					local character = player.Character :: Model
					hook("MovePlayer", { player, CFrame.new(x, -33, z) })
					character:SetAttribute("Stance", stance)
					hook("Place", { stop.Position - Vector3.new(0, stop.Position.Y + 36, 0), stop.CFrame.LookVector })
					task.wait(0.22)
					local person = hook().People[player.Name]
					points += 1
					if person and person.Rate > 0 then
						seen += 1
						fast += if notice / person.Rate <= 1 then 1 else 0
					end
				end
			end
			table.insert(out, `{view[1]} ({view[2]}, {stance}): sees {seen} of {points}, within a second {fast}`)
		end
	end
	return table.concat(out, "\n")
end

-- Pressed against a corner, where the engine starts no path: she must get away by herself, every time.
function MournerRun.Corners(): string
	local out = {}
	for _, spot in
		{
			Vector3.new(-42.44, -36, 99.98), -- pipe rack
			Vector3.new(-58, -36, 106),
			Vector3.new(-55, -36, 82),
			Vector3.new(-55, -36, 96),
		}
	do
		local before = hook().Cost
		local unreachable, placed = before.unreachable, before.placed
		hook("Place", { spot, Vector3.new(0, 0, -1) })
		hook("Walk", Vector3.new(-58, -33, 20))
		local away = until_(20, function()
			return (hook().Position - spot).Magnitude > 15
		end)
		local after = hook().Cost
		table.insert(
			out,
			`{spot}: away {away}, unreachable {after.unreachable - unreachable}, placed {after.placed - placed}, `
				.. `failed ticks {after.failed}`
		)
	end
	return table.concat(out, "\n")
end

-- From the west into the generator house: the engine's path has a point inside the wall beside that doorway (#091).
function MournerRun.Doorway(times: number): string
	local reached = 0
	for _ = 1, times do
		hook("Place", { Vector3.new(38, -36, 91), Vector3.xAxis })
		if string.find(MournerRun.Places("^PlantHall$"), "reached 1", 1, true) then
			reached += 1
		end
	end
	return `into the generator house from the west: {reached} of {times}`
end

-- Her words in a new night, each brought about by what really leads to it (#098). Expected: Crazy | GetOut ComeOut Worse |
-- Wrong Help | Wrong Laugh CatchFirst | CatchLater. The piano's two lines: DuetRun "voices".
function MournerRun.Voices(): string
	local out = {}
	local function part(name: string, run: (Player) -> string?)
		local player = MournerRun.Ready()
		if not player then
			table.insert(out, `{name}: not ready`)
			return
		end
		hook("Clear")
		local began = os.clock()
		local note = run(player)
		task.wait(1)
		local said = {}
		for _, entry in hook().Log do
			if entry.what == "says" and entry.t >= began then
				table.insert(said, string.format("%.1f %s (%s)", entry.t - began, entry.line or "-", entry.state))
			end
		end
		table.insert(out, `{name}: {table.concat(said, ", ")}{if note then ` [{note}]` else ""}`)
	end
	local function dies()
		until_(12, function()
			return MournerRun.Me():GetAttribute("Agent") ~= "Alive"
		end)
	end
	ServerStorage.RoundTest:Invoke("Reset")
	task.wait(1)
	part("gate", function()
		MournerRun.Scene(Vector3.new(-15, -36, 122), Vector3.xAxis, CFrame.new(0, -33, 150)) -- the gatehouse
		hook("Errand", "gate")
		until_(20, function()
			return hook().Says == "Crazy"
		end)
		task.wait(6)
		return nil
	end)
	part("hunted, lost", function()
		return MournerRun.Unseen({ "Stairs" }, Vector3.new(-88, -36, 97), Vector3.new(-88, -36, 84))
	end)
	part("closet, survives", function()
		local result = MournerRun.Visit("Stairs", MournerRun.Habits.careful).result
		task.wait(7)
		return result
	end)
	part("closet, found", function()
		local result = MournerRun.Visit("Stairs", MournerRun.Habits.peeking).result
		dies()
		return result
	end)
	part("open", function()
		MournerRun.Caught(15, 40)
		dies()
		return nil
	end)
	return table.concat(out, "\n")
end

function MournerRun.Me(): Player
	return Players:GetPlayers()[1]
end

MournerRun.Config = require(ReplicatedStorage.Shared.Config.Mourner)

return MournerRun
