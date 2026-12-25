--!nocheck
-- C1a.6: can a player escape the Mourner for good? Live, in Play with MournerEnabled = true, in the real graybox and at a
-- normal frame rate (check `fps`: an unfocused Studio window makes every time here worthless). Not a spec.
--   Server:  return require(game.ServerStorage.Tests.PursuitRun).Perch("Tank", 25)
--   Loops need the runner on the client. Server first:  require(game.ServerStorage.Tests.PursuitRun).Offer()
--   Client:  require(game.ReplicatedStorage.PursuitRun)
--   Server:  P = require(game.ServerStorage.Tests.PursuitRun)  P.Batch({ { "Truck", "watchful", 45 } })   -- runs on; poll:
--            return P.Lines()
-- The runner steers the real body with Player:Move at sprint speed. It waits, warned, until she is 12 studs away: the
-- least lead anybody would start with.
--   blind: always the same way round, never looks. watchful: always knows where she is, 0.25 s late, and keeps the loop
--   between them. No person is as good, so where even that one is caught nobody is safe; where it lives, somebody may.
--   good, human: blind, but 0.15 and 0.3 s lost at every sharp corner.
-- At arm's length (runner on the client, too):  return P.Close("circle", 3, 40)   -- round her at 3 studs, sprinting
--   P.Close("hop", 0, 20)   -- at her with the jump key held: onto her, and from her to somewhere higher
-- Hunted, then through the house into a closet:  return P.Hide("Parlour", 20)   -- she is 20 studs behind
-- Evidence: simulated.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local V = Vector3.new
local G, U = -36, -24

local function flat(v)
	return V(v.X, 0, v.Z)
end

-- The runner (client) -----------------------------------------------------------------------------------------------------
if not RunService:IsServer() then
	local player = Players.LocalPlayer
	local remotes = ReplicatedStorage:WaitForChild("Remotes")
	local plan, from, index, way, turnedAt, pausedUntil = nil, nil, 1, 1, 0, 0
	local seen = {} -- where she was, for the delay

	-- Arc length of the point of the loop nearest to `at`.
	local function along(at)
		local best, where = math.huge, 0
		for i, p in plan.points do
			local q = plan.points[i % #plan.points + 1]
			local d = q - p
			local t = math.clamp((at - p):Dot(d) / math.max(d:Dot(d), 1e-6), 0, 1)
			local away = (p + d * t - at).Magnitude
			if away < best then
				best, where = away, plan.at[i] + t * d.Magnitude
			end
		end
		return where
	end

	RunService:BindToRenderStep("PursuitRun", Enum.RenderPriority.Input.Value + 1, function()
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local her = workspace:FindFirstChild("Mourner")
		local hers = her and her:FindFirstChild("HumanoidRootPart")
		if not plan or not root or not hers then
			return
		elseif plan.close then
			local offset = flat(root.Position - hers.Position)
			local out = if offset.Magnitude > 0.1 then offset.Unit else V(1, 0, 0)
			character.Humanoid.WalkSpeed = 20
			if plan.close == "hop" then
				player:Move(if offset.Magnitude > 0.5 then -out else Vector3.zero, false)
				character.Humanoid.Jump = true
			else
				player:Move((V(-out.Z, 0, out.X) + out * (plan.radius - offset.Magnitude)).Unit, false)
			end
			return
		elseif not from then
			if not plan.once and (hers.Position - root.Position).Magnitude > 12 then
				return
			end
			from = os.clock()
			remotes.SetStance:FireServer("Sprint")
		end
		local feet = root.Position - V(0, 3, 0)
		character.Humanoid.WalkSpeed = 20
		table.insert(seen, { t = os.clock(), at = hers.Position - V(0, 4.5, 0) })
		while #seen > 1 and os.clock() - seen[2].t > 0.25 do
			table.remove(seen, 1)
		end
		local hold = false
		if plan.watchful and seen[1] then
			local mine, theirs, total = along(feet), along(seen[1].at), plan.total
			local ahead = (theirs - mine) * way % total
			local still = #seen > 5 and (seen[#seen].at - seen[1].at).Magnitude < 0.5
			hold = still and math.min(ahead, total - ahead) > 0.4 * total
			if ahead < 0.4 * total and os.clock() - turnedAt > 0.3 then
				way, turnedAt = -way, os.clock()
				index = (index - 1 + way) % #plan.points + 1
			end
		end
		if plan.once and index == #plan.points and flat(plan.points[index] - feet).Magnitude < 1.4 then
			player:Move(Vector3.zero, false)
			return
		end
		local target = plan.points[index]
		if flat(target - feet).Magnitude < 1.4 and math.abs(target.Y - feet.Y) < 4 then
			index = (index - 1 + way) % #plan.points + 1
			local on = plan.points[index]
			local turn = flat(target - feet).Magnitude > 0.1 and flat(on - target).Unit:Dot(root.CFrame.LookVector) or 1
			if plan.pause > 0 and turn < 0.7 then
				pausedUntil = os.clock() + plan.pause
			end
			target = on
		end
		hold = hold or os.clock() < pausedUntil
		player:Move(if hold then Vector3.zero else flat(target - feet).Unit, false)
		if plan.jumps[tostring(index)] and flat(target - feet).Magnitude < 5 then
			character.Humanoid.Jump = true
		end
	end)
	ReplicatedStorage:WaitForChild("PursuitPlan").OnClientEvent:Connect(function(new)
		plan, from, index, way = new, nil, if new then new.first else 1, if new then new.way else 1
		table.clear(seen)
		if new and new.close then
			remotes.SetStance:FireServer("Sprint")
		elseif new then
			new.at, new.total = {}, 0
			for i, p in new.points do
				new.at[i] = new.total
				new.total += (new.points[i % #new.points + 1] - p).Magnitude
			end
		else
			remotes.SetStance:FireServer("Walk")
		end
	end)
	return "runner ready"
end

-- The server half ---------------------------------------------------------------------------------------------------------
local PathfindingService = game:GetService("PathfindingService")
local ServerStorage = game:GetService("ServerStorage")

local MournerRun = require(ServerStorage.Tests.MournerRun)

local PursuitRun = {}
local hook = MournerRun.Hook

local function counter()
	local frames, began = 0, os.clock()
	local connection = RunService.Heartbeat:Connect(function()
		frames += 1
	end)
	return function()
		connection:Disconnect()
		return math.round(frames / (os.clock() - began))
	end
end

-- Seconds lost at every corner of more than 45 degrees. blind loses none: no person runs like that.
local PAUSES = { good = 0.15, human = 0.3 }

-- top: where the player stands. from: where she stands, on the ground, in view of it.
PursuitRun.Perches = {
	Cabinet = { top = V(-74, G + 6, 77.8), from = V(-72, G, 91) },
	Tank = { top = V(-30, G + 7, 84), from = V(-14, G, 84) },
	TankEdge = { top = V(-26, G + 7, 84), from = V(-14, G, 84) },
	Truck = { top = V(28, G + 7, 70), from = V(12, G, 70) },
	Machine = { top = V(63, G + 7, 78), from = V(63, G, 88) },
	Winder = { top = V(0, G + 8, -4), from = V(-14, G, 6) },
	PipeRack = { top = V(-40.5, G + 11, 96), from = V(-30, G, 96) },
	Porch = { top = V(-52, G + 12.3, 103), from = V(-36, G, 120) },
	ShedRoof = { top = V(8, G + 12, 92), from = V(20, G, 92) },
	YardWall = { top = V(45, G + 20, 120), from = V(24, G, 120) },
	-- On the ground, where she does not fit.
	BesideRamp = { top = V(-78, G, -5), from = V(-70, G, 24) },
	BehindRacks = { top = V(-71, G, 25.3), from = V(-60, G, 30) },
	BehindWinder = { top = V(-6, G, -6.8), from = V(-14, G, -2) },
	StoveCorner = { top = V(-118.4, G, 82.5), from = V(-104, G, 88) },
}

-- Somebody stands on a perch in plain sight and stays there. What does she do, and for how long is that safe?
function PursuitRun.Perch(name, seconds)
	local spot = PursuitRun.Perches[name]
	local player = MournerRun.Ready()
	if not player then
		return "not ready"
	end
	local fps = counter()
	MournerRun.Scene(spot.from, flat(spot.top - spot.from).Unit, CFrame.new(spot.top + V(0, 3.2, 0)))
	local began, nearest, held = os.clock(), math.huge, true
	local states, last = {}, ""
	while os.clock() - began < seconds and player:GetAttribute("Agent") == "Alive" do
		local s = hook()
		local now = if s.Below then `{s.State} below` else s.State
		if now ~= last then
			last = now
			table.insert(states, `{math.round(os.clock() - began)} {last}`)
		end
		nearest = math.min(nearest, flat(s.Position - spot.top).Magnitude)
		local body = player.Character and player.Character.PrimaryPart
		if body and body.Position.Y - 3 < spot.top.Y - 1.5 and player:GetAttribute("Agent") == "Alive" then
			held = false
		end
		task.wait(0.1)
	end
	local log = hook().Log
	local results, warnings = {}, 0
	for _, entry in log do
		if entry.what == "strike" then
			table.insert(results, entry.result)
		elseif entry.what == "cue" and entry.kind == "Warning" then
			warnings += 1
		end
	end
	return `{name} ({math.round(spot.top.Y - G)} high): {if player:GetAttribute("Agent") == "Alive"
		then "alive"
		else "DEAD"} ` .. `after {math.round(os.clock() - began)} s{if held then "" else ", fell off"}; nearest {math.round(
		nearest * 10
	) / 10}; ` .. `warnings {warnings}; strikes [{table.concat(results, " ")}]; {table.concat(states, ", ")}; fps {fps()}`
end

local function ring(x, z, r)
	local points = {}
	for i = 0, 11 do
		local a = i / 6 * math.pi
		table.insert(points, V(x + math.cos(a) * r, G, z + math.sin(a) * r))
	end
	return points
end

local function box(x0, x1, z0, z1)
	local off = 1.7
	return {
		V(x0 - off, G, z0 - off),
		V(x1 + off, G, z0 - off),
		V(x1 + off, G, z1 + off),
		V(x0 - off, G, z1 + off),
	}
end

-- her: where she stands when it begins, in view of the first point. walk: the engine's path between the points instead of
-- a straight line. jumps: points reached with a jump (window sills).
PursuitRun.Loops = {
	Tank = { points = ring(-30, 84, 7.8), her = V(4, G, 74) },
	Truck = { points = box(24, 32, 62, 78), her = V(6, G, 60) },
	Crates = { points = box(-2, 4, 89, 95), her = V(-6, G, 116) },
	Machine = { points = box(58, 68, 75, 81), her = V(56, G, 100) },
	MachineGap = { points = box(72, 80, 75, 81), her = V(56, G, 70) },
	LowWall = { points = box(-22, -21, 101, 116), her = V(-10, G, 106) },
	-- To and fro round the one free corner of the dining table: it stands against two walls (S2.0).
	Table = {
		points = { V(-64.7, G, 79), V(-64.7, G, 87.2), V(-58.5, G, 87.2), V(-64.7, G, 87.2) },
		her = V(-60.5, G, 91),
	},
	Shed = { points = box(-10, 12, 80, 104), her = V(-18, G, 60) },
	ShedDoors = {
		points = { V(-4, G, 108), V(-6, G, 92), V(7, G, 86), V(7, G, 76), V(16, G, 78), V(16, G, 106) },
		her = V(-20, G, 124),
		walk = true,
	},
	Workshop = { -- generator house: in at one door of the workshop, out at the other
		points = { V(76, G, 85), V(97, G, 85), V(97, G, 96), V(77, G, 96) },
		her = V(62, G, 88),
		walk = true,
	},
	Hall = { -- hall, parlour, passage and back
		points = { V(-64, G, 106), V(-64, G, 118), V(-88, G, 116), V(-88, G, 106), V(-78, G, 107) },
		her = V(-64, G, 122),
		walk = true,
	},
	Dining = { -- hall, dining room, passage and back
		points = { V(-61, G, 106), V(-61, G, 90), V(-76, G, 86), V(-88, G, 86), V(-88, G, 106), V(-78, G, 107) },
		her = V(-80, G, 107),
		walk = true,
	},
	Stairs = { -- up the main stair, down the service stair, across the yard, in at the front door
		points = {
			V(-63, G, 98.7),
			V(-82.5, U, 98.7),
			V(-89, U, 98),
			V(-90, U, 72.2),
			V(-66, G, 72.2),
			V(-52, G, 80),
			V(-52, G, 103),
			V(-61, G, 103),
		},
		her = V(-64, G, 118),
		door = true,
		walk = true,
	},
	Windows = { -- out of window 2, round the corner, in at window 1
		points = {
			V(-80, G, 127),
			V(-80, G + 2.5, 131.5),
			V(-80, G, 135.5),
			V(-52.5, G, 135.5),
			V(-52.5, G, 121),
			V(-56.5, G + 2.5, 121),
			V(-61, G, 121),
		},
		her = V(-86, G, 114),
		jumps = { ["2"] = true, ["6"] = true },
	},
	WindowDoor = { -- out of window 2, in at the front door
		points = {
			V(-80, G, 127),
			V(-80, G + 2.5, 131.5),
			V(-80, G, 135.5),
			V(-52.5, G, 135.5),
			V(-52.5, G, 103),
			V(-62, G, 103),
			V(-64, G, 115),
		},
		her = V(-86, G, 114),
		jumps = { ["2"] = true },
		door = true,
	},
}

local function route(loop)
	if not loop.walk then
		return loop.points
	end
	local out = {}
	for i, p in loop.points do
		local path = PathfindingService:CreatePath({ AgentRadius = 1.3, AgentHeight = 5, AgentCanJump = false })
		path:ComputeAsync(p + V(0, 3, 0), loop.points[i % #loop.points + 1] + V(0, 3, 0))
		assert(path.Status == Enum.PathStatus.Success, `PursuitRun: no way on from point {i}`)
		local waypoints = path:GetWaypoints()
		for j = 1, #waypoints - 1 do
			table.insert(out, waypoints[j].Position)
		end
	end
	return out
end

function PursuitRun.Offer()
	local old = ReplicatedStorage:FindFirstChild("PursuitRun")
	if old then
		return "already there"
	end
	local plan = Instance.new("RemoteEvent")
	plan.Name = "PursuitPlan"
	plan.Parent = ReplicatedStorage
	script:Clone().Parent = ReplicatedStorage
	return "offered"
end

-- One pursuit. settings: values of Config/Mourner for this run only.
function PursuitRun.Loop(name, mode, seconds, settings)
	local loop = PursuitRun.Loops[name]
	local player = MournerRun.Ready()
	if not player then
		return `{name}: not ready`
	end
	local points = route(loop)
	local kept = {}
	for key, value in settings or {} do
		kept[key] = MournerRun.Config[key]
		hook("Set", { key, value })
	end
	local total = 0
	for i, p in points do
		total += (points[i % #points + 1] - p).Magnitude
	end
	-- The way round that leads off from her.
	local first = points[1]
	local away = flat(first - loop.her).Unit
	local way = if away:Dot(flat(points[2] - first).Unit) >= away:Dot(flat(points[#points] - first).Unit) then 1 else -1
	if loop.door and hook().Door ~= "Open" then
		MournerRun.Scene(loop.her, away, CFrame.new(-52, G + 3, 103))
		task.wait(0.5)
		hook("Door", player)
		task.wait(1)
	end
	local fps = counter()
	ReplicatedStorage.PursuitPlan:FireClient(player, {
		points = points,
		jumps = loop.jumps or {},
		watchful = mode == "watchful",
		pause = PAUSES[mode] or 0,
		first = if way == 1 then 2 else #points,
		way = way,
	})
	MournerRun.Scene(loop.her, away, CFrame.lookAlong(first + V(0, 3.1, 0), away))
	local guesses = hook().Guesses
	local right, wrong = guesses.right, guesses.wrong
	local began, chasedAt, ran, last = os.clock(), nil, 0, nil
	local story, struck = {}, 0
	local nearest, fastest, waiting, hunts, state = math.huge, 0, 0, 0, ""
	local passed = nil -- how near the runner came while she waited
	local lastTick = os.clock()
	while player:GetAttribute("Agent") == "Alive" and os.clock() - (chasedAt or began + 10) < seconds do
		task.wait()
		local s = hook()
		local dt = os.clock() - lastTick
		lastTick = os.clock()
		local body = player.Character and player.Character.PrimaryPart
		if not chasedAt and body and flat(body.Position - first).Magnitude > 2 then
			chasedAt = os.clock()
		end
		if body and chasedAt then
			local at = body.Position
			ran += if last then flat(at - last).Magnitude else 0
			last = at
			nearest = math.min(nearest, (at - s.Position).Magnitude)
			fastest = math.max(fastest, if s.State == "Hunt" then s.Speed else 0)
			waiting += if s.Waiting then dt else 0
			if s.Waiting and not passed then
				local gaze = s.Gaze or V(0, 0, 0)
				table.insert(
					story,
					string.format("(waits at %.0f,%.0f looking %.1f,%.1f)", s.Position.X, s.Position.Z, gaze.X, gaze.Z)
				)
			end
			if passed and not s.Waiting then
				table.insert(story, `(runner came within {math.round(passed)})`)
			end
			passed = if s.Waiting then math.min(passed or math.huge, (at - s.Position).Magnitude) else nil
		end
		if loop.door and s.Door == "Shut" and body and (body.Position - V(-56.5, G + 3, 103)).Magnitude < 9 then
			hook("Door", player) -- the runner opens it, as anybody would
		end
		local blows = MournerRun.Count(s.Log, "strike")
		if blows > struck then
			struck = blows
			local gap = if body then math.round((body.Position - s.Position).Magnitude) else 0
			table.insert(story, `{math.round((os.clock() - (chasedAt or os.clock())) * 10) / 10} STRIKE at {gap}`)
		end
		local now = s.State .. (if s.Waiting then " waiting" elseif s.Below then " below" else "")
		if now ~= state then
			hunts += if s.State == "Hunt" and string.sub(state, 1, 4) ~= "Hunt" then 1 else 0
			state = now
			table.insert(story, `{math.round((os.clock() - (chasedAt or os.clock())) * 10) / 10} {now}`)
		end
	end
	ReplicatedStorage.PursuitPlan:FireClient(player, nil)
	local lived = os.clock() - (chasedAt or began)
	local results = {}
	for _, entry in hook().Log do
		if entry.what == "strike" then
			results[entry.result] = (results[entry.result] or 0) + 1
		end
	end
	local strikes = {}
	for result, n in results do
		table.insert(strikes, `{result} {n}`)
	end
	for key, value in kept do
		hook("Set", { key, value })
	end
	local dead = player:GetAttribute("Agent") ~= "Alive"
	local after = hook().Guesses
	return `{name} {mode}: {if dead then "DEAD" else "alive"} after {math.round(lived * 10) / 10} s, `
		.. `{math.round(ran / total * 10) / 10} rounds of {math.round(total)}; hunts {hunts}; strikes [{table.concat(
			strikes,
			", "
		)}]; `
		.. `waits right {after.right - right} wrong {after.wrong - wrong}, {math.round(waiting)} s; `
		.. `nearest {math.round(nearest)}; her top speed {math.round(fastest * 10) / 10}; fps {fps()}`
		.. `\n    {table.concat(story, ", ", 1, math.min(#story, 30))}`
end

-- start: where the run begins, in her view. behind: the way she stands from there.
PursuitRun.Closets = {
	Parlour = { start = V(-66, G, 103), behind = V(1, 0, 0), door = true },
	Kitchen = { start = V(-66, G, 103), behind = V(1, 0, 0), door = true },
	Bedroom = { start = V(-66, G, 103), behind = V(1, 0, 0), door = true },
	Shed = { start = V(-18, G, 92), behind = V(0, 0, 1) },
	Hut = { start = V(-46, G, 24), behind = V(1, 0, 0) },
}

-- Somebody she hunts runs the shortest way into a closet and stays in it. Does she see them go in, and do they live?
function PursuitRun.Hide(name, lead)
	local plan = PursuitRun.Closets[name]
	local player = MournerRun.Ready()
	if not player then
		return "not ready"
	end
	local inside = workspace.M8Night.Closets[name].Inside
	local at = (inside.CFrame * CFrame.new(0, 0, -inside.Size.Z / 2 - 3)).Position
	local front = V(at.X, inside.Position.Y - 4, at.Z)
	local path = PathfindingService:CreatePath({ AgentRadius = 1.5, AgentHeight = 5, AgentCanJump = false })
	path:ComputeAsync(plan.start + V(0, 2, 0), front + V(0, 2, 0))
	local points = {}
	for _, waypoint in path:GetWaypoints() do
		table.insert(points, waypoint.Position)
	end
	if #points < 2 then
		return `{name}: no way`
	end
	local her = plan.start + plan.behind * lead
	if plan.door and hook().Door ~= "Open" then
		MournerRun.Scene(her, -plan.behind, CFrame.new(-52, G + 3, 103))
		task.wait(0.5)
		hook("Door", player)
		task.wait(1)
	end
	local fps = counter()
	MournerRun.Scene(her, -plan.behind, CFrame.new(plan.start + V(0, 3.1, 0)))
	local began = os.clock()
	repeat
		task.wait(0.05)
	until hook().State == "Hunt" or os.clock() - began > 12
	local hunted = hook().State == "Hunt"
	ReplicatedStorage.PursuitPlan:FireClient(
		player,
		{ points = points, jumps = {}, once = true, pause = 0, first = 2, way = 1 }
	)
	began = os.clock()
	local body
	repeat
		task.wait()
		body = player.Character and player.Character.PrimaryPart
	until not body
		or player:GetAttribute("Agent") ~= "Alive"
		or (flat(body.Position - front).Magnitude < 2.2 and math.abs(body.Position.Y - 3 - front.Y) < 3)
		or os.clock() - began > 20
	local ran = os.clock() - began
	local refusal = hook("Enter", { player, name })
	ReplicatedStorage.PursuitPlan:FireClient(player, nil)
	local away = body and (body.Position - hook().Position).Magnitude or 0
	began = os.clock()
	local searched = false
	repeat
		task.wait(0.1)
		local s = hook()
		searched = searched or s.State == "Search" or s.State == "Closet"
	until player:GetAttribute("Agent") ~= "Alive"
		or (searched and (s.State == "Return" or s.State == "Routine"))
		or os.clock() - began > 60
	local log = hook().Log
	return `{name}, {lead} behind: hunted {hunted}, ran {math.round(ran * 10) / 10} s, entry {refusal or "ok"} with her `
		.. `{math.round(away)} away, seen going in {MournerRun.Count(log, "entered") > 0}, `
		.. `{if player:GetAttribute("Agent") == "Alive" then "alive" else "DEAD"}, door opened {MournerRun.Count(
			log,
			"visit"
		)}; fps {fps()}`
end

-- At arm's length in the open yard, once her warning is over: does she ever get somebody who circles her, and how high
-- does somebody come who jumps at her?
function PursuitRun.Close(kind, radius, seconds)
	local player = MournerRun.Ready()
	if not player then
		return "not ready"
	end
	local at = MournerRun.Open
	MournerRun.Scene(at, Vector3.xAxis, CFrame.lookAlong(at + V(12, 3.1, 0), -Vector3.xAxis))
	local began = os.clock()
	repeat
		task.wait(0.05)
	until hook().State == "Hunt" or os.clock() - began > 10
	ReplicatedStorage.PursuitPlan:FireClient(player, { close = kind, radius = radius })
	local fps = counter()
	began = os.clock()
	local highest, onHer, waiting, last = 0, 0, 0, os.clock()
	while player:GetAttribute("Agent") == "Alive" and os.clock() - began < seconds do
		task.wait()
		local body = player.Character and player.Character.PrimaryPart
		if body then
			local s = hook()
			local offset = body.Position - s.Position
			waiting += if s.Waiting then os.clock() - last else 0
			local feet = body.Position.Y - 3 - G
			highest = math.max(highest, feet)
			onHer += if feet > 5.5 and flat(offset).Magnitude < 2.5 then os.clock() - last else 0
		end
		last = os.clock()
	end
	ReplicatedStorage.PursuitPlan:FireClient(player, nil)
	local results = {}
	for _, entry in hook().Log do
		if entry.what == "strike" then
			table.insert(results, entry.result)
		end
	end
	local dead = player:GetAttribute("Agent") ~= "Alive"
	return `{kind} {radius}: {if dead then "DEAD" else "alive"} after {math.round((os.clock() - began) * 10) / 10} s; `
		.. `strikes [{table.concat(results, " ")}]; highest feet {math.round(highest * 10) / 10}, `
		.. `over her shoulders for {math.round(onHer * 10) / 10} s; she waited {math.round(waiting * 10) / 10} s; `
		.. `ends {hook().State}; fps {fps()}`
end

local lines, running = {}, false

-- Waits for a window in front: two seconds at a real frame rate.
local function smooth()
	repeat
		local fps = counter()
		task.wait(2)
	until fps() >= 50
end

-- { { loop, mode, seconds, settings?, label? } }, one after the other, while the caller does something else. Mode "perch"
-- stands on that perch instead. A run that lost its frame rate counts for nothing and is repeated.
function PursuitRun.Batch(list)
	if running then
		return "still running"
	end
	running = true
	table.clear(lines)
	task.spawn(function()
		for _, run in list do
			local ok, line
			repeat
				smooth()
				if run[2] == "perch" then
					ok, line = pcall(PursuitRun.Perch, run[1], run[3])
				else
					ok, line = pcall(PursuitRun.Loop, run[1], run[2], run[3], run[4])
				end
			until not ok or (tonumber(string.match(line, "fps (%d+)")) or 0) >= 50
			local label = if run[5] then run[5] .. " | " else ""
			table.insert(lines, label .. (if ok then line else `{run[1]} FAILED {line}`))
		end
		table.insert(lines, "DONE")
		running = false
	end)
	return `{#list} started`
end

function PursuitRun.Lines()
	return table.concat(lines, "\n")
end

return PursuitRun
