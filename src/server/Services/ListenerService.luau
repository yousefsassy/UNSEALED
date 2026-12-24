--!strict
-- The Listener (M5): server-owned entity driven by the pure ListenerBrain (src/server/ListenerBrain.luau).
-- Senses: NoiseService events (filtered here: nothing from inside the safe zone and nothing from above ground, not even
-- Structural noise, which ignores distance) and touch-range contact with a clear line between the bodies. It never reads a player's live position to track them: pursuit follows the brain's last
-- known position. Live positions are read only to protect players (safe zone, death) and to resolve a strike.
-- Strikes: the brain decides; the server validates the intended target only (same character, alive, range, arc,
-- line of sight, safe zone, attack id). A failed check is a miss; no other player is ever substituted.
-- Navigation: bounded asynchronous PathfindingService requests, stale results dropped by request id and
-- generation; progress-based stuck detection; never paths into or through the safe zone. No teleport recovery.
-- Replicated: the entity model's State attribute and cue attributes (Cue, CueId). Optional placeholder Sounds
-- named Cue_<name> under the root play on cues.
-- Animation: ListenerAnimation (server Animator, cosmetic only), updated after navigation each tick.
-- Audio: ListenerAudio relays the warning, retarget, telegraph and cancel cues to the one player each concerns
-- (ReplicatedStorage.Remotes.ListenerCue, server to client only). The positional creature audio is client-side.
-- Round (M6): it senses, moves and strikes only during Expedition, and only acting agents (RoundState.CanAct) can be
-- heard, touched, attended to or struck. Reset(seed) (RoundService) respawns it Dormant from the expedition seed.
-- Config Enabled = false: no entity is spawned; with no brain, noise, cues and strikes do nothing.
-- Studio only: ServerStorage attributes ListenerSeed and ListenerEnabled (overrides) and BindableFunction
-- ServerStorage.ListenerTest.
local Players = game:GetService("Players")
local PathfindingService = game:GetService("PathfindingService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local Brain = require(script.Parent.Parent.ListenerBrain)
local ListenerAnimation = require(script.Parent.Parent.ListenerAnimation)
local ListenerAudio = require(script.Parent.Parent.ListenerAudio)
local CharacterService = require(script.Parent.CharacterService)
local Listener = require(ReplicatedStorage.Shared.Config.Listener)
local Zones = require(ReplicatedStorage.Shared.Zones)
local NoiseService = require(script.Parent.NoiseService)
local Remote = require(script.Parent.Parent.Remote)
local RoundState = require(script.Parent.Parent.RoundState)

local IS_STUDIO = RunService:IsStudio()
local MAX_SEED = 2 ^ 31 - 1
local LOG_SIZE = 40

type Nav = {
	goal: Vector3?, -- the brain goal the current path serves
	waypoints: { PathWaypoint }?,
	index: number,
	request: number,
	computing: boolean,
	computedAt: number,
	failures: number,
	failGoal: Vector3?, -- the destination `failures` counts against; survives stop()
	checkAt: number,
	checkFrom: Vector3?,
}

local ListenerService = {}

local generation = 0
local seed = 0
local spawnName = ""
local brain: Brain.Brain? = nil
local model: Model? = nil
local humanoid: Humanoid? = nil
local root: BasePart? = nil
local anim: ListenerAnimation.Rig? = nil
local relay: ListenerAudio.Relay
local nav: Nav
local attackCharacter: { id: number, character: Model? }? = nil
local cueLog: { any } = {}
local strikeLog: { any } = {}

local safeBounds: BasePart
local markers: Instance
local template: Model
local patrol: { Brain.PatrolPoint } = {}

local losParams = RaycastParams.new()
losParams.FilterType = Enum.RaycastFilterType.Exclude
losParams.RespectCanCollide = true

local function newNav(): Nav
	return {
		goal = nil,
		waypoints = nil,
		index = 0,
		request = 0,
		computing = false,
		computedAt = -math.huge,
		failures = 0,
		failGoal = nil,
		checkAt = 0,
		checkFrom = nil,
	}
end
nav = newNav()

local function flat(v: Vector3): Vector3
	return Vector3.new(v.X, 0, v.Z)
end

local function push(log: { any }, entry: any)
	table.insert(log, entry)
	if #log > LOG_SIZE then
		table.remove(log, 1)
	end
end

-- Server-authoritative safe zone: inside the elevator room's Bounds box.
function ListenerService.InSafeZone(position: Vector3): boolean
	local rel = safeBounds.CFrame:PointToObjectSpace(position)
	local half = safeBounds.Size / 2
	return math.abs(rel.X) <= half.X and math.abs(rel.Y) <= half.Y and math.abs(rel.Z) <= half.Z
end

-- Hunting this player, or about to: the warning is out.
function ListenerService.Hunting(player: Player): boolean
	local b = brain
	return b ~= nil and (b.target == player or (b.warning ~= nil and b.warning.player == player))
end

function ListenerService.Near(position: Vector3, distance: number): boolean
	return root ~= nil and (root.Position - position).Magnitude < distance
end

-- True when nothing collidable lies between a and b (characters never block).
local function clearLine(a: Vector3, b: Vector3): boolean
	local ignore: { Instance } = { model :: Instance }
	for _, player in Players:GetPlayers() do
		if player.Character then
			table.insert(ignore, player.Character)
		end
	end
	losParams.FilterDescendantsInstances = ignore
	return workspace:Raycast(a, b - a, losParams) == nil
end

local function listenerSeed(given: number): number
	local override = ServerStorage:GetAttribute("ListenerSeed")
	local value = if IS_STUDIO and type(override) == "number" then override else given
	print(`[Listener] seed {value}`)
	return value
end

local function playCue(cue: Brain.Cue)
	local target = cue.player :: Player?
	push(cueLog, { name = cue.name, time = cue.time, target = target and target.Name, id = cue.id })
	print(`[Listener] cue {cue.name}{if target then " " .. target.Name else ""} t={string.format("%.2f", cue.time)}`)
	local m, r = model, root
	if not m or not r then
		return
	end
	m:SetAttribute("Cue", cue.name)
	m:SetAttribute("CueId", cue.id)
	local sound = r:FindFirstChild(`Cue_{cue.name}`)
	if sound and sound:IsA("Sound") then
		sound:Play()
	end
end

local function stop()
	nav.waypoints, nav.goal, nav.checkFrom = nil, nil, nil
	nav.request += 1 -- any computation in flight is now stale
	nav.computing = false
	if humanoid and root then
		humanoid:MoveTo(root.Position)
	end
end

local function pathValid(waypoints: { PathWaypoint }): boolean
	for _, waypoint in waypoints do
		if ListenerService.InSafeZone(waypoint.Position) then
			return false
		end
	end
	return #waypoints > 0
end

-- Yields. Tries the goal, then up to AlternativeGoals points around it. Returns waypoints or nil.
local function compute(from: Vector3, goal: Vector3): { PathWaypoint }?
	local candidates = { goal }
	for i = 1, Listener.AlternativeGoals do
		local angle = (i / Listener.AlternativeGoals) * 2 * math.pi
		table.insert(candidates, goal + Vector3.new(math.cos(angle), 0, math.sin(angle)) * Listener.AlternativeRadius)
	end
	for _, candidate in candidates do
		if ListenerService.InSafeZone(candidate) then
			continue
		end
		local path = PathfindingService:CreatePath({
			AgentRadius = Listener.AgentRadius,
			AgentHeight = Listener.AgentHeight,
			AgentCanJump = false,
			AgentCanClimb = false,
			Costs = Listener.PathCosts,
		})
		local ok = pcall(function()
			path:ComputeAsync(from, candidate)
		end)
		if ok and path.Status == Enum.PathStatus.Success then
			local waypoints = path:GetWaypoints()
			if pathValid(waypoints) then
				return waypoints
			end
		end
	end
	return nil
end

local function unreachable(b: Brain.Brain, now: number)
	nav.failures = 0
	stop()
	Brain.Unreachable(b, now)
end

local function requestPath(b: Brain.Brain, goal: Vector3, now: number)
	local r = root :: BasePart
	nav.request += 1
	local id, gen = nav.request, generation
	nav.computing, nav.goal, nav.computedAt = true, goal, now
	task.spawn(function()
		local waypoints = compute(r.Position, goal)
		if gen ~= generation or id ~= nav.request then
			return -- reset, or a newer request replaced this one
		end
		nav.computing = false
		if waypoints then
			nav.waypoints, nav.index = waypoints, math.min(2, #waypoints)
			nav.checkAt, nav.checkFrom = os.clock() + Listener.StuckWindow, r.Position
		else
			nav.failures += 1
			nav.waypoints = nil
			if nav.failures >= Listener.PathRetries then
				unreachable(b, os.clock())
			end
		end
	end)
end

-- Walks the path in hand, every frame. The Humanoid halts about a stud short of a MoveTo point, so sequencing on
-- the brain tick left it standing at waypoints. Everything that stops or replaces a path (stop, requestPath,
-- Reset) stays in charge: with no waypoints this does nothing.
local function follow()
	local waypoints, h, r = nav.waypoints, humanoid, root
	if not waypoints or not h or not r then
		return
	end
	while
		nav.index < #waypoints
		and flat(waypoints[nav.index].Position - r.Position).Magnitude < Listener.WaypointReach
	do
		nav.index += 1
	end
	h:MoveTo(waypoints[nav.index].Position)
end

local function atPathEnd(): boolean
	local waypoints, r = nav.waypoints, root
	return waypoints ~= nil
		and r ~= nil
		and nav.index >= #waypoints
		and flat(waypoints[nav.index].Position - r.Position).Magnitude < 2
end

local function navigate(b: Brain.Brain, now: number)
	local h, r = humanoid :: Humanoid, root :: BasePart
	local goal = b.goal
	h.WalkSpeed = b.speed
	if goal == nil or b.speed <= 0 then
		if nav.goal or nav.waypoints or nav.computing then
			stop()
		end
		return -- an intentional stop is never "stuck"
	end
	if ListenerService.InSafeZone(goal) then
		unreachable(b, now)
		return
	end
	-- Recovery attempts are per destination: a new one starts with a clean count.
	if not nav.failGoal or (goal - (nav.failGoal :: Vector3)).Magnitude > Listener.RepathDistance then
		nav.failGoal, nav.failures = goal, 0
	end
	local moved = nav.goal == nil or (goal - (nav.goal :: Vector3)).Magnitude > Listener.RepathDistance
	if not nav.computing then
		-- A path walked to its end is replaced at once; RepathInterval only paces replacing one still being walked.
		local due = moved and (nav.goal == nil or atPathEnd() or now - nav.computedAt >= Listener.RepathInterval)
		-- No waypoints after a failure or a stuck check: retry (bounded by PathRetries).
		if due or not nav.waypoints then
			requestPath(b, goal, now)
		end
	end
	if not nav.waypoints then
		return
	end
	local last = atPathEnd()
	-- `moved`: the path in hand still serves an older goal, so its end says nothing about this one.
	if last and not moved and not nav.computing and flat(goal - r.Position).Magnitude > Listener.ArriveDistance then
		-- The path ended at an alternative point short of the goal. A hunt waits for its evidence rules instead.
		if b.state ~= "Hunting" then
			unreachable(b, now)
		end
		return
	end
	-- Progress-based stuck detection (only while actually trying to move).
	if now >= nav.checkAt then
		local from = nav.checkFrom
		if from and not last and (r.Position - from).Magnitude < Listener.StuckProgress then
			nav.failures += 1
			print(`[Listener] stuck ({nav.failures}/{Listener.PathRetries}) at {r.Position}`)
			if nav.failures >= Listener.PathRetries then
				unreachable(b, now)
				return
			end
			nav.waypoints = nil
			nav.computedAt = -math.huge
		end
		nav.checkAt, nav.checkFrom = now + Listener.StuckWindow, r.Position
	end
end

-- Resolves a finished windup against the intended target only. Returns "hit" or the miss reason.
local function resolve(b: Brain.Brain, attack: Brain.Attack, now: number): string
	local r = root :: BasePart
	local player = attack.target :: Player
	local bound = attackCharacter
	attackCharacter = nil
	if not bound or bound.id ~= attack.id then
		return "stale"
	end
	local character, targetHumanoid, targetRoot = CharacterService.GetAlive(player)
	if
		not RoundState.CanAct(player)
		or not character
		or character ~= bound.character
		or not targetHumanoid
		or not targetRoot
	then
		return "invalid"
	end
	if ListenerService.InSafeZone(targetRoot.Position) or ListenerService.InSafeZone(r.Position) then
		return "safezone"
	end
	local offset = targetRoot.Position - r.Position
	if flat(offset).Magnitude > Listener.StrikeHorizontal or math.abs(offset.Y) > Listener.StrikeVertical then
		return "range"
	end
	if flat(offset).Magnitude > 1e-3 and attack.facing:Dot(flat(offset).Unit) < Listener.FrontArcDot then
		return "arc"
	end
	if not clearLine(r.Position, targetRoot.Position) then
		return "blocked"
	end
	targetHumanoid:TakeDamage(Listener.Damage)
	if targetHumanoid.Health <= 0 then
		Brain.TargetDown(b, player, now)
		if anim then
			ListenerAnimation.Killed(anim)
		end
	end
	return "hit"
end

-- Players the brain is attending to lose its attention when they are dead, gone, not acting agents or in the safe zone.
local function protect(b: Brain.Brain, now: number)
	local attending: { [Player]: true } = {}
	if b.target then
		attending[b.target :: Player] = true
	end
	if b.focus and b.focus.player then
		attending[b.focus.player :: Player] = true
	end
	if b.warning then
		attending[b.warning.player :: Player] = true
	end
	-- Anyone warned this hunt, even if not the target now: death or the safe zone ends their record.
	for player in b.warned do
		attending[player :: Player] = true
	end
	for player in attending do
		local _, _, targetRoot = CharacterService.GetAlive(player)
		if
			not targetRoot
			or not player.Parent
			or not RoundState.CanAct(player)
			or ListenerService.InSafeZone(targetRoot.Position)
		then
			Brain.Drop(b, player, now)
			if player.Parent then
				ListenerAudio.Clear(relay, player)
			end
			if not b.attack then -- dropping a bystander must not void a strike on the target
				attackCharacter = nil
			end
		end
	end
end

-- A replaced character (respawn) starts with no stimuli and no warning record.
local function watchCharacter(player: Player)
	player.CharacterRemoving:Connect(function()
		if brain then
			Brain.Drop(brain, player, os.clock())
			ListenerAudio.Clear(relay, player)
		end
	end)
end

local function contact(b: Brain.Brain, now: number)
	local r = root :: BasePart
	for _, player in Players:GetPlayers() do
		local _, _, targetRoot = CharacterService.GetAlive(player)
		if not targetRoot or not RoundState.CanAct(player) or ListenerService.InSafeZone(targetRoot.Position) then
			continue
		end
		local offset = targetRoot.Position - r.Position
		if
			flat(offset).Magnitude <= Listener.ContactRange
			and math.abs(offset.Y) <= Listener.StrikeVertical
			and clearLine(r.Position, targetRoot.Position)
		then
			Brain.Contact(b, player, targetRoot.Position, now)
		end
	end
end

local function step(now: number)
	local b, m, h, r = brain, model, humanoid, root
	if not b or not m or not h or not r or not m.Parent then
		return
	end
	if not RoundState.Active() then
		if nav.goal or nav.waypoints or nav.computing then
			stop() -- outside Expedition it holds still: no senses, no path, no strike
		end
		return
	end
	b.position = r.Position
	b.moving = flat(r.AssemblyLinearVelocity).Magnitude > 1
	contact(b, now)
	protect(b, now)
	local strike = Brain.Tick(b, now)
	for _, cue in Brain.TakeCues(b) do
		if cue.name == "telegraph" and b.attack then
			attackCharacter = { id = b.attack.id, character = (cue.player :: Player).Character }
			r.CFrame = CFrame.lookAlong(r.Position, b.attack.facing)
		elseif cue.name == "retarget" or cue.name == "lost" then
			attackCharacter = nil
		end
		playCue(cue)
		ListenerAudio.Cue(relay, cue, if b.attack then b.attack.id else nil)
	end
	if strike then
		local result = resolve(b, strike, now)
		push(strikeLog, { id = strike.id, time = now, target = (strike.target :: Player).Name, result = result })
		print(`[Listener] strike {strike.id} on {(strike.target :: Player).Name}: {result}`)
		if anim then
			ListenerAnimation.Struck(anim, strike.id)
		end
	end
	ListenerAudio.Attack(relay, b.attack, if strike then strike.id else nil)
	navigate(b, now)
	if anim then
		local wantsToMove = b.goal ~= nil and b.speed > 0
		local speed = flat(r.AssemblyLinearVelocity).Magnitude
		ListenerAnimation.Update(anim, b.state, b.waking, b.attack, wantsToMove, speed, h.WalkSpeed, Listener)
	end
	m:SetAttribute("State", b.state)
	if IS_STUDIO then
		m:SetAttribute("Waking", b.waking)
		m:SetAttribute("Agitated", b.agitated)
		m:SetAttribute("Target", if b.target then (b.target :: Player).Name else "")
	end
end

local function spawnEntity()
	local spawnRng = Random.new(seed)
	spawnName = Listener.SpawnPool[spawnRng:NextInteger(1, #Listener.SpawnPool)]
	local marker = markers:FindFirstChild(spawnName)
	assert(marker and marker:IsA("BasePart"), `ListenerService: spawn marker {spawnName} missing`)
	local floor = marker.Position - Vector3.new(0, marker.Size.Y / 2, 0)
	local entity = template:Clone()
	entity:PivotTo(CFrame.lookAlong(floor, marker.CFrame.LookVector))
	entity.Name = "Listener"
	local h = entity:FindFirstChildOfClass("Humanoid")
	local r = entity.PrimaryPart
	assert(h and r, "ListenerService: template needs a Humanoid and a PrimaryPart")
	h:SetStateEnabled(Enum.HumanoidStateType.Jumping, false)
	h:SetStateEnabled(Enum.HumanoidStateType.Climbing, false)
	entity:SetAttribute("State", "Dormant")
	entity.Parent = workspace
	r:SetNetworkOwner(nil)
	model, humanoid, root = entity, h, r
	anim = ListenerAnimation.Attach(h, Listener)
	brain = Brain.new(Listener, Random.new(seed + 1), patrol, r.Position) -- hears from here at once, not the origin
	print(`[Listener] spawned at {spawnName}`)
end

local function enabled(): boolean
	local override = if IS_STUDIO then ServerStorage:GetAttribute("ListenerEnabled") else nil
	return if type(override) == "boolean" then override else Listener.Enabled
end

-- Server-only, never yields. Cancels paths, attacks, timers and stale callbacks, then respawns Dormant from `given`
-- (the Studio ListenerSeed override wins). RoundService calls this as part of the coordinated round reset.
function ListenerService.Reset(given: number)
	generation += 1
	nav = newNav()
	brain, attackCharacter = nil, nil
	table.clear(cueLog)
	table.clear(strikeLog)
	if model then
		model:Destroy()
	end
	model, humanoid, root, anim = nil, nil, nil, nil -- the tracks went with the model's Animator
	seed = listenerSeed(given)
	ListenerAudio.Reset(relay, generation, Players:GetPlayers())
	if enabled() then
		spawnEntity()
	end
end

local function snapshot(): any
	local b = brain
	if not b then
		return { Spawned = false }
	end
	return {
		Spawned = model ~= nil and model.Parent ~= nil,
		Seed = seed,
		Spawn = spawnName,
		State = b.state,
		Waking = b.waking,
		Agitated = b.agitated,
		Target = if b.target then (b.target :: Player).Name else nil,
		Focus = if b.focus
			then { Player = b.focus.player and b.focus.player.Name, Position = b.focus.position }
			else nil,
		Warning = if b.warning then { Player = b.warning.player.Name, Time = b.warning.time } else nil,
		LastHuntLead = b.lastHuntLead,
		AttackFrom = if b.target then b.warned[b.target] else nil,
		LKP = b.lkp,
		LKPTime = b.lkpTime,
		Goal = b.goal,
		Speed = b.speed,
		Paused = b.paused,
		Attack = if b.attack then { Id = b.attack.id, StrikeAt = b.attack.strikeAt } else nil,
		Position = if root then root.Position else nil,
		BrainPosition = b.position,
		Velocity = if root then root.AssemblyLinearVelocity.Magnitude else nil,
		NavComputing = nav.computing,
		NavWaypoints = if nav.waypoints then #nav.waypoints else 0,
		NavIndex = nav.index,
		NavRequest = nav.request,
		NavWaypoint = if nav.waypoints then nav.waypoints[nav.index].Position else nil,
		NavFailures = nav.failures,
		Generation = generation,
		AudioCues = relay.log,
		Now = os.clock(),
		Cues = cueLog,
		Strikes = strikeLog,
		Stimuli = #b.stimuli,
		Anim = if anim
			then { Base = anim.base, Moving = anim.moving, AttackId = anim.attackId, Struck = anim.struck }
			else nil,
	}
end

function ListenerService.Init()
	local cueRemote = Remote.Send("ListenerCue")
	relay = ListenerAudio.new(function(player, kind, epoch, cueId, serverTime, attackId)
		cueRemote:FireClient(player, kind, epoch, cueId, serverTime, attackId)
	end, function()
		return workspace:GetServerTimeNow()
	end)
	local facility = workspace:WaitForChild("Facility")
	markers = facility:WaitForChild("Markers"):WaitForChild("EntitySpawnPoints")
	template = ServerStorage:WaitForChild("Entities"):WaitForChild(Listener.Template) :: Model
	local rooms = facility:WaitForChild("Rooms")
	for _, room in rooms:GetChildren() do
		local bounds = room:IsA("Model") and room.PrimaryPart
		if not bounds then
			continue
		end
		if room.Name == Listener.SafeZoneRoom then
			safeBounds = bounds
		elseif Listener.PatrolWeights[room.Name] then
			local floorY = bounds.Position.Y - bounds.Size.Y / 2
			local markerName = Listener.PatrolMarkers[room.Name]
			local at = if markerName then (markers:WaitForChild(markerName) :: BasePart).Position else bounds.Position
			table.insert(patrol, { name = room.Name, position = Vector3.new(at.X, floorY + 3, at.Z) })
		end
	end
	assert(safeBounds, "ListenerService: safe zone room missing")
	table.sort(patrol, function(a, b)
		return a.name < b.name
	end)

	-- One subscription for the server's lifetime; it always feeds the current brain.
	NoiseService.OnNoise(function(event: NoiseService.NoiseEvent)
		local b = brain
		local source = event.player
		if
			b
			and RoundState.Active()
			and (source == nil or RoundState.CanAct(source))
			and Zones.Underground(event.position)
			and not ListenerService.InSafeZone(event.position)
		then
			Brain.Hear(b, event :: any, os.clock())
		end
	end)
	Players.PlayerAdded:Connect(watchCharacter)
	Players.PlayerRemoving:Connect(function(player: Player)
		if brain then
			Brain.Drop(brain, player, os.clock())
		end
	end)

	if IS_STUDIO then
		local hook = Instance.new("BindableFunction")
		hook.Name = "ListenerTest"
		hook.OnInvoke = function(command: string, arg: any): any
			if command == "Reset" then -- a Listener-only reset for tests; rounds reset through RoundService
				ListenerService.Reset(Random.new():NextInteger(1, MAX_SEED))
			elseif command == "Emit" then -- arg: { position, tier, source, player? }; through the real NoiseService
				NoiseService.Emit(arg.position, arg.tier, arg.source, arg.player)
			elseif command == "Place" then -- arg: Vector3 floor point; Studio test placement only
				if model and root then
					model:PivotTo(CFrame.new(arg))
					root.AssemblyLinearVelocity = Vector3.zero
					stop()
				end
			elseif command == "MovePlayer" then -- arg: { player, cframe }; an authorized teleport (noise track reset)
				local character = arg.player.Character
				if character then
					NoiseService.Reset(arg.player)
					character:PivotTo(arg.cframe)
				end
			elseif command == "SafeZone" then
				return ListenerService.InSafeZone(arg)
			elseif command == "ClearLine" then
				return clearLine(arg[1], arg[2])
			end
			return snapshot()
		end
		hook.Parent = ServerStorage
	end
end

function ListenerService.Start()
	for _, player in Players:GetPlayers() do
		watchCharacter(player)
	end
	-- The first Listener spawns with RoundService's boot reset (Reset), from the expedition seed.
	RunService.Heartbeat:Connect(follow)
	while true do
		task.wait(Listener.TickInterval)
		local ok, err = pcall(step, os.clock())
		if not ok then
			warn(`[Listener] tick failed: {err}`)
		end
	end
end

return ListenerService
