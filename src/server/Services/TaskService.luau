--!strict
-- Electrical restoration (M3): wire-routing puzzle at the power-room junction box, then the main breaker.
-- Server-authoritative; see docs/ARCHITECTURE.md "Electrical task" for the full contract.
--   Task  JunctionBoxWall.State: Wiring -> Ready -> Powered (forward only).
--   The breaker sets the chapter fact facilityPower in the same step as Powered. The vault follows from the facts.
-- The seed and solution stay on the server. Reset(seed) (RoundService, from the expedition seed) builds each
-- expedition's puzzle and restores the breaker, lever, tube and lamps; work from before a reset (the power-on
-- dropout) is generation-guarded. The revision keeps counting across resets, so an old request is always stale.
-- Studio only: ServerStorage attribute ElectricalSeed overrides the seed, ElectricalSolution exposes the solution
-- for tests (ServerStorage never replicates).
-- Panel sessions: one panel per player (Player attribute OpenPanel). While Wiring, the first opener becomes the
-- only operator and others are refused ("IN USE"); in Ready/Powered anyone opens it read-only. Each Open gets a new
-- session id that every request must carry, so a delayed request from an older session is rejected.
-- Clients render from one atomic attribute, Snapshot = "revision;state;patch;reading;operatorUserId".
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local TweenService = game:GetService("TweenService")

local ElectricalTask = require(ReplicatedStorage.Shared.Config.ElectricalTask)
local ElectricalPuzzle = require(script.Parent.Parent.ElectricalPuzzle)
local RateLimit = require(script.Parent.Parent.RateLimit)
local Remote = require(script.Parent.Parent.Remote)
local ChapterService = require(script.Parent.ChapterService)
local InteractionService = require(script.Parent.InteractionService)
local NoiseService = require(script.Parent.NoiseService)

type State = "Wiring" | "Ready" | "Powered"

local IS_STUDIO = RunService:IsStudio()
local N = ElectricalTask.Connections
local PANEL = "Electrical" -- OpenPanel value
local PANEL_TITLE = "JUNCTION BOX JB-2"
local BREAKER_TITLE = "MAIN BREAKER"
local ACTIONS = { Patch = true, Close = true }
local MAX_ID = 2 ^ 31

local TaskService = {}

local state: State = "Wiring"
local puzzle: ElectricalPuzzle.Puzzle
local patch: { number }
local revision = 0
local operator: Player? = nil
local sessions: { [Player]: number } = {}
local lastSession = 0

local box: Instance
local panelPrompt: ProximityPrompt
local breaker: Instance
local breakerPrompt: ProximityPrompt
local terminalLamps: { BasePart } = {}
local circuitLamp: BasePart
local readyLamp: BasePart
local readyGlow: PointLight
local handle: BasePart
local hinge: Attachment
local switchgearLamps: { BasePart } = {}
local tube: SurfaceLight
local remote: RemoteEvent
local generation = 0
local leverTween: Tween? = nil
local originals: { [Instance]: { [string]: any } } = {} -- Studio values captured at Init, restored by Reset
local triggerLimit = RateLimit.new(ElectricalTask.TriggerRate.Burst, ElectricalTask.TriggerRate.PerSecond)

local function child(parent: Instance, name: string): Instance
	local found = parent:FindFirstChild(name)
	assert(found, `TaskService: {parent:GetFullName()}.{name} missing`)
	return found
end

local function path(...: string): Instance
	local node: Instance = workspace
	for _, name in { ... } do
		node = child(node, name)
	end
	return node
end

local function isInteger(lo: number, hi: number): (any) -> boolean
	return function(value: any): boolean
		return type(value) == "number" and value % 1 == 0 and value >= lo and value <= hi
	end
end

local function isAction(value: any): boolean
	return type(value) == "string" and ACTIONS[value] == true
end

-- Studio-only record of why a prompt trigger was refused (tests read it).
local function refuse(prompt: ProximityPrompt, reason: string)
	if IS_STUDIO then
		prompt:SetAttribute("LastRejection", reason)
		prompt:SetAttribute("Rejected", ((prompt:GetAttribute("Rejected") :: number?) or 0) + 1)
	end
end

-- Pushes the authoritative state to attributes, world indicators and prompt texts. Never yields.
local function publish()
	revision += 1
	local reading = ElectricalPuzzle.Reading(patch, puzzle.solution)
	local operatorId = if operator then operator.UserId else 0
	box:SetAttribute("State", state)
	box:SetAttribute("Snapshot", `{revision};{state};{ElectricalPuzzle.Encode(patch)};{reading};{operatorId}`)
	local held = {}
	for _, terminal in patch do
		held[terminal] = true
	end
	for terminal, lamp in terminalLamps do
		lamp.Color = if held[terminal] then ElectricalTask.Amber else ElectricalTask.Red
	end
	local stateColor = if state == "Wiring"
		then ElectricalTask.Red
		elseif state == "Ready" then ElectricalTask.Amber
		else ElectricalTask.Green
	circuitLamp.Color = stateColor
	readyLamp.Color = stateColor
	readyGlow.Color = stateColor
	readyGlow.Enabled = state ~= "Wiring" -- guides players to the breaker once the circuit is closed
	panelPrompt.ObjectText = if operator then `{PANEL_TITLE} — IN USE` else PANEL_TITLE
	breakerPrompt.ObjectText = if state == "Wiring"
		then `{BREAKER_TITLE} — NO CIRCUIT`
		elseif state == "Ready" then `{BREAKER_TITLE} — READY`
		else `{BREAKER_TITLE} — ON`
end

-- Ends a player's panel session (and the operator lock it held). notify tells the client to hide the panel.
local function close(player: Player, notify: boolean)
	local id = sessions[player]
	if not id then
		return
	end
	sessions[player] = nil
	if player:GetAttribute("OpenPanel") == PANEL then
		player:SetAttribute("OpenPanel", nil)
	end
	if operator == player then
		operator = nil
		publish()
	end
	if notify and player.Parent == Players then
		remote:FireClient(player, "Close", id)
	end
end

local function onPanelTriggered(player: Player)
	if not triggerLimit:Allow(player) then
		return refuse(panelPrompt, "rate")
	end
	close(player, true) -- a re-trigger reopens with a new session id
	local open = player:GetAttribute("OpenPanel")
	if open ~= nil then
		return refuse(panelPrompt, "otherpanel")
	end
	local reachable, why = InteractionService.CanReach(player, box, ElectricalTask.DistanceSlack)
	if not reachable then
		return refuse(panelPrompt, why :: string)
	end
	if state == "Wiring" and operator ~= nil then
		return refuse(panelPrompt, "inuse")
	end
	lastSession += 1
	sessions[player] = lastSession
	player:SetAttribute("OpenPanel", PANEL)
	if state == "Wiring" then
		operator = player
		publish()
	end
	remote:FireClient(player, "Open", lastSession, box)
end

local function powerOnEffects(token: number)
	local up = CFrame.new(hinge.WorldPosition)
		* CFrame.Angles(ElectricalTask.LeverUpAngle, 0, 0)
		* CFrame.new(0, handle.Size.Y / 2, 0)
	local swing = TweenService:Create(
		handle,
		TweenInfo.new(ElectricalTask.LeverSwingTime, Enum.EasingStyle.Quad),
		{ CFrame = up }
	)
	leverTween = swing
	swing:Play()
	for _, lamp in switchgearLamps do
		lamp.Color = ElectricalTask.Green
	end
	-- One controlled dropout of the power-room tube, then it returns brighter. No repeated flashing.
	tube.Enabled = false
	task.wait(ElectricalTask.TubeOffTime)
	if token ~= generation then
		return -- reset during the dropout: Reset already restored the tube
	end
	tube.Brightness = ElectricalTask.TubeBrightness
	tube.Enabled = true
end

local function onBreakerTriggered(player: Player)
	if not triggerLimit:Allow(player) then
		return refuse(breakerPrompt, "rate")
	end
	local reachable, why = InteractionService.CanReach(player, breaker, ElectricalTask.DistanceSlack)
	if not reachable then
		return refuse(breakerPrompt, why :: string)
	end
	if state ~= "Ready" then
		return refuse(breakerPrompt, "state")
	end
	-- Check and set with no yield in between: exactly one trigger performs the transition.
	local refusal = ChapterService.Complete("facilityPower", player)
	if refusal then
		return refuse(breakerPrompt, refusal)
	end
	state = "Powered"
	breakerPrompt.Enabled = false
	publish()
	NoiseService.Emit(hinge.WorldPosition, ElectricalTask.BreakerNoise :: NoiseService.Tier, "breaker", player)
	print(`[Task] power restored by {player.UserId}`)
	remote:FireAllClients("Powered")
	task.spawn(powerOnEffects, generation)
end

local function onRequest(
	player: Player,
	session: number,
	action: string,
	feed: number,
	terminal: number,
	rev: number
): string?
	if sessions[player] ~= session then
		return "session"
	end
	local reachable, why = InteractionService.CanReach(player, box, ElectricalTask.DistanceSlack)
	if not reachable then
		close(player, true)
		return why
	end
	if action == "Close" then
		close(player, false)
		return nil
	end
	if state ~= "Wiring" then
		return "state"
	end
	if operator ~= player then
		return "operator"
	end
	if rev ~= revision then
		return "stale"
	end
	local reason = ElectricalPuzzle.Patch(patch, feed, terminal)
	if reason then
		return reason
	end
	if ElectricalPuzzle.Solved(patch, puzzle.solution) then
		state = "Ready"
		operator = nil -- the lock exists only while Wiring; the panel stays open read-only
		print(`[Task] electrical circuit closed by {player.UserId}`)
	end
	publish()
	return nil
end

local function remember(instance: Instance, properties: { string })
	local values = {}
	for _, property in properties do
		values[property] = (instance :: any)[property]
	end
	originals[instance] = values
end

-- Server-only, never yields. A new puzzle from `seed` (the Studio ElectricalSeed override wins), state Wiring, no
-- operator, every panel closed, and the breaker, lever, tube and lamps back to their Studio values.
function TaskService.Reset(seed: number)
	generation += 1
	for player in sessions do
		close(player, true)
	end
	operator = nil
	if leverTween then
		leverTween:Cancel()
		leverTween = nil
	end
	for instance, values in originals do
		for property, value in values do
			(instance :: any)[property] = value
		end
	end
	local override = ServerStorage:GetAttribute("ElectricalSeed")
	local puzzleSeed = if IS_STUDIO and type(override) == "number" then override else seed
	puzzle = ElectricalPuzzle.Generate(Random.new(puzzleSeed), N, ElectricalTask.KnownPairs)
	patch = ElectricalPuzzle.NewPatch(N)
	state = "Wiring"
	print(`[Task] electrical puzzle seed {puzzleSeed}`)
	if IS_STUDIO then
		ServerStorage:SetAttribute("ElectricalSolution", ElectricalPuzzle.Encode(puzzle.solution))
	end
	box:SetAttribute("Known", ElectricalPuzzle.EncodeKnown(puzzle))
	publish()
end

function TaskService.Init()
	local room = path("Facility", "Rooms", "PowerRoom")
	local props = child(room, "Props")
	box = child(props, "JunctionBoxWall")
	breaker = child(props, "MainBreaker")
	local foundPanelPrompt = box:FindFirstChildWhichIsA("ProximityPrompt", true)
	local foundBreakerPrompt = breaker:FindFirstChildWhichIsA("ProximityPrompt", true)
	assert(foundPanelPrompt and foundBreakerPrompt, "TaskService: panel or breaker prompt missing")
	panelPrompt, breakerPrompt = foundPanelPrompt, foundBreakerPrompt
	for terminal = 1, N do
		terminalLamps[terminal] = child(box, `TerminalLamp{terminal}`) :: BasePart
	end
	circuitLamp = child(box, "CircuitLamp") :: BasePart
	readyLamp = child(breaker, "ReadyLamp") :: BasePart
	readyGlow = child(readyLamp, "ReadyGlow") :: PointLight
	handle = child(breaker, "Handle") :: BasePart
	hinge = child(child(breaker, "Plate"), "Hinge") :: Attachment
	for _, part in props:GetChildren() do
		if part.Name == "SwitchgearLamp" and part:IsA("BasePart") then
			table.insert(switchgearLamps, part)
		end
	end
	tube = path("Facility", "Rooms", "PowerRoom", "Lights", "CeilingTubeDim", "Lens", "SurfaceLight") :: SurfaceLight
	remember(handle, { "CFrame" })
	remember(tube, { "Enabled", "Brightness" })
	remember(breakerPrompt, { "Enabled" })
	for _, lamp in switchgearLamps do
		remember(lamp, { "Color" })
	end
	-- The first puzzle comes from RoundService's boot reset (Reset), from the expedition seed.

	remote = Remote.Listen("ElectricalTask", ElectricalTask.RequestRate, {
		isInteger(1, MAX_ID),
		isAction,
		isInteger(0, N),
		isInteger(0, N),
		isInteger(0, MAX_ID),
	}, onRequest)
	panelPrompt.Triggered:Connect(onPanelTriggered)
	breakerPrompt.Triggered:Connect(onBreakerTriggered)
	Players.PlayerRemoving:Connect(function(player: Player)
		close(player, false)
		triggerLimit:Forget(player)
	end)
end

function TaskService.Start()
	while true do
		task.wait(ElectricalTask.SessionCheckInterval)
		for player in sessions do
			if not InteractionService.CanReach(player, box, ElectricalTask.DistanceSlack) then
				close(player, true)
			end
		end
	end
end

return TaskService
