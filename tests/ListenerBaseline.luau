--!strict
-- The Listener's reference runs (M8-C1a.1): the same seeded scenarios before and after his movement and strike geometry
-- moved to Walker and Strike. Server, during Play, on a place with ServerStorage.ListenerTest:
--   return require(game.ServerStorage.Tests.ListenerBaseline)({ seed = 11 })            -- everything, one player
--   return require(game.ServerStorage.Tests.ListenerBaseline)({ seed = 11, only = "hit" })
-- Returns { fps, scenarios = { name = { events } } } with events as "time what". Compare the order exactly and the times
-- against the spread of the runs before the change. "retarget" and "leaves" need two players. All input is simulated.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local V = Vector3.new
local FLOOR = -100
local HOME = V(0, FLOOR, -88)

type Trace = { string }

local hook: BindableFunction
local roundHook: BindableFunction

local function body(player: Player): (Humanoid, BasePart)
	local humanoid = (player.Character :: Model):WaitForChild("Humanoid") :: Humanoid
	return humanoid, humanoid.RootPart :: BasePart
end

local function put(player: Player, floor: Vector3)
	local humanoid, root = body(player)
	root.Anchored = true
	humanoid.Health = humanoid.MaxHealth
	hook:Invoke("MovePlayer", { player = player, cframe = CFrame.new(floor + V(0, 3, 0)) })
end

-- A noise at the player's own feet, as their footsteps would make it.
local function step(player: Player)
	local _, root = body(player)
	hook:Invoke("Emit", { position = root.Position, tier = "High", source = "footsteps", player = player })
end

-- Runs `seconds`, calling act(t, state) every 0.1 s, and records every change of state, target, warning, cue and strike.
local function watch(seconds: number, act: ((number, any) -> boolean?)?): Trace
	local trace: Trace = {}
	local started = os.clock()
	local state, target, cues, strikes, goals = "", nil :: string?, 0, 0, nil :: Vector3?
	local function note(what: string)
		table.insert(trace, string.format("%.2f %s", os.clock() - started, what))
	end
	local first = hook:Invoke("Get")
	cues, strikes = #first.Cues, #first.Strikes
	while os.clock() - started < seconds do
		local now = hook:Invoke("Get")
		if now.State ~= state then
			state = now.State
			note(`state {state}`)
		end
		if now.Target ~= target then
			target = now.Target
			note(`target {target or "none"}`)
		end
		for i = cues + 1, #now.Cues do
			note(`cue {now.Cues[i].name} {now.Cues[i].target or "-"}`)
		end
		for i = strikes + 1, #now.Strikes do
			note(`strike {now.Strikes[i].target}: {now.Strikes[i].result}`)
		end
		cues, strikes = #now.Cues, #now.Strikes
		local goal = now.Goal
		if goal and state ~= "Hunting" and (not goals or (goal - goals).Magnitude > 1) then
			note(string.format("goal %.0f,%.0f", goal.X, goal.Z))
		end
		goals = goal
		if act and act(os.clock() - started, now) then
			note("done")
			break
		end
		task.wait(0.1)
	end
	local last = hook:Invoke("Get")
	table.insert(trace, `paths {last.NavRequest} failures {last.NavFailures}`)
	return trace
end

local function fresh(seed: number, at: Vector3?)
	ServerStorage:SetAttribute("ListenerSeed", seed)
	hook:Invoke("Reset")
	if at then
		hook:Invoke("Place", at)
	end
	task.wait(0.3)
end

local function wake()
	hook:Invoke("Emit", { position = V(0, FLOOR, -60), tier = "Structural", source = "breaker" })
end

-- Steps from `player` twice a second until he strikes; onTelegraph runs once, as soon as the windup starts.
local function hunt(player: Player, seconds: number, onTelegraph: (() -> ())?): Trace
	local last, told = -1, false
	return watch(seconds, function(t, now)
		if t - last >= 0.5 and not told then
			last = t
			step(player)
		end
		if now.Attack and not told then
			told = true
			if onTelegraph then
				onTelegraph()
			end
		end
		return #now.Strikes > 0
	end)
end

local scenarios: { { name: string, players: number?, run: (Player, Player, number) -> Trace } } = {
	{
		name = "patrol",
		run = function(a, _, seed)
			put(a, V(0, FLOOR, 5)) -- the safe room
			fresh(seed)
			wake()
			return watch(100)
		end,
	},
	{
		name = "hit",
		run = function(a, _, seed)
			put(a, V(0, FLOOR, -40))
			fresh(seed, HOME)
			return hunt(a, 30)
		end,
	},
	{
		name = "missRange",
		run = function(a, _, seed)
			put(a, V(0, FLOOR, -40))
			fresh(seed, HOME)
			return hunt(a, 30, function()
				put(a, V(0, FLOOR, -26))
			end)
		end,
	},
	{
		name = "missArc",
		run = function(a, _, seed)
			put(a, V(0, FLOOR, -40))
			fresh(seed, HOME)
			return hunt(a, 30, function()
				local at = hook:Invoke("Get").Position
				put(a, V(at.X, FLOOR, at.Z - 4)) -- behind him: he came from the north
			end)
		end,
	},
	{
		name = "missCover",
		run = function(a, _, seed)
			put(a, V(0, FLOOR, -40))
			fresh(seed, HOME)
			local cover = Instance.new("Part")
			cover.Anchored, cover.Size = true, V(10, 12, 0.4)
			local trace = hunt(a, 30, function()
				local at = hook:Invoke("Get").Position
				local _, root = body(a)
				cover.CFrame = CFrame.lookAt((at + root.Position) / 2, root.Position)
				cover.Parent = workspace
			end)
			cover:Destroy()
			return trace
		end,
	},
	{
		name = "unreachable", -- a noise in the open pit of rock west of the corridor: no floor, no alternative
		run = function(a, _, seed)
			put(a, V(0, FLOOR, 5))
			fresh(seed, HOME)
			wake()
			task.wait(3)
			hook:Invoke("Emit", { position = V(40, FLOOR, -70), tier = "High", source = "terminal" })
			return watch(30)
		end,
	},
	{
		name = "alternative", -- a noise inside a solid block: he walks to a point beside it
		run = function(a, _, seed)
			put(a, V(0, FLOOR, 5))
			local block = Instance.new("Part")
			block.Anchored, block.Size, block.Position = true, V(3, 10, 3), V(6, FLOOR + 5, -50)
			block.Parent = workspace
			fresh(seed, HOME)
			wake()
			task.wait(3)
			hook:Invoke("Emit", { position = V(6, FLOOR + 2, -50), tier = "High", source = "terminal" })
			local trace = watch(40)
			block:Destroy()
			return trace
		end,
	},
	{
		name = "stuck",
		run = function(a, _, seed)
			put(a, V(0, FLOOR, 5))
			fresh(seed, HOME)
			wake()
			task.wait(3)
			local listener = workspace:FindFirstChild("Listener") :: Model
			local root = listener.PrimaryPart :: BasePart
			root.Anchored = true
			hook:Invoke("Emit", { position = V(0, FLOOR, -40), tier = "High", source = "terminal" })
			local trace = watch(16)
			root.Anchored = false
			return trace
		end,
	},
	{
		name = "safeRoom", -- hunted, then inside the safe room
		run = function(a, _, seed)
			put(a, V(0, FLOOR, -40))
			fresh(seed, HOME)
			local moved = false
			local last = -1
			return watch(30, function(t, now)
				if t - last >= 0.5 and not moved then
					last = t
					step(a)
				end
				if now.State == "Hunting" and not moved then
					moved = true
					put(a, V(0, FLOOR, 5))
				end
				return moved and now.State == "Listening"
			end)
		end,
	},
	{
		name = "resets", -- during a hunt, and with a path request in flight
		run = function(a, _, seed)
			put(a, V(0, FLOOR, -40))
			fresh(seed, HOME)
			local last = -1
			local trace = watch(30, function(t, now)
				if t - last >= 0.5 then
					last = t
					step(a)
				end
				return now.State == "Hunting"
			end)
			hook:Invoke("Reset")
			local after = hook:Invoke("Get")
			table.insert(trace, `reset in hunt: {after.State} strikes {#after.Strikes} waypoints {after.NavWaypoints}`)
			fresh(seed, HOME)
			wake()
			watch(6, function(_, now)
				return now.NavComputing
			end)
			hook:Invoke("Reset")
			task.wait(1)
			local later = hook:Invoke("Get")
			table.insert(trace, `reset in request: {later.State} waypoints {later.NavWaypoints}`)
			return trace
		end,
	},
	{
		name = "retarget",
		players = 2,
		run = function(a, b, seed)
			put(a, V(-6, FLOOR, -30))
			put(b, V(0, FLOOR, 5))
			fresh(seed, HOME)
			local last, joined = -1, false
			return watch(40, function(t, now)
				if now.State == "Hunting" and not joined then
					joined = true
					put(b, V(8, FLOOR, -66))
				end
				if t - last >= 0.5 then
					last = t
					step(if joined then b else a)
				end
				return #now.Strikes > 0
			end)
		end,
	},
	{
		name = "leaves",
		players = 2,
		run = function(a, b, seed)
			put(a, V(0, FLOOR, 5))
			put(b, V(0, FLOOR, -40))
			fresh(seed, HOME)
			local last, gone = -1, false
			return watch(30, function(t, now)
				if t - last >= 0.5 and not gone then
					last = t
					step(b)
				end
				if now.State == "Hunting" and not gone then
					gone = true
					roundHook:Invoke("Leave", b)
				end
				return gone and now.State ~= "Hunting"
			end)
		end,
	},
	{
		name = "dies", -- last: it ends the expedition
		run = function(a, _, seed)
			put(a, V(0, FLOOR, -40))
			fresh(seed, HOME)
			local last, dead = -1, false
			return watch(30, function(t, now)
				if t - last >= 0.5 and not dead then
					last = t
					step(a)
				end
				if now.State == "Hunting" and not dead then
					dead = true
					body(a).Health = 0
				end
				return dead and now.State ~= "Hunting"
			end)
		end,
	},
}

return function(options: { seed: number, only: string?, skip: string? }): any
	assert(RunService:IsStudio(), "ListenerBaseline: Studio only")
	hook = ServerStorage:WaitForChild("ListenerTest") :: BindableFunction
	roundHook = ServerStorage:WaitForChild("RoundTest") :: BindableFunction
	ServerStorage:SetAttribute("ListenerEnabled", true)
	local players = Players:GetPlayers()
	local frames, started = 0, os.clock()
	local counter = RunService.Heartbeat:Connect(function()
		frames += 1
	end)
	local results: { [string]: Trace } = {}
	for _, scenario in scenarios do
		local wanted = not options.only or string.find(`,{options.only},`, `,{scenario.name},`, 1, true)
		if wanted and #players >= (scenario.players or 1) and scenario.name ~= options.skip then
			results[scenario.name] = scenario.run(players[1], players[2] or players[1], options.seed)
		end
	end
	counter:Disconnect()
	ServerStorage:SetAttribute("ListenerSeed", nil)
	return { fps = math.round(frames / (os.clock() - started)), scenarios = results }
end
