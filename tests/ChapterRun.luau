--!strict
-- Drives Chapter 1 from the road to the gate with one real player's body (not a spec: Run.luau skips it). Studio MCP,
-- execute_luau on the Server during Play:
--   local R = require(game.ServerStorage.Tests.ChapterRun)
--   return R.Play(game.Players:GetPlayers()[1], "Blackout")      -- timeout 900; or R.Surface, R.Below, R.Up, R.Out
-- The body walks (Humanoid:MoveTo along the navigation mesh, through the real doors and stairs), nothing teleports it.
-- Every prompt is pulled through its Studio hook, which runs all server checks (rate, reach, sight, requirements).
-- Simulated: the walking input, the prompt holds, the breaker (R.Below, power) and the terminal's switches.
-- Each part returns its lines; the first thing that goes wrong is an error with the state in it.
local Players = game:GetService("Players")
local PathfindingService = game:GetService("PathfindingService")
local ServerStorage = game:GetService("ServerStorage")

local V = Vector3.new
local R = {}
local lines: { string } = {}
local began = 0

local function hook(name: string): any
	return ServerStorage:FindFirstChild(name)
end

function R.Until(check: () -> any, limit: number): boolean
	local from = os.clock()
	while os.clock() - from < limit do
		if check() then
			return true
		end
		task.wait(0.05)
	end
	return false
end

function R.Root(player: Player): BasePart?
	return player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
end

function R.State(player: Player?): string
	local lift, case, chapter =
		hook("TransportTest"):Invoke(), hook("EvidenceTest"):Invoke(), hook("ChapterTest"):Invoke()
	local root = player and R.Root(player)
	local at = if root then string.format("%.1f,%.1f,%.1f", root.Position.X, root.Position.Y, root.Position.Z) else "-"
	return `{workspace:GetAttribute("Phase")} lift {lift.Level}/{lift.Mode}#{lift.Token} case {case.State}/{case.Holder} `
		.. `body {at} checkpoint {chapter.Checkpoint} lift={workspace:GetAttribute("Lift")}:{workspace:GetAttribute(
			"LiftReason"
		)} `
		.. `gate={workspace:GetAttribute("Gate")}:{workspace:GetAttribute("GateReason")}`
end

local function say(text: string)
	table.insert(lines, `{string.format("%5.1f", os.clock() - began)}  {text}`)
end

local function need(ok: any, what: string, player: Player?)
	if not ok then
		error(`{table.concat(lines, "\n")}\nSTOPPED: {what} | {R.State(player)}`, 0)
	end
end

function R.Fresh(escape: string?): boolean
	ServerStorage:SetAttribute("ListenerEnabled", false)
	ServerStorage:SetAttribute("RoundAdmitTime", 0.5)
	ServerStorage:SetAttribute("EscapeState", escape)
	hook("RoundTest"):Invoke("Reset")
	local ok = R.Until(function()
		return workspace:GetAttribute("Phase") == "Expedition"
	end, 20)
	task.wait(0.8)
	return ok
end

function R.Facts(list: { string })
	for _, fact in list do
		local refusal = hook("ChapterTest"):Invoke("Complete", fact).Refusal
		need(refusal == nil, `{fact}: {refusal}`)
	end
end

-- Test placement of a body the client keeps simulating. Not used by the walked run.
function R.Place(player: Player, floor: Vector3)
	hook("ListenerTest"):Invoke("MovePlayer", { player = player, cframe = CFrame.new(floor + V(0, 3.2, 0)) })
	task.wait(0.7)
end

function R.Walk(player: Player, goal: Vector3): (boolean, string)
	local why = "no path"
	for _ = 1, 4 do
		local root = R.Root(player) :: BasePart
		local humanoid = (root.Parent :: Model):FindFirstChildOfClass("Humanoid") :: Humanoid
		local path = PathfindingService:CreatePath({ AgentRadius = 1.5, AgentHeight = 5, AgentCanJump = true })
		pcall(path.ComputeAsync, path, root.Position, goal + V(0, 2, 0))
		if path.Status ~= Enum.PathStatus.Success then
			task.wait(0.5)
			continue
		end
		local stuck = false
		for i, point in path:GetWaypoints() do
			if i == 1 then
				continue
			end
			local best, moved = math.huge, os.clock()
			while true do
				-- At a few FPS the gate can leave before the last steps are walked: the body is frozen, not stuck.
				if workspace:GetAttribute("Phase") == "Results" then
					return true, ""
				end
				local offset = point.Position - root.Position
				local left = V(offset.X, 0, offset.Z).Magnitude
				if left < 1.5 and math.abs(offset.Y) < 7 then
					break
				elseif left < best - 0.3 then
					best, moved = left, os.clock()
				elseif os.clock() - moved > 1.5 then
					stuck = true
					why = `stuck at {root.Position} before {point.Position}`
					break
				end
				if point.Action == Enum.PathWaypointAction.Jump then
					humanoid.Jump = true
				end
				humanoid:MoveTo(point.Position)
				task.wait()
			end
			if stuck then
				humanoid.Jump = true
				break
			end
		end
		if not stuck then
			humanoid:MoveTo(root.Position)
			return true, ""
		end
	end
	return false, why
end

function R.Go(player: Player, goal: Vector3, name: string)
	local ok, why = R.Walk(player, goal)
	need(ok, `walk to {name}: {why}`, player)
end

-- Asks until the answer is not the rate limit's.
function R.Ask(ask: () -> string): string
	local answer
	for _ = 1, 8 do
		answer = ask()
		if answer ~= "rate" then
			break
		end
		task.wait(0.6)
	end
	return answer
end

function R.Lever(player: Player, level: string): string
	return R.Ask(function()
		return hook("TransportTest"):Invoke("Lever", { player }, level).Answers[1]
	end)
end

function R.Case(command: string, player: Player, action: string?): string
	return R.Ask(function()
		return hook("EvidenceTest"):Invoke(command, { player }, action).Answers[1]
	end)
end

function R.Has(fact: string): boolean
	return table.find(hook("ChapterTest"):Invoke().Facts, fact) ~= nil
end

-- Walks up to a step's prompt and pulls it.
function R.Step(player: Player, fact: string)
	local chapter = workspace:FindFirstChild("M8Chapter") :: any
	local duet = if fact == "duet" then chapter.Duet.Piano else chapter.Duet:FindFirstChild(fact)
	local part = chapter.Steps:FindFirstChild(fact) or chapter.StandIns:FindFirstChild(fact) or duet
	local params = RaycastParams.new()
	params.FilterDescendantsInstances = { player.Character :: Instance }
	local front = part.Position + part.CFrame.LookVector * V(1, 0, 1) * 3.5
	local floor = workspace:Raycast(front, V(0, -14, 0), params)
	need(floor, `{fact}: no floor in front`, player)
	R.Go(player, (floor :: RaycastResult).Position, fact)
	local answer = R.Ask(function()
		if duet then -- the four keys of her answer, or the sender in the hut (PianoService)
			local piano = hook("PianoTest")
			local melody = require(game.ReplicatedStorage.Shared.Config.Melody)
			local command = if fact == "duet" then "Play" else fact
			return piano:Invoke(command, player, melody.Answer).Result or "accepted"
		end
		return hook("StepTest"):Invoke(fact, { player })[1]
	end)
	need(answer == "accepted" and R.Has(fact), `{fact}: {answer}`, player)
	if fact == "duet" then -- she lets him in: the workroom waits for her hand
		local from = os.clock()
		need(
			R.Until(function()
				return not hook("PianoTest"):Invoke().Held
			end, 70),
			"the workroom stays shut",
			player
		)
		say(`workroom open after {math.round(os.clock() - from)} s`)
	end
	say(fact)
end

-- Up the snowbank beside the gate and down into the forecourt (the navigation mesh has no such drop).
function R.Arrive(player: Player)
	R.Go(player, V(43, -36, 226), "the snowbank")
	local root = R.Root(player) :: BasePart
	local humanoid = (root.Parent :: Model):FindFirstChildOfClass("Humanoid") :: Humanoid
	need(
		R.Until(function()
			humanoid:MoveTo(V(43, -36, 180))
			return root.Position.Z < 186 and root.Position.Y < -30
		end, 20),
		"the snowbank does not lead in",
		player
	)
	say("in the forecourt")
end

function R.Surface(player: Player)
	R.Arrive(player)
	for _, fact in
		{
			"map",
			"keepersKey",
			"stationPower",
			"hisCall",
			"hammers",
			"clueTicket",
			"cluePhotograph",
			"clueSongbook",
			"duet",
			"card",
			"sealReleased",
		}
	do
		R.Step(player, fact)
	end
end

-- Boards, pulls, rides. Returns when the car has arrived.
function R.Ride(player: Player, from: string)
	local top = from == "Top"
	local floor = if top then -36 else -100
	R.Go(player, V(-5.5, floor, 7.5), `the {from} car`)
	local answer = R.Lever(player, from)
	need(answer == "asked", `lever {from}: {answer}`, player)
	need(
		R.Until(function()
			return workspace:GetAttribute("Lift") == "Moving"
		end, 8),
		"the lift did not leave",
		player
	)
	say(`lift leaves {from}`)
	need(
		R.Until(function()
			return hook("TransportTest"):Invoke().Mode == "Idle"
		end, 12),
		"the ride did not end",
		player
	)
	local expected = if top then "Bottom" else "Top"
	need(hook("TransportTest"):Invoke().Level == expected, "the lift is on the wrong level", player)
	local root = R.Root(player) :: BasePart
	need(math.abs(root.Position.Y - (if top then -97 else -33)) < 3, "the passenger is on the wrong level", player)
	say(`lift arrived, {R.State(player)}`)
end

-- power: true sets the breaker's fact by hook; false waits for a real one (client input).
function R.Below(player: Player, power: boolean)
	local chapter = hook("ChapterTest")
	if power then
		R.Go(player, V(-50, -100, -85), "the power room")
		R.Facts({ "facilityPower" })
	else
		need(
			R.Until(function()
				return table.find(chapter:Invoke().Facts, "facilityPower")
			end, 120),
			"no power",
			player
		)
	end
	say("power")
	R.Go(player, V(11, -100, -128), "the terminal")
	need(chapter:Invoke("Circuit", "records", true).Refusal == nil, "circuit records", player)
	R.Step(player, "clearanceA")
	R.Go(player, V(11, -100, -128), "the terminal")
	chapter:Invoke("Circuit", "lights", false)
	need(chapter:Invoke("Circuit", "gallery", true).Refusal == nil, "circuit gallery", player)
	R.Step(player, "clearanceB")
	R.Go(player, V(0, -100, -191), "the vault door")
	hook("VaultTest"):Invoke("Trigger", { player })
	need(
		R.Until(function()
			return hook("VaultTest"):Invoke().State == "Open"
		end, 25),
		`the vault did not open: {hook("VaultTest"):Invoke().State}`,
		player
	)
	say("vault open")
	R.Go(player, V(-5, -100, -206), "the evidence")
	local answer = R.Case("Take", player)
	need(answer == "accepted", `take: {answer}`, player)
	task.wait(0.4)
	say(`evidence, escape {chapter:Invoke().Escape}, {R.State(player)}`)
end

function R.Up(player: Player, escape: string)
	if escape == "Venting" then
		R.Go(player, V(-6, -100, 8), "the dead lift")
		need(R.Lever(player, "Bottom") == "asked", "dead lever", player)
		task.wait(0.5)
		need(player:GetAttribute("LiftRefusal") == "dead", "the dead lift should say so", player)
		R.Go(player, V(-88, -28, -44), "the stair house")
		need(
			R.Until(function()
				return hook("ChapterTest"):Invoke().Checkpoint == "surfacing"
			end, 3),
			"the stair did not count as the way up",
			player
		)
		say(`climbed, {R.State(player)}`)
	else
		R.Ride(player, "Bottom")
	end
end

function R.Out(player: Player)
	R.Go(player, V(-56.6, -36, 31.5), "the transmitter")
	local answer = R.Case("Broadcast", player)
	need(answer == "accepted", `broadcast: {answer}`, player)
	say("broadcast started")
	need(
		R.Until(function()
			return hook("EvidenceTest"):Invoke().State == "Safe"
		end, 13),
		"the broadcast did not end",
		player
	)
	say("broadcast done")
	need(R.Case("Take", player) == "accepted", "take the case back", player)
	R.Go(player, V(0, -36, 212), "the road")
	need(
		R.Until(function()
			return workspace:GetAttribute("Gate") == "Leaving" or workspace:GetAttribute("Phase") == "Results"
		end, 3),
		"the gate countdown did not start",
		player
	)
	need(
		R.Until(function()
			return workspace:GetAttribute("Phase") == "Results"
		end, 8),
		"the chapter did not end",
		player
	)
	say(`{workspace:GetAttribute("Outcome")} {workspace:GetAttribute("Results")}`)
end

function R.Start()
	table.clear(lines)
	began = os.clock()
end

function R.Lines(): string
	return table.concat(lines, "\n")
end

function R.Play(player: Player?, escape: string): string
	local who = player or Players:GetPlayers()[1]
	R.Start()
	need(R.Fresh(escape), "no expedition")
	R.Surface(who)
	R.Ride(who, "Top")
	R.Below(who, true)
	R.Up(who, escape)
	R.Out(who)
	return R.Lines()
end

return R
