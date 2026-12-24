--!strict
-- Round lifecycle (M6): the phase, the expedition epoch and seed, the roster, spawning, death, outcomes, freight-lift
-- extraction and the coordinated reset. Contract: docs/ARCHITECTURE.md "Round lifecycle (M6)".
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
-- Extraction: the LiftLever prompt (Studio-owned) only asks; the server checks rate, reach (CanAct, distance, line of
-- sight) and Expedition.Eligibility, then starts the departure countdown. The tick re-checks eligibility every step
-- (cancel, then a rearm cooldown) and alone finalizes, synchronously: reconcile, final check, Secure, snapshot.
-- Replicated: Workspace Lift = Departing | Cancelled, LiftEndsAt (server time: departure or rearm), LiftReason;
-- Player LiftRefusal (a refused pull's reason) and LiftRefusalAt (server time).
-- Results (P4): Workspace Results = the frozen snapshot as JSON, for the debrief; the vault timeline halts and every
-- living character is anchored (server-set) until the reset removes them.
-- Studio only: ServerStorage attributes ExpeditionSeed, RoundAdmitTime, RoundReturnDelay, RoundTestLoadDelay (also per
-- Player, set by the server), RoundTestLoadFail and the BindableFunction ServerStorage.RoundTest. Outside Studio (IsStudio false)
-- the hook is never created and no override applies; ServerStorage never replicates.
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local ChapterConfig = require(ReplicatedStorage.Shared.Config.Chapter)
local Round = require(ReplicatedStorage.Shared.Config.Round)
local Expedition = require(script.Parent.Parent.Expedition)
local RateLimit = require(script.Parent.Parent.RateLimit)
local Returns = require(script.Parent.Parent.Returns)
local RoundState = require(script.Parent.Parent.RoundState)
local CharacterService = require(script.Parent.CharacterService)
local NoiseService = require(script.Parent.NoiseService)
local InteractionService = require(script.Parent.InteractionService)
local ChapterService = require(script.Parent.ChapterService)
local VaultService = require(script.Parent.VaultService)
local TaskService = require(script.Parent.TaskService)
local ListenerService = require(script.Parent.ListenerService)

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
-- Extraction.
local lever: BasePart
local leverPrompt: ProximityPrompt
local cage: BasePart -- Facility.Markers.ExtractionPoint: the volume everyone must be inside
local leverLimit = RateLimit.new(Round.LeverRate.Burst, Round.LeverRate.PerSecond)
local departure = 0 -- os.clock() time the lift leaves (0: no countdown)
local rearmAt = 0 -- os.clock() time the lever rearms after a cancel (0: armed)

-- Enables the pad a body may appear on now, and that one alone. nil: the Listener is close, wait.
local function aim(): SpawnLocation?
	local near = {}
	for name, pad in pads do
		near[name] = ListenerService.Near(pad.Position, Round.ReturnClearance)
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
		RoundState.SetAgent(player, nil)
		setAgent(player, "Dead")
		print(`[Round] {player.Name} KIA in expedition {RoundState.Epoch()}`)
	end
end

-- The load gave no usable body. At the start that is final; a return is still owed, so the next one is free.
local function noBody(player: Player, entry: Entry)
	entry.load = nil
	if Expedition.Mark(roster, entry.userId, "Failed") then
		setAgent(player, "Waiting")
	elseif Expedition.Mark(roster, entry.userId, "Dead") then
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
	if entry.status == "Returning" or entry.hunted and Expedition.Mark(roster, entry.userId, "Dead") then
		entry.diedAt = entry.diedAt or os.clock()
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
		warn(`[Round] spawn of {player.Name} was not ready; not deployed`)
		discard(player, character)
		return
	end
	if entry.status == "Returning" then
		print(`[Round] {player.Name} back in expedition {RoundState.Epoch()}`)
	end
	Expedition.Mark(roster, player.UserId, "Alive")
	place(character, humanoid, pad, table.find(roster.order, player.UserId) :: number)
	entry.character = character
	entry.load, entry.diedAt, entry.hunted = nil, nil, nil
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
		local ok, err
		if IS_STUDIO and ServerStorage:GetAttribute("RoundTestLoadFail") == true then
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
			entry.hunted = ListenerService.Hunting(player)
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

local function sendBack(entry: Entry, at: number)
	entry.loadAt, entry.loadBy = at, at + Round.SpawnDeadline
	setAgent(entry.player :: Player, "Returning")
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
	local waiting, team = {}, 0
	for _, userId in roster.order do
		local entry = roster.entries[userId]
		if entry.status == "Returning" and now >= entry.loadBy :: number then -- even if an old load still hangs
			warn(`[Round] return of {entry.name} missed the deadline; still owed`)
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
	-- One return at a time, none while the lift is leaving, none beside the Listener.
	if due and now >= due and departure == 0 and Expedition.Count(roster, "Returning") == 0 and aim() then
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
	if departure == 0 then
		startLoads(now)
	end
	return Returns.Possible(returns, waiting)
end

local function setLift(status: string?, endsAt: number?, reason: string?)
	workspace:SetAttribute("Lift", status)
	workspace:SetAttribute("LiftEndsAt", if endsAt then workspace:GetServerTimeNow() + (endsAt - os.clock()) else nil)
	workspace:SetAttribute("LiftReason", reason)
end

local function inside(player: Player, volume: BasePart): boolean
	local _, _, root = CharacterService.GetAlive(player)
	if not root then
		return false
	end
	local offset = volume.CFrame:PointToObjectSpace(root.Position)
	local half = volume.Size / 2
	return math.abs(offset.X) <= half.X and math.abs(offset.Y) <= half.Y and math.abs(offset.Z) <= half.Z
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

-- Why the lift may not leave now (nil: it may). Reads the reconciled roster and the world; never yields.
local function eligibility(): Expedition.Refusal?
	local holder = VaultService.GetHolder()
	local aboard = {}
	for _, entry in roster.entries do
		if entry.status == "Alive" then
			aboard[entry.userId] = inside(entry.player :: Player, cage)
		end
	end
	return Expedition.Eligibility(roster, {
		vaultOpen = VaultService.GetState() == "Open",
		carrier = if holder and RoundState.CanAct(holder) then holder.UserId else nil,
		aboard = aboard,
	})
end

-- A refused pull. notify: tell the puller why (eligibility and rearm reasons; not rate or reach).
local function refuseLever(player: Player, reason: string, notify: boolean)
	if notify then
		player:SetAttribute("LiftRefusal", reason)
		player:SetAttribute("LiftRefusalAt", workspace:GetServerTimeNow())
	end
	if IS_STUDIO then
		leverPrompt:SetAttribute("LastRejection", reason)
		leverPrompt:SetAttribute("Rejected", ((leverPrompt:GetAttribute("Rejected") :: number?) or 0) + 1)
	end
end

-- Lever pulled (prompt Triggered, or the Studio hook). Starts the countdown only if every check passes; check and
-- set happen with no yield in between, so one pull starts it and the rest are refused.
local function onLever(player: Player)
	if not leverLimit:Allow(player) then
		return refuseLever(player, "rate", false)
	end
	local reachable, why = InteractionService.CanReach(player, lever, Round.LeverSlack)
	if not reachable then -- CanAct inside: Expedition, an Alive participant on the character this round spawned
		return refuseLever(player, why :: string, false)
	end
	if departure > 0 then
		return refuseLever(player, "departing", false)
	end
	if os.clock() < rearmAt then
		return refuseLever(player, "rearming", true)
	end
	reconcile()
	local refusal = eligibility()
	if refusal then
		return refuseLever(player, refusal, true)
	end
	departure = os.clock() + Round.DepartureTime
	setLift("Departing", departure)
	print(`[Round] lift departure in {Round.DepartureTime} s, pulled by {player.Name}`)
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
	departure, rearmAt = 0, 0
	setLift(nil)
	workspace:SetAttribute("Outcome", nil)
	workspace:SetAttribute("Results", nil)
	seed = newSeed()
	InteractionService.Reset()
	ChapterService.Reset()
	-- The vault resets before characters go, so a carrier's drop callbacks are cut rather than fired.
	VaultService.Reset(Expedition.Derive(seed, "loot"))
	TaskService.Reset(Expedition.Derive(seed, "electrical"))
	ListenerService.Reset(Expedition.Derive(seed, "listener"))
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
			warn(`[Round] spawn of {entry.name} missed the deadline ({why}); not deployed`)
		end
	end
end

local function start(now: number)
	step = nil
	failedStarts = 0
	startedAt = now
	setPhase("Expedition")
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

local function snapshotOf(outcome: Expedition.Outcome, now: number, cargo: Expedition.Cargo?): Expedition.Snapshot
	local facts, escape = ChapterService.Summary()
	return Expedition.Snapshot(roster, outcome, RoundState.Epoch(), now - startedAt, cargo, {
		id = runId,
		facts = facts,
		escape = escape,
		returns = returns.used,
	})
end

local function finish(now: number)
	local snapshot = snapshotOf("Failed", now)
	departure, rearmAt = 0, 0 -- a wipe ends any countdown; the lift never leaves after results
	setLift(nil)
	enterResults(now, snapshot)
	print(`[Round] expedition {snapshot.epoch} failed after {math.round(snapshot.duration)} s: all agents lost`)
end

local function cancel(now: number, reason: string)
	departure = 0
	rearmAt = now + Round.RearmTime
	setLift("Cancelled", rearmAt, reason)
	print(`[Round] lift departure cancelled: {reason}`)
end

-- The lift leaves. Called only by the tick, in the same synchronous step that reconciled the roster and found the
-- expedition still eligible, so no event can intervene between the final check and the commit.
local function extract(now: number)
	local carrier, artifact = VaultService.Secure()
	assert(carrier and artifact, "RoundService: extraction committed without a carried artifact")
	departure = 0
	setLift(nil)
	for _, entry in roster.entries do
		if entry.status == "Alive" and Expedition.Mark(roster, entry.userId, "Extracted") then
			RoundState.SetAgent(entry.player :: Player, nil)
		end
	end
	local cargo = { id = artifact.Id, name = artifact.Name, rarity = artifact.Rarity, carrier = carrier.UserId }
	local snapshot = snapshotOf("Success", now, cargo)
	enterResults(now, snapshot)
	print(
		`[Round] expedition {snapshot.epoch} extracted after {math.round(snapshot.duration)} s: {artifact.Id} `
			.. `carried by {carrier.Name}, {Expedition.Count(roster, "Extracted")} agent(s) out`
	)
end

local function tick()
	local now = os.clock()
	local phase = RoundState.Phase() :: Phase
	if phase == "Preparing" or phase == "Expedition" then
		reconcile()
	end
	local returnable = false
	if phase == "Preparing" and step == "Spawn" then
		startLoads(now) -- a load still in flight from an earlier expedition delays this player's attempt
	elseif phase == "Expedition" then
		secureCheckpoints()
		returnable = bringBack(now)
	end
	if rearmAt > 0 and now >= rearmAt then
		rearmAt = 0
		setLift(nil)
	end
	local refusal = if phase == "Expedition" and departure > 0 then eligibility() else nil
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
		cancel(now, refusal :: string)
	elseif action == "Extract" then
		extract(now)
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
		Rearm = if rearmAt > 0 then rearmAt - os.clock() else nil,
		Eligibility = if RoundState.Phase() == "Expedition" then eligibility() or "eligible" else nil,
	}
end

function RoundService.Init()
	-- Paired with the spawn path above (also set in default.project.json, so no character loads before this runs).
	Players.CharacterAutoLoads = false
	local facility = workspace:WaitForChild("Facility")
	cage = facility:WaitForChild("Markers"):WaitForChild("ExtractionPoint") :: BasePart
	lever = facility
		:WaitForChild("Rooms")
		:WaitForChild("FreightElevator")
		:WaitForChild("Props")
		:WaitForChild("LiftLever") :: BasePart
	local prompt = lever:FindFirstChildWhichIsA("ProximityPrompt", true)
	assert(prompt, "RoundService: LiftLever has no ProximityPrompt (places/recovery/M6_LiftLever_Patch.luau)")
	leverPrompt = prompt
	leverPrompt.Triggered:Connect(onLever)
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
		leverLimit:Forget(player)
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
			elseif command == "Lever" then -- arg: { Player }; every server check applies, all in one frame
				for _, player in arg do
					onLever(player)
				end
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
