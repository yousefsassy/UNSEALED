--!strict
-- Round lifecycle (M6): the phase, the expedition epoch and seed, the roster, spawning, death, outcomes, the way out
-- and the coordinated reset. Contract: docs/ARCHITECTURE.md "Round lifecycle (M6)".
--   Resetting -> Preparing (Admit, then Spawn) -> Expedition -> Results(Failed | Success) -> Resetting
--   Abandoned (no deployed agent left) or unable to start: Resetting -> Preparing, or Idle when nobody is connected.
--   Idle holds an expedition the reset already prepared; the first arrival opens its admission (no second reset).
-- One deadline-driven tick makes every transition (Expedition.Decide). Events only update the roster.
-- Spawning: CharacterAutoLoads is false and load() is the only spawn path, never two in flight for one player. A
-- completion is judged against the epoch, the roster entry and the load token that started it; a late one (deadline
-- passed, reset, departure) destroys only the character it produced, and the body somebody died in is never accepted.
-- Death (M8-B2): one charge of the shared reserve brings back everyone who waits, at the secured checkpoint (Returns).
-- Leaving alive gives a free body on rejoin; leaving dead or hunted means coming back dead. Failure needs everybody
-- dead and no return to come. A body stays where it fell until its player returns or the round resets.
-- Checkpoints: pads (SpawnLocation) and zones in Workspace.M8Chapter (places/recovery/M8_B2_Patch.luau). Exactly one pad
-- is enabled. A zone is secured once every living, unhunted agent stands in it.
-- Replicated (server-written): Workspace Phase and Expedition (RoundState), PhaseEndsAt (server time), Outcome;
-- Player attribute Agent = Waiting | Pending | Alive | Dead | Returning. The seed stays on the server.
-- Workspace Returns (charges left) and ReturnAt (server time of the next return; nil: none is coming).
-- Leaving (M8-B2.4): the lift is transport (TransportService). The chapter ends at the outer gate alone: everyone living on
-- the road with the evidence starts a countdown; the tick re-checks it every step (cancel) and alone finalizes,
-- synchronously: reconcile, final check, Secure, snapshot. No body is loaded while the lift boards or moves.
-- Replicated: Workspace Gate = Open | Leaving (nil before the broadcast ended), GateEndsAt (server time), GateReason and
-- GateMissing (names).
-- Results (P4): Workspace Results = the frozen snapshot as JSON, for the debrief; the vault timeline halts and every
-- living character is anchored (server-set) until the reset removes them.
-- Studio only: ServerStorage attributes ExpeditionSeed, RoundAdmitTime, RoundReturnDelay, RoundTestLoadDelay and
-- RoundTestLoadFail (both also per Player, set by the server) and the BindableFunction ServerStorage.RoundTest. Outside
-- Studio (IsStudio false) the hook is never created and no override applies; ServerStorage never replicates.
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local ChapterConfig = require(ReplicatedStorage.Shared.Config.Chapter)
local Round = require(ReplicatedStorage.Shared.Config.Round)
local Spectate = require(ReplicatedStorage.Shared.Spectate)
local Expedition = require(script.Parent.Parent.Expedition)
local Returns = require(script.Parent.Parent.Returns)
local RoundState = require(script.Parent.Parent.RoundState)
local Within = require(script.Parent.Parent.Within)
local CharacterService = require(script.Parent.CharacterService)
local NoiseService = require(script.Parent.NoiseService)
local InteractionService = require(script.Parent.InteractionService)
local ChapterService = require(script.Parent.ChapterService)
local VaultService = require(script.Parent.VaultService)
local TaskService = require(script.Parent.TaskService)
local EvidenceService = require(script.Parent.EvidenceService)
local EquipmentService = require(script.Parent.EquipmentService)
local TransportService = require(script.Parent.TransportService)
local ListenerService = require(script.Parent.ListenerService)
local HouseService = require(script.Parent.HouseService)
local HidingService = require(script.Parent.HidingService)
local PhotographService = require(script.Parent.PhotographService)
local MournerService = require(script.Parent.MournerService)
local NightTestService = require(script.Parent.NightTestService)
local PianoService = require(script.Parent.PianoService)

type Phase = Expedition.Phase
type Entry = Expedition.Entry

local IS_STUDIO = RunService:IsStudio()
local MAX_SEED = 2 ^ 31 - 1

local RoundService = {}

local roster = Expedition.NewRoster()
local step: Expedition.Step? = nil
local deadline = 0 -- os.clock() time the current step ends (0: none)
local seed = 0
local startedAt = 0
local failedStarts = 0 -- expeditions in a row that could not start (no spawn succeeded)
local results: Expedition.Snapshot? = nil
local returns = Returns.New(Round)
local returnAt: number? = nil -- os.clock() time of the next return, as published
local runId = "" -- unique per expedition, across servers
local pads: { [string]: SpawnLocation } = {}
local zones: { [string]: BasePart } = {} -- by checkpoint id
local connections: { RBXScriptConnection } = {} -- this expedition's; cut at every reset
local loading: { [Player]: boolean } = {} -- a LoadCharacterAsync in flight, from any epoch
-- This expedition's spawns. Strong keys, cleared by every reset: a weak Instance key can lose its entry while the
-- Instance lives (#045), and discard() must never destroy an accepted character.
local accepted: { [Model]: boolean } = {}
-- Players leaving (PlayerRemoving fires while Parent is still Players). Weak on purpose: a departed Player is never
-- reused, and once its proxy is collected nothing can ask about it; eligible() also checks Parent.
local departing: { [Player]: boolean } = setmetatable({}, { __mode = "k" }) :: any
local departure = 0 -- os.clock() time the team leaves through the gate (0: no countdown)
local watching: { [Player]: { [BasePart]: boolean } } = {} -- the bodies each spectator also streams around

-- Enables the pad a body may appear on now, and that one alone. nil: the Listener or the Mourner is close, wait.
local function aim(): SpawnLocation?
	local near = {}
	for name, pad in pads do
		near[name] = ListenerService.Near(pad.Position, Round.ReturnClearance)
			or MournerService.Near(pad.Position, Round.ReturnClearance)
	end
	local chosen = ChapterService.ReturnPad(near)
	if not chosen then
		return nil
	end
	for name, pad in pads do
		pad.Enabled = name == chosen
	end
	return pads[chosen]
end

-- Whoever has no body would have nothing streamed in and could watch nobody (seen in #046): they stream around the
-- checkpoint, where they will appear. With a character (Alive, and Dead beside the body) the engine's focus applies.
local function setAgent(player: Player, value: string)
	if player:GetAttribute("Agent") ~= value then
		player:SetAttribute("Agent", value)
		player.ReplicationFocus = if value == "Alive" or (value == "Dead" and player.Character)
			then nil
			else pads[ChapterService.ReturnPad() :: string]
	end
end

-- A spectator streams around every living agent as well, so the one they watch is there however far away the spectator's
-- own body or checkpoint is. The client picks whom to watch and tells nobody.
local function streamSpectators()
	local phase = RoundState.Phase()
	for _, player in Players:GetPlayers() do
		local foci = watching[player] or {}
		watching[player] = foci
		local wanted = {}
		if Spectate.Active(phase, player:GetAttribute("Agent")) then
			for _, other in Players:GetPlayers() do
				local _, _, root = CharacterService.GetAlive(other)
				if other ~= player and root and other:GetAttribute("Agent") == "Alive" then
					wanted[root] = true
				end
			end
		end
		for root in foci do
			if not wanted[root] then
				foci[root] = nil
				player:RemoveReplicationFocus(root)
			end
		end
		for root in wanted do
			if not foci[root] then
				foci[root] = true
				player:AddReplicationFocus(root)
			end
		end
	end
end

local function eligible(player: Player): boolean
	return player.Parent == Players and not departing[player]
end

local function connectedCount(): number
	local n = 0
	for _, player in Players:GetPlayers() do
		if eligible(player) then
			n += 1
		end
	end
	return n
end

local function setDeadline(endsAt: number?)
	deadline = endsAt or 0
	workspace:SetAttribute("PhaseEndsAt", if endsAt then workspace:GetServerTimeNow() + (endsAt - os.clock()) else nil)
end

local function setPhase(phase: Phase, endsAt: number?)
	local from = RoundState.Phase() :: Phase
	assert(Expedition.CanTransition(from, phase), `RoundService: {from} -> {phase} is not a lifecycle transition`)
	RoundState.SetPhase(phase)
	setDeadline(endsAt)
end

local function newSeed(): number
	local override = ServerStorage:GetAttribute("ExpeditionSeed")
	local value = if IS_STUDIO and type(override) == "number" then override else Random.new():NextInteger(1, MAX_SEED)
	print(`[Round] expedition {RoundState.Epoch()} seed {value}`)
	return value
end

local function admitTime(from: Phase): number
	local override = ServerStorage:GetAttribute("RoundAdmitTime")
	if IS_STUDIO and type(override) == "number" then
		return override
	end
	return Expedition.AdmitTime(from == "Idle", failedStarts, Round)
end

-- Removes a character this expedition did not accept. An accepted (legitimate) character is never touched.
local function discard(player: Player, character: Model)
	if accepted[character] then
		return
	end
	if player.Character == character then
		player.Character = nil
	end
	character:Destroy()
end

local function admit(player: Player)
	if RoundState.Phase() ~= "Preparing" or step ~= "Admit" or not eligible(player) then
		return
	end
	if Expedition.Admit(roster, player.UserId, player.Name, Round.MaxAgents) then
		roster.entries[player.UserId].player = player
		setAgent(player, "Pending")
	end
end

local function onDied(player: Player, character: Model)
	local entry = roster.entries[player.UserId]
	if entry and entry.character == character and Expedition.Mark(roster, player.UserId, "Dead") then
		entry.diedAt = os.clock()
		EquipmentService.Drop(player, character)
		RoundState.SetAgent(player, nil)
		setAgent(player, "Dead")
		print(`[Round] {player.Name} KIA in expedition {RoundState.Epoch()}`)
	end
end

-- The body may be loaded from `at` on; it is given up SpawnDeadline later.
local function sendBack(entry: Entry, at: number)
	entry.loadAt, entry.loadBy = at, at + Round.SpawnDeadline
	setAgent(entry.player :: Player, "Returning")
end

-- The load gave no usable body. The first one is tried once more, on its own and for free; failing again is final for
-- this expedition. A return stays owed, so the next one is free.
local function noBody(player: Player, entry: Entry)
	entry.load = nil
	local status = Expedition.NoBody(roster, entry.userId)
	if status == "Returning" then
		sendBack(entry, os.clock() + Round.RejoinDelay)
		print(`[Round] {entry.name} gets a second try in {Round.RejoinDelay} s`)
	elseif status == "Failed" then
		setAgent(player, "Waiting")
	elseif status == "Dead" then
		returns.owed[entry.userId] = true
		entry.diedAt = entry.diedAt or os.clock()
		setAgent(player, "Dead")
	end
end

-- The player is gone. A body on its way stays owed; leaving while hunted counts as a death.
local function depart(entry: Entry)
	if entry.status == "Returning" then
		returns.owed[entry.userId] = true
	end
	if entry.status == "Returning" then
		entry.diedAt = entry.diedAt or os.clock()
	elseif entry.hunted and Expedition.Mark(roster, entry.userId, "Dead") then
		entry.diedAt = entry.diedAt or os.clock()
		EquipmentService.Drop(entry.player :: Player, entry.character)
	end
	Expedition.Leave(roster, entry.userId)
	entry.load = nil
	RoundState.SetAgent(entry.player :: Player, nil)
end

-- One corner of the pad per roster slot: on a small pad the engine puts every body on the same spot, one on the other.
local function place(character: Model, humanoid: Humanoid, pad: SpawnLocation, slot: number)
	local x = if slot % 2 == 1 then -pad.Size.X / 2 else pad.Size.X / 2
	local z = if slot <= 2 then -pad.Size.Z / 2 else pad.Size.Z / 2
	local height = math.max(3, humanoid.HipHeight + (humanoid.RootPart :: BasePart).Size.Y / 2)
	character:PivotTo(pad.CFrame * CFrame.new(x, pad.Size.Y / 2 + height, z))
end

local function accept(player: Player, entry: Entry, character: Model, pad: SpawnLocation)
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not character.Parent or not humanoid or humanoid.Health <= 0 or not humanoid.RootPart then
		noBody(player, entry)
		warn(`[Round] spawn of {player.Name} was not ready`)
		discard(player, character)
		return
	end
	if entry.status == "Returning" then
		print(`[Round] {player.Name} back in expedition {RoundState.Epoch()}`)
	end
	Expedition.Mark(roster, player.UserId, "Alive")
	place(character, humanoid, pad, table.find(roster.order, player.UserId) :: number)
	entry.character = character
	entry.load, entry.diedAt, entry.hunted, entry.retry = nil, nil, nil, nil
	accepted[character] = true
	RoundState.SetAgent(player, character)
	setAgent(player, "Alive")
	table.insert(
		connections,
		humanoid.Died:Connect(function()
			onDied(player, character)
		end)
	)
end

-- The one spawn path. Runs in its own thread; everything after LoadCharacterAsync returns is synchronous.
local function load(player: Player, entry: Entry, pad: SpawnLocation)
	local token = {}
	entry.load, entry.loadBy = token, os.clock() + Round.SpawnDeadline
	loading[player] = true
	local epoch = RoundState.Epoch()
	task.spawn(function()
		local delay = if IS_STUDIO
			then player:GetAttribute("RoundTestLoadDelay") or ServerStorage:GetAttribute("RoundTestLoadDelay")
			else nil
		if type(delay) == "number" then
			task.wait(delay)
		end
		local fail = player:GetAttribute("RoundTestLoadFail") or ServerStorage:GetAttribute("RoundTestLoadFail")
		local ok, err
		if IS_STUDIO and fail == true then
			ok, err = false, "RoundTestLoadFail"
		else
			ok, err = pcall(player.LoadCharacterAsync, player)
		end
		loading[player] = nil
		-- Loads never overlap for one player, so the character present now is the one this load produced (if any).
		local character = player.Character
		local current = epoch == RoundState.Epoch() and entry.load == token and eligible(player)
		if not ok then
			warn(`[Round] LoadCharacterAsync failed for {player.Name}: {err}`)
		end
		if ok and current and character and character ~= entry.character then -- not the body they died in
			accept(player, entry, character, pad)
			return
		end
		if current then
			noBody(player, entry)
		elseif ok then
			print(`[Round] late spawn of {player.Name} (expedition {epoch}) discarded`)
		end
		if character then
			discard(player, character)
		end
	end)
end

local function startLoads(now: number)
	for _, userId in roster.order do
		local entry = roster.entries[userId]
		local player = entry.player :: Player
		local wanted = entry.status == "Pending" or (entry.status == "Returning" and now >= entry.loadAt :: number)
		local pad = if wanted and not entry.load and not loading[player] then aim() else nil
		if pad then
			load(player, entry, pad)
		end
	end
end

-- Roster against the world: an Alive agent whose character died, vanished or was replaced is Dead; one who left
-- is Left. Runs at the start of every tick, so each decision (and the outcome snapshot) sees the reconciled state.
local function reconcile()
	for _, entry in roster.entries do
		if entry.status ~= "Alive" then
			continue
		end
		local player = entry.player :: Player
		if not eligible(player) then
			depart(entry)
		elseif CharacterService.GetAlive(player) ~= entry.character then
			onDied(player, entry.character)
		else
			entry.hunted = ListenerService.Hunting(player) or MournerService.Hunting(player)
		end
	end
end

local function returnConfig(): Returns.Config
	local override = ServerStorage:GetAttribute("RoundReturnDelay")
	if IS_STUDIO and type(override) == "number" then
		return {
			Reserve = Round.Reserve,
			ReturnDelay = { Solo = override, Group = override },
			TriggersPerPlayer = Round.TriggersPerPlayer,
		}
	end
	return Round
end

-- Everything that brings somebody back. Runs in the tick, Expedition only, with no yield, so a charge is spent once.
-- Returns whether anyone who is dead can still come back.
local function bringBack(now: number): boolean
	for _, player in Players:GetPlayers() do -- participants who left and came back
		local entry = roster.entries[player.UserId]
		if entry and not entry.connected and eligible(player) and Expedition.Rejoin(roster, player.UserId) then
			entry.player, entry.character = player, nil
			if entry.status == "Returning" then
				sendBack(entry, now + Round.RejoinDelay)
			else
				setAgent(player, "Dead")
			end
			print(`[Round] {player.Name} rejoined expedition {RoundState.Epoch()}: {entry.status}`)
		end
	end
	local held = departure > 0 or TransportService.Busy() -- nobody appears while the team is leaving
	local waiting, team = {}, 0
	for _, userId in roster.order do
		local entry = roster.entries[userId]
		if entry.status == "Returning" and held and not entry.load then
			entry.loadBy = math.max(entry.loadBy :: number, now + Round.SpawnDeadline) -- it has not started yet
		end
		if entry.status == "Returning" and now >= entry.loadBy :: number then -- even if an old load still hangs
			warn(`[Round] body of {entry.name} missed the deadline`)
			noBody(entry.player :: Player, entry)
		end
		if entry.connected and (entry.status == "Alive" or entry.status == "Returning" or entry.status == "Dead") then
			team += 1
			if entry.status == "Dead" then
				table.insert(waiting, userId)
			end
		end
	end
	table.sort(waiting, function(a, b)
		return (roster.entries[a].diedAt or 0) < (roster.entries[b].diedAt or 0)
	end)
	local view = { waiting = waiting, living = team - #waiting, team = team, now = now }
	local config = returnConfig()
	local due = Returns.Due(returns, view, config)
	-- One return at a time, none while the team is leaving, none beside the Listener.
	if due and now >= due and not held and Expedition.Count(roster, "Returning") == 0 and aim() then
		for _, userId in Returns.Take(returns, view, config) do
			Expedition.Return(roster, userId)
			sendBack(roster.entries[userId], now)
		end
		due = nil
		workspace:SetAttribute("Returns", returns.reserve)
		print(`[Round] return at {ChapterService.Checkpoint()}: {returns.reserve} left`)
	end
	if due ~= returnAt then
		returnAt = due
		workspace:SetAttribute("ReturnAt", if due then workspace:GetServerTimeNow() + (due - now) else nil)
	end
	if not held then
		startLoads(now)
	end
	return Returns.Possible(returns, waiting)
end

local function inside(player: Player, volume: BasePart): boolean
	local _, _, root = CharacterService.GetAlive(player)
	return root ~= nil and Within(volume, root.Position)
end

-- A checkpoint is secured by everyone living, so nobody is carried forward by a runner.
local function secureCheckpoints()
	for id, zone in zones do
		local together = Expedition.Count(roster, "Alive") > 0
		for _, entry in roster.entries do
			if
				entry.status == "Returning"
				or entry.status == "Alive" and (entry.hunted or not inside(entry.player :: Player, zone))
			then
				together = false
				break
			end
		end
		if together then
			ChapterService.Secure(id)
		end
	end
end

local function publishGate(status: string?, reason: string?, names: { string }?)
	workspace:SetAttribute("Gate", status)
	if status ~= "Leaving" then
		workspace:SetAttribute("GateEndsAt", nil)
	elseif not workspace:GetAttribute("GateEndsAt") then -- once per countdown: the two clocks drift a little
		workspace:SetAttribute("GateEndsAt", workspace:GetServerTimeNow() + (departure - os.clock()))
	end
	workspace:SetAttribute("GateReason", reason)
	workspace:SetAttribute("GateMissing", if names and #names > 0 then table.concat(names, ", ") else nil)
end

-- Opens admission on the expedition the last reset prepared (from Resetting, or from Idle on the first arrival).
local function openAdmission(from: Phase)
	local window = admitTime(from)
	step = "Admit"
	setPhase("Preparing", os.clock() + window)
	for _, player in Players:GetPlayers() do
		admit(player)
	end
	print(`[Round] expedition {RoundState.Epoch()}: admitting for {window} s ({#roster.order} admitted)`)
end

-- Must never yield (runReset checks). Invalidates first, then resets services, then removes characters.
local function reset()
	local from = RoundState.Phase() :: Phase
	setPhase("Resetting")
	step = nil
	local epoch = RoundState.NextEpoch() -- nobody may act; epoch-guarded work from before is now stale
	for _, connection in connections do
		connection:Disconnect()
	end
	table.clear(connections)
	roster = Expedition.NewRoster()
	results = nil
	returns, returnAt = Returns.New(Round), nil
	runId = HttpService:GenerateGUID(false)
	workspace:SetAttribute("Returns", returns.reserve)
	workspace:SetAttribute("ReturnAt", nil)
	departure = 0
	publishGate(nil)
	workspace:SetAttribute("Outcome", nil)
	workspace:SetAttribute("Results", nil)
	seed = newSeed()
	InteractionService.Reset()
	ChapterService.Reset()
	-- What people carry resets before characters go, so a carrier's drop callbacks are cut rather than fired.
	VaultService.Reset(Expedition.Derive(seed, "loot"))
	EvidenceService.Reset()
	EquipmentService.Reset()
	TransportService.Reset()
	TaskService.Reset(Expedition.Derive(seed, "electrical"))
	ListenerService.Reset(Expedition.Derive(seed, "listener"))
	HidingService.Reset()
	HouseService.Reset()
	PhotographService.Reset()
	NightTestService.Reset(Expedition.Derive(seed, "nighttest")) -- horror test
	MournerService.Reset(Expedition.Derive(seed, "mourner"))
	PianoService.Reset(Expedition.Derive(seed, "duet")) -- after her: a scene of hers lets go of the workroom
	table.clear(accepted)
	for _, player in Players:GetPlayers() do
		local character = player.Character
		if character then
			player.Character = nil
			character:Destroy()
		end
		NoiseService.Reset(player)
		setAgent(player, "Waiting")
	end
	if connectedCount() == 0 then
		setPhase("Idle")
		print(`[Round] idle (expedition {epoch} prepared, nobody connected)`)
		return
	end
	openAdmission(from)
end

local function runReset()
	local thread = coroutine.create(reset)
	local ok, err = coroutine.resume(thread)
	if not ok then
		error(`reset failed: {err}\n{debug.traceback(thread)}`, 0)
	end
	assert(coroutine.status(thread) == "dead", "RoundService: reset yielded; every reset path must be synchronous")
end

local function beginSpawn(now: number)
	step = "Spawn"
	setDeadline(now + Round.SpawnDeadline)
	print(`[Round] admission closed: {#roster.order} agent(s)`)
	startLoads(now)
end

local function timeout()
	for _, userId in roster.order do
		local entry = roster.entries[userId]
		if entry.status == "Pending" then
			local player = entry.player :: Player
			noBody(player, entry)
			local why = if loading[player] then "load still in flight" else "load not started"
			warn(`[Round] spawn of {entry.name} missed the deadline ({why})`)
		end
	end
end

local function start(now: number)
	step = nil
	failedStarts = 0
	startedAt = now
	setPhase("Expedition")
	ChapterService.Begin()
	print(`[Round] expedition {RoundState.Epoch()} started with {Expedition.Count(roster, "Alive")} agent(s)`)
end

-- Both outcomes enter Results here, synchronously. The debrief reads the published snapshot. Nothing of the
-- expedition may keep playing under it: the vault timeline halts (no reveal, no noise), and every living character is
-- anchored so survivors cannot walk around during the debrief. The reset removes every character, which ends that.
local function enterResults(now: number, snapshot: Expedition.Snapshot)
	results = snapshot
	VaultService.Halt()
	for _, player in Players:GetPlayers() do
		local _, _, root = CharacterService.GetAlive(player)
		if root then
			root.Anchored = true
		end
	end
	setPhase("Results", now + Round.ResultsTime)
	workspace:SetAttribute("Results", HttpService:JSONEncode(snapshot))
	workspace:SetAttribute("Outcome", snapshot.outcome)
end

local function snapshotOf(
	outcome: Expedition.Outcome,
	now: number,
	cargo: Expedition.Cargo?,
	carrier: number?
): Expedition.Snapshot
	local facts, state = ChapterService.Summary()
	return Expedition.Snapshot(roster, outcome, RoundState.Epoch(), now - startedAt, cargo, {
		id = runId,
		facts = facts,
		escape = state,
		returns = returns.used,
		carrier = carrier,
	})
end

local function finish(now: number)
	local snapshot = snapshotOf("Failed", now)
	departure = 0 -- a wipe ends any countdown
	publishGate(nil)
	enterResults(now, snapshot)
	print(`[Round] expedition {snapshot.epoch} failed after {math.round(snapshot.duration)} s: all agents lost`)
end

-- The team leaves through the gate. Called only by the tick, in the same synchronous step that reconciled the roster and
-- found it still eligible, so no event can intervene between the final check and the commit.
local function escape(now: number)
	assert(ChapterService.Complete("escaped") == nil, "RoundService: the chapter does not end here")
	local carrier = EvidenceService.Secure()
	assert(carrier, "RoundService: the team left without the evidence")
	departure = 0
	publishGate(nil)
	for _, entry in roster.entries do
		if entry.status == "Alive" and Expedition.Mark(roster, entry.userId, "Extracted") then
			RoundState.SetAgent(entry.player :: Player, nil)
		end
	end
	local holder, artifact = VaultService.Secure() -- optional
	local cargo = if holder and artifact
		then { id = artifact.Id, name = artifact.Name, rarity = artifact.Rarity, carrier = holder.UserId }
		else nil
	local snapshot = snapshotOf("Success", now, cargo, carrier.UserId)
	enterResults(now, snapshot)
	print(
		`[Round] expedition {snapshot.epoch} escaped after {math.round(snapshot.duration)} s: evidence carried by `
			.. `{carrier.Name}, artifact {if artifact then artifact.Id else "none"}, `
			.. `{Expedition.Count(roster, "Extracted")} agent(s) out`
	)
end

local function tick()
	local now = os.clock()
	local phase = RoundState.Phase() :: Phase
	if phase == "Preparing" or phase == "Expedition" then
		reconcile()
	end
	streamSpectators()
	if phase == "Expedition" and NightTestService.Over() then -- horror test
		return runReset()
	end
	local returnable = false
	if phase == "Preparing" and step == "Spawn" then
		startLoads(now) -- a load still in flight from an earlier expedition delays this player's attempt
	elseif phase == "Expedition" then
		secureCheckpoints()
		TransportService.Step(roster)
		EvidenceService.Step(Expedition.Count(roster, "Alive"))
		returnable = bringBack(now)
	end
	local refusal, missing = nil :: string?, {} :: { string }
	if phase == "Expedition" and ChapterService.Has("broadcastDone") then
		refusal, missing = TransportService.Gate(roster)
		if not refusal and departure == 0 then
			departure = now + Round.GateTime
			print(`[Round] leaving through the gate in {Round.GateTime} s`)
		end
	end
	local action = Expedition.Decide(roster, {
		phase = phase,
		step = step,
		now = now,
		deadline = deadline,
		players = connectedCount(),
		cap = Round.MaxAgents,
		departure = departure,
		extractable = refusal == nil,
		returnable = returnable,
	})
	if action == "Reset" then
		if phase == "Preparing" and step == "Spawn" then
			failedStarts += 1
			warn(`[Round] expedition {RoundState.Epoch()} could not start: no agent spawned ({failedStarts} in a row)`)
		elseif phase == "Expedition" then
			print(`[Round] expedition {RoundState.Epoch()} abandoned: every deployed agent left`)
		end
		runReset()
	elseif action == "Admit" then
		openAdmission(phase)
	elseif action == "Spawn" then
		beginSpawn(now)
	elseif action == "Timeout" then
		timeout()
	elseif action == "Start" then
		start(now)
	elseif action == "Results" then
		finish(now)
	elseif action == "Cancel" then
		departure = 0
		print(`[Round] leaving cancelled: {refusal}`)
	elseif action == "Extract" then
		return escape(now)
	end
	if RoundState.Phase() == "Expedition" and ChapterService.Has("broadcastDone") then
		publishGate(if departure > 0 then "Leaving" else "Open", refusal, missing)
	end
end

local function inspect(): any
	local agents = {}
	for _, userId in roster.order do
		local entry = roster.entries[userId]
		table.insert(agents, {
			Name = entry.name,
			Status = entry.status,
			Connected = entry.connected,
			Loading = entry.load ~= nil and entry.status ~= "Alive",
			Hunted = entry.hunted == true,
			Owed = returns.owed[userId] == true,
		})
	end
	local inFlight = 0
	for _ in loading do
		inFlight += 1
	end
	return {
		Phase = RoundState.Phase(),
		Step = step,
		Epoch = RoundState.Epoch(),
		Seed = seed,
		Remaining = if deadline > 0 then deadline - os.clock() else nil,
		Agents = agents,
		Loading = inFlight,
		Connections = #connections,
		FailedStarts = failedStarts,
		Results = results,
		Returns = returns.reserve,
		ReturnIn = if returnAt then returnAt - os.clock() else nil,
		RunId = runId,
		Departure = if departure > 0 then departure - os.clock() else nil,
		Gate = if RoundState.Phase() == "Expedition" then TransportService.Gate(roster) or "eligible" else nil,
	}
end

function RoundService.Init()
	-- Paired with the spawn path above (also set in default.project.json, so no character loads before this runs).
	Players.CharacterAutoLoads = false
	local chapter = workspace:FindFirstChild("M8Chapter")
	assert(chapter, "RoundService: Workspace.M8Chapter is missing (places/recovery/M8_B2_Patch.luau)")
	for _, pad in chapter.Checkpoints:GetChildren() do
		pads[pad.Name] = pad :: SpawnLocation
	end
	for _, zone in chapter.Zones:GetChildren() do
		zones[zone.Name] = zone :: BasePart
	end
	for _, checkpoint in ChapterConfig.Checkpoints do
		assert(pads[checkpoint.Pad], `RoundService: checkpoint pad {checkpoint.Pad} missing`)
		assert(pads[checkpoint.VentingPad or checkpoint.Pad], `RoundService: pad of {checkpoint.Id} missing`)
	end
	Players.PlayerAdded:Connect(function(player: Player)
		setAgent(player, "Waiting")
		admit(player)
	end)
	Players.PlayerRemoving:Connect(function(player: Player)
		departing[player] = true
		watching[player] = nil
		local entry = roster.entries[player.UserId]
		if entry and entry.player == player then
			-- While admission is open a departure frees the slot; after it closes the roster keeps the entry (Left).
			local open = RoundState.Phase() == "Preparing" and step == "Admit"
			if not (open and Expedition.Withdraw(roster, player.UserId)) then
				depart(entry)
			end
		end
		RoundState.SetAgent(player, nil)
	end)

	if IS_STUDIO then
		local hook = Instance.new("BindableFunction")
		hook.Name = "RoundTest"
		hook.OnInvoke = function(command: string?, arg: any): any
			if command == "Reset" then
				runReset()
			elseif command == "Kill" then -- arg: { Player }; all in one frame
				for _, player in arg do
					local _, humanoid = CharacterService.GetAlive(player)
					if humanoid then
						humanoid.Health = 0
					end
				end
			elseif command == "Leave" then -- arg: Player; as if they disconnected (a local test cannot rejoin one user)
				departing[arg] = true
				depart(roster.entries[arg.UserId])
				if arg.Character then
					arg.Character:Destroy()
				end
			elseif command == "Back" then -- arg: Player; the same user joins again
				departing[arg] = nil
				setAgent(arg, "Waiting")
			end
			return inspect()
		end
		hook.Parent = ServerStorage
	end
end

function RoundService.Start()
	for _, player in Players:GetPlayers() do
		setAgent(player, "Waiting")
	end
	runReset() -- boot reset: every service gets its first expedition state from one expedition seed
	while true do
		task.wait(Round.TickInterval)
		local ok, err = pcall(tick)
		if not ok then
			warn(`[Round] tick failed: {err}`)
		end
	end
end

return RoundService
