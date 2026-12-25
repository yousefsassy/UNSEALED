--!nocheck
-- Plays Chapter 1 from the road to the gate on the client, the way a player does (not a spec: Run.luau skips it). Nothing
-- is set by a hook: the body is steered through Player:Move, every prompt is aimed at, shown and held until it triggers,
-- the wiring and the terminal go through the same requests as their buttons. Needs a focused Studio window (60 FPS).
--   Server:  return require(game.ServerStorage.Tests.ClientRun).Offer("Blackout")   -- new expedition, module for clients
--   Client:  _G.C = require(game.ReplicatedStorage.ClientRun)  _G.C.Go("Blackout")   -- runs on; then poll:
--            return _G.C.Wait(850) .. _G.C.Zones()                -- the lines so far (DONE at the end), frames per place
-- Simulated: the steering, the aiming and the holding (InputHoldBegin). Known to the driver and not to a player: where
-- things are, and the wiring's solution.
local PathfindingService = game:GetService("PathfindingService")
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local V = Vector3.new
local C = {}

function C.Offer(escape, keep)
	local ServerStorage = game:GetService("ServerStorage")
	local old = ReplicatedStorage:FindFirstChild("ClientRun")
	if old then
		old:Destroy()
	end
	script:Clone().Parent = ReplicatedStorage
	ServerStorage:SetAttribute("EscapeState", escape)
	ServerStorage:SetAttribute("RoundAdmitTime", 1)
	if not keep then
		ServerStorage.RoundTest:Invoke("Reset")
	end
	workspace:SetAttribute("TestSolution", ServerStorage:GetAttribute("ElectricalSolution"))
	local from = os.clock()
	repeat
		task.wait(0.1)
	until workspace:GetAttribute("Phase") == "Expedition" or os.clock() - from > 20
	return `{workspace:GetAttribute("Phase")} {workspace:GetAttribute("TestSolution")}`
end
if RunService:IsServer() then
	return C
end

local HttpService = game:GetService("HttpService")
local player = Players.LocalPlayer
local lines, began, done = {}, os.clock(), false
local direction, target, jump = nil, nil, false
local shown = {}

RunService:BindToRenderStep("ClientRunMove", Enum.RenderPriority.Input.Value + 1, function()
	if direction then
		player:Move(direction, false)
	end
	if jump and player.Character then -- here, because the control script clears Humanoid.Jump every frame
		player.Character.Humanoid.Jump = true
	end
end)
RunService:BindToRenderStep("ClientRunLook", Enum.RenderPriority.Camera.Value + 2, function()
	local camera = workspace.CurrentCamera
	if target then
		camera.CFrame = CFrame.lookAt(camera.CFrame.Position, target)
	end
end)
ProximityPromptService.PromptShown:Connect(function(prompt)
	shown[prompt] = true
end)
ProximityPromptService.PromptHidden:Connect(function(prompt)
	shown[prompt] = nil
end)

-- Frame cost per place: the room or building whose floor is under the body.
local zones, zone, nextLook = {}, "none", 0
RunService.RenderStepped:Connect(function(dt)
	local r = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if not r then
		return
	end
	if os.clock() > nextLook then
		nextLook = os.clock() + 0.25
		local params = RaycastParams.new()
		params.FilterDescendantsInstances = { player.Character }
		local floor = workspace:Raycast(r.Position, V(0, -12, 0), params)
		local at = floor and floor.Instance
		while at and at.Parent ~= workspace and at.Parent.Name ~= "Rooms" and at.Parent.Name ~= "M8Blockout" do
			at = at.Parent
		end
		zone = if at then (if r.Position.Y < -60 then "- " else "+ ") .. at.Name else "none"
	end
	local list = zones[zone] or { dt = {}, cpu = 0, gpu = 0, gpuMax = 0, draws = 0, tris = 0, shadows = 0 }
	zones[zone] = list
	local stats = game:GetService("Stats")
	table.insert(list.dt, dt * 1000)
	list.cpu += stats.RenderCPUFrameTime * 1000
	list.gpu += stats.RenderGPUFrameTime * 1000
	list.gpuMax = math.max(list.gpuMax, stats.RenderGPUFrameTime * 1000)
	list.draws = math.max(list.draws, stats.SceneDrawcallCount)
	list.tris = math.max(list.tris, stats.SceneTriangleCount)
	list.shadows = math.max(list.shadows, stats.ShadowsDrawcallCount)
end)
function C.Zones()
	local rows =
		{ "\nplace | frames | mean ms | p99 | worst | CPU mean | GPU mean | GPU max | draws | tris | shadow draws" }
	for name, list in zones do
		table.sort(list.dt)
		local n, sum = #list.dt, 0
		for _, dt in list.dt do
			sum += dt
		end
		table.insert(
			rows,
			string.format(
				"%s | %d | %.2f | %.1f | %.1f | %.2f | %.2f | %.1f | %d | %d | %d",
				name,
				n,
				sum / n,
				list.dt[math.ceil(n * 0.99)],
				list.dt[n],
				list.cpu / n,
				list.gpu / n,
				list.gpuMax,
				list.draws,
				list.tris,
				list.shadows
			)
		)
	end
	table.clear(zones)
	table.sort(rows)
	return table.concat(rows, "\n")
end

local function until_(check, limit)
	local from = os.clock()
	while os.clock() - from < limit do
		if check() then
			return true
		end
		task.wait()
	end
	return false
end
C.Until = until_

local function chapter()
	return HttpService:JSONDecode(workspace:GetAttribute("Chapter"))
end
local function has(fact)
	return table.find(chapter().facts, fact) ~= nil
end
C.Has = has

local function root()
	return player.Character and player.Character:FindFirstChild("HumanoidRootPart")
end
C.Root = root

local function objective()
	local line = player.PlayerGui.JournalUI.Objective
	return if line.Visible then line.Goal.Text else "-"
end

local function say(text)
	table.insert(lines, string.format("%5.1f  %s  <%s>", os.clock() - began, text, objective()))
end
C.Say = say

local function need(ok, what)
	if not ok then
		local r = root()
		error(
			`{what} | at {r and r.Position} | {workspace:GetAttribute("Chapter")} | lift {workspace:GetAttribute("Lift")} `
				.. `| gate {workspace:GetAttribute("Gate")} {workspace:GetAttribute("GateReason")}`,
			0
		)
	end
end

function C.Walk(goal, name)
	local why = "no path"
	for _ = 1, 5 do
		local r = root()
		if ((goal - r.Position) * V(1, 0, 1)).Magnitude < 1 and math.abs(goal.Y - r.Position.Y) < 5 then
			return
		end
		local path = PathfindingService:CreatePath({ AgentRadius = 1.5, AgentHeight = 5, AgentCanJump = true })
		pcall(path.ComputeAsync, path, r.Position, goal + V(0, 2, 0))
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
				local offset = point.Position - r.Position
				local flat = V(offset.X, 0, offset.Z)
				if flat.Magnitude < 1.3 and math.abs(offset.Y) < 7 then
					break
				elseif flat.Magnitude < best - 0.3 then
					best, moved = flat.Magnitude, os.clock()
				elseif os.clock() - moved > 1.5 then
					stuck, why = true, `stuck at {r.Position} before {point.Position}`
					break
				end
				jump = point.Action == Enum.PathWaypointAction.Jump
				direction = flat.Unit
				target = V(point.Position.X, workspace.CurrentCamera.CFrame.Position.Y, point.Position.Z)
				task.wait()
			end
			if stuck then
				jump = true
				task.wait(0.3)
				break
			end
		end
		direction, target, jump = V(0, 0, 0), nil, false
		if not stuck then
			return
		end
	end
	need(false, `walk to {name}: {why}`)
end

-- In front of a prompt's part, on the floor there.
local function front(part)
	local params = RaycastParams.new()
	params.FilterDescendantsInstances = { player.Character }
	local ahead = part.Position + part.CFrame.LookVector * V(1, 0, 1) * 3.5
	local floor = workspace:Raycast(ahead, V(0, -14, 0), params)
	need(floor, `{part.Name}: no floor in front`)
	return floor.Position
end

-- Seconds between seeing a prompt and pressing: a press in the first frame it shows can be lost. Set 2 with two clients:
-- the server window in the background runs at 5 FPS and sees the body arrive about 1.5 s late, and the engine then drops
-- the press (measured).
C.Pause = 0.25

-- Looks at a prompt until it is on screen, then holds it until it triggers.
function C.Hold(part, name)
	local prompt = part:FindFirstChildWhichIsA("ProximityPrompt", true)
	local at = prompt.Parent
	target = if at:IsA("Attachment") then at.WorldPosition else at.Position
	need(
		until_(function()
			return shown[prompt]
		end, 6),
		`{name}: the prompt does not show (enabled {prompt.Enabled})`
	)
	task.wait(C.Pause)
	local fired = false
	local connection = prompt.Triggered:Connect(function()
		fired = true
	end)
	prompt:InputHoldBegin()
	local ok = until_(function()
		return fired
	end, prompt.HoldDuration + 5)
	prompt:InputHoldEnd()
	connection:Disconnect()
	target = nil
	need(ok, `{name}: the prompt does not trigger`)
end

function C.Use(part, at, name)
	C.Walk(at or front(part), name)
	C.Hold(part, name)
end

function C.Step(fact)
	local site = workspace.M8Chapter
	local duet = site.Duet
	local part = site.Steps:FindFirstChild(fact)
		or site.StandIns:FindFirstChild(fact)
		or (if fact == "duet" then duet.Piano else duet:FindFirstChild(fact))
	C.Use(part, nil, fact)
	if fact == "duet" then
		local screen = ReplicatedStorage.PianoInspect
		need(
			until_(function()
				return screen:Invoke().session
			end, 3),
			"the keys do not open"
		)
		for _, key in require(ReplicatedStorage.Shared.Config.Melody).Answer do
			screen:Invoke("Press", key)
			task.wait(0.4)
		end
	end
	need(
		until_(function()
			return has(fact)
		end, 3),
		`{fact}: refused ({player:GetAttribute("Refusal")})`
	)
	say(fact)
	if fact == "duet" then
		local door = workspace.M8Blockout.Doors.WorkroomMain
		need(
			until_(function()
				return not door.CanCollide
			end, 70),
			"the workroom stays shut"
		)
		say("workroom open")
	end
end

function C.Supply(spot)
	C.Use(workspace.M8Chapter.Gear[spot], nil, spot)
	need(
		until_(function()
			return string.find(player:GetAttribute("GearTaken"), spot, 1, true)
		end, 3),
		`{spot}: not taken`
	)
	say(`{spot}: charge {player:GetAttribute("Charge")} spares {player:GetAttribute("Spares")}`)
end

function C.Arrive()
	C.Walk(V(43, -36, 226), "the snowbank")
	direction = V(0, 0, -1)
	need(
		until_(function()
			return root().Position.Z < 186 and root().Position.Y < -30
		end, 20),
		"the snowbank does not lead in"
	)
	direction = V(0, 0, 0)
	say("in the forecourt")
end

function C.Surface()
	C.Arrive()
	C.Supply("Flashlight")
	C.Supply("BatteryGatehouse")
	for _, fact in { "map", "keepersKey", "stationPower", "hisCall", "clueTicket", "hammers", "cluePhotograph" } do
		C.Step(fact)
	end
	for _, fact in { "clueSongbook", "duet", "card", "musicBox", "sealReleased" } do
		C.Step(fact)
	end
end

function C.Ride(up)
	local lever = if up
		then workspace.Facility.Rooms.FreightElevator.Props.LiftLever
		else workspace.M8Chapter.Lift.Upper.Body.Lever
	C.Use(lever, V(-5.5, if up then -100 else -36, 7.5), "the lever")
	need(
		until_(function()
			return workspace:GetAttribute("Lift") == "Moving"
		end, 9),
		`the lift does not leave ({player:GetAttribute("LiftRefusal")})`
	)
	say("lift moving")
	need(
		until_(function()
			return workspace:GetAttribute("Lift") == nil
		end, 12),
		"the ride does not end"
	)
	need(math.abs(root().Position.Y - (if up then -33 else -97)) < 3, "wrong level")
	say("lift arrived")
end

function C.Wiring()
	local box = workspace.Facility.Rooms.PowerRoom.Props.JunctionBoxWall
	local remote = ReplicatedStorage.Remotes.ElectricalTask
	local session = nil
	local connection = remote.OnClientEvent:Connect(function(kind, id)
		if kind == "Open" then
			session = id
		end
	end)
	C.Use(box, V(-64.5, -100, -91), "the junction box")
	need(
		until_(function()
			return session
		end, 4),
		"the wiring panel does not open"
	)
	connection:Disconnect()
	local feed = 0
	for terminal in string.gmatch(workspace:GetAttribute("TestSolution"), "%d+") do
		feed += 1
		local before = box:GetAttribute("Snapshot")
		remote:FireServer(session, "Patch", feed, tonumber(terminal), tonumber(string.match(before, "^%d+")))
		until_(function()
			return box:GetAttribute("Snapshot") ~= before
		end, 1.5)
		task.wait(0.3)
	end
	need(
		until_(function()
			return string.find(box:GetAttribute("Snapshot"), ";Ready;", 1, true)
		end, 3),
		`the circuit is not ready: {box:GetAttribute("Snapshot")}`
	)
	say("wiring")
end

function C.Breaker()
	C.Use(workspace.Facility.Rooms.PowerRoom.Props.MainBreaker, V(-66.6, -100, -81), "the breaker")
	need(
		until_(function()
			return has("facilityPower")
		end, 4),
		"the breaker gives no power"
	)
	say("breaker")
end

function C.Circuits(wanted)
	local terminal = workspace.Facility.Rooms.SecurityAntechamber.Props.SecurityTerminal
	local panel = player.PlayerGui.InteractionUI.Panel
	C.Use(terminal, V(11, -100, -128), "the terminal")
	need(
		until_(function()
			return panel.Visible
		end, 4),
		"the terminal does not open"
	)
	for _, change in wanted do
		ReplicatedStorage.Remotes.Interaction:FireServer(terminal, change[1], change[2])
		need(
			until_(function()
				return (table.find(chapter().circuits, change[1]) ~= nil) == change[2]
			end, 3),
			`circuit {change[1]} does not change`
		)
		task.wait(0.6)
	end
	say(`circuits {table.concat(chapter().circuits, ",")}`)
end

function C.Power()
	C.Wiring()
	C.Breaker()
end

function C.Vault()
	local door = workspace.Facility.Rooms.VaultChamber.Props.VaultDoor
	C.Circuits({ { "records", true } })
	C.Step("clearanceA")
	C.Circuits({ { "lights", false }, { "gallery", true } })
	C.Step("clearanceB")
	C.Use(door, V(0, -100, -190.5), "the vault door")
	need(
		until_(function()
			return door:GetAttribute("State") == "Open"
		end, 30),
		`the vault does not open ({door:GetAttribute("State")})`
	)
	say("vault open")
	C.Case(V(-5, -100, -206.3))
	need(
		until_(function()
			return has("evidence")
		end, 3),
		"no evidence"
	)
	say(`evidence, {chapter().escape}`)
end

function C.Case(at)
	local case = workspace.M8Chapter.Evidence.Case
	C.Use(case, at, "the case")
	need(
		until_(function()
			return case:GetAttribute("Holder") == player.UserId
		end, 3),
		"the case is not in hand"
	)
	say("case in hand")
end

function C.Up(escape)
	if escape == "Venting" then
		C.Walk(V(-88, -28, -44), "the stair house")
		need(
			until_(function()
				return has("surfaced")
			end, 4),
			"the stair does not count as the way up"
		)
		say("climbed")
	else
		C.Ride(true)
	end
end

function C.Leave()
	C.Use(workspace.M8Chapter.Evidence.Machine, V(-56.6, -36, 31.7), "the transmitter")
	need(
		until_(function()
			return has("broadcastDone")
		end, 14),
		"the broadcast does not end"
	)
	say("broadcast done")
	C.Case(V(-54.9, -36, 32))
	C.Walk(V(0, -36, 212), "the road")
	need(
		until_(function()
			return workspace:GetAttribute("Phase") == "Results"
		end, 12),
		"the chapter does not end"
	)
	say(`{workspace:GetAttribute("Outcome")} {workspace:GetAttribute("Results")}`)
end

-- body: what to play; a stop or an end is a line of its own.
function C.Run(body)
	table.clear(lines)
	began, done = os.clock(), false
	task.spawn(function()
		local ok, err = pcall(body)
		direction, target, jump = nil, nil, false
		table.insert(lines, if ok then "DONE" else `STOPPED: {err}`)
		done = true
	end)
end

function C.Go(escape)
	C.Run(function()
		C.Surface()
		C.Ride(false)
		C.Power()
		C.Vault()
		C.Up(escape)
		C.Leave()
	end)
end

function C.Wait(limit)
	until_(function()
		return done
	end, limit)
	return table.concat(lines, "\n")
end

return C
