--!strict
-- Vault and artifact (M4). The only writer of VaultDoor.State; see docs/ARCHITECTURE.md "Vault" for the contract.
--   Locked -> Authorized   the chapter has everything the evidence needs: facility power and both clearances (M8-B2).
--   Authorized -> Opening  a valid door-prompt trigger; the artifact is rolled here, once (server-only).
--   Opening -> Open        the server timeline ends (Config/Vault.Duration); it does not depend on any player.
-- The opening is server-driven: a Heartbeat timeline moves the real door parts, so collision and replication stay
-- authoritative and late joiners simply receive the current CFrames. The door stops colliding while it moves, the
-- invisible Plug keeps the entrance blocked until Open, and the door collides again once no character overlaps it.
-- The rolled artifact stays in ServerStorage until Open; then the model, the Artifact attribute, the placard and the
-- Take prompt are published together. One carrier at a time (Holder = UserId, 0 = none). If the carrier dies,
-- respawns or leaves, the same artifact drops at their last valid floor spot, else back on the pedestal.
-- Replicated (VaultDoor attributes, server-written): State, Artifact (id, from Open), Holder.
-- Server-only: the seed, the rolled artifact before Open, the timeline and the drop samples.
-- Each expedition's loot seed comes from RoundService (Reset(seed), derived from the expedition seed).
-- Prompts are gated by InteractionService.CanReach, so only an acting agent (RoundState) can open or take.
-- The way out (RoundService) calls Secure(): the carried artifact has left, so it can never drop back into the world.
-- The artifact is optional: the evidence case (EvidenceService) is what the chapter is about. Settle: after a lift ride.
-- Studio only: ServerStorage attributes VaultSeed (seed) and VaultForceRoll (1..total) override the roll, and the
-- BindableFunction ServerStorage.VaultTest drives tests. Neither exists outside Studio.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local TweenService = game:GetService("TweenService")

local Artifacts = require(ReplicatedStorage.Shared.Config.Artifacts)
local Ride = require(ReplicatedStorage.Shared.Ride)
local Vault = require(ReplicatedStorage.Shared.Config.Vault)
local ArtifactRoll = require(script.Parent.Parent.ArtifactRoll)
local Carry = require(script.Parent.Parent.Carry)
local DropSpot = require(script.Parent.Parent.DropSpot)
local RateLimit = require(script.Parent.Parent.RateLimit)
local Tell = require(script.Parent.Parent.Tell)
local ChapterService = require(script.Parent.ChapterService)
local CharacterService = require(script.Parent.CharacterService)
local InteractionService = require(script.Parent.InteractionService)
local NoiseService = require(script.Parent.NoiseService)

type State = "Locked" | "Authorized" | "Opening" | "Open"
type Artifact = Artifacts.Artifact

local IS_STUDIO = RunService:IsStudio()
local CATALOG = Artifacts.Catalog
local TOTAL = ArtifactRoll.Validate(CATALOG)
local MAX_SEED = 2 ^ 31 - 1

local VaultService = {}

-- Studio objects (asserted at Init).
local rooms: Instance
local graybox: { Instance } -- M8's own floors
local props: Instance
local door: Model
local doorPrompt: ProximityPrompt
local disc: BasePart
local plug: BasePart
local statusLamp: BasePart
local movers: { BasePart } = {} -- the door leaf: Disc, Hub, HubCap, Spokes
local wheel: { [BasePart]: boolean } = {} -- the parts of the leaf that turn with the handwheel
local pistons: { BasePart } = {}
local outward: { [BasePart]: Vector3 } = {}
local emergencyLights: { Light } = {}
local hazeLight: Light
local cellLight: SpotLight
local cellLens: BasePart
local placardLines: { TextLabel } = {}
local templates: Instance
local pedestalSpot: CFrame

-- Studio values captured at Init, restored by Reset.
local originals: { [BasePart]: CFrame } = {}
local defaults: { [Instance]: { [string]: any } } = {}

-- Runtime state.
local state: State = "Locked"
local generation = 0
local rng: Random
local rolled: Artifact? = nil
local artifact: Model? = nil
local artifactPrompt: ProximityPrompt? = nil
local carry: Carry.Carry
local secured = false -- left with its carrier this expedition: no drop until Reset
local halted = false -- Results began: the vault is frozen (no timeline, no drop) until Reset
local timeline: RBXScriptConnection? = nil
local tweens: { Tween } = {}
local triggerLimit = RateLimit.new(Vault.TriggerRate.Burst, Vault.TriggerRate.PerSecond)

local function child(parent: Instance, name: string): Instance
	local found = parent:FindFirstChild(name)
	assert(found, `VaultService: {parent:GetFullName()}.{name} missing`)
	return found
end

local function remember(instance: Instance, properties: { string })
	local values = {}
	for _, property in properties do
		values[property] = (instance :: any)[property]
	end
	defaults[instance] = values
end

local function restore(instance: Instance)
	for property, value in defaults[instance] do
		(instance :: any)[property] = value
	end
end

local function tween(instance: Instance, time: number, goal: { [string]: any })
	local created = TweenService:Create(instance, TweenInfo.new(time, Enum.EasingStyle.Sine), goal)
	table.insert(tweens, created)
	created:Play()
end

-- Studio-only record of why a prompt trigger was refused (tests read it).
local function refuse(prompt: ProximityPrompt, reason: string)
	if IS_STUDIO then
		prompt:SetAttribute("LastRejection", reason)
		prompt:SetAttribute("Rejected", ((prompt:GetAttribute("Rejected") :: number?) or 0) + 1)
	end
end

local function setState(new: State)
	state = new
	door:SetAttribute("State", new)
	statusLamp.Color = Vault.StatusColors[new]
	local text = (Vault.DoorText :: { [string]: string })[new]
	doorPrompt.Enabled = text ~= nil
	if text then
		doorPrompt.ObjectText = text
	end
end

-- Door pose at t seconds into the opening (clamped). Writes CFrames only; never yields.
local function ease(t: number, start: number, duration: number, style: Enum.EasingStyle): number
	local alpha = math.clamp((t - start) / duration, 0, 1)
	return TweenService:GetValue(alpha, style, Enum.EasingDirection.InOut)
end

local function pose(t: number)
	local origin = originals[disc]
	local angle = Vault.Wheel.Angle * ease(t, Vault.Wheel.Start, Vault.Wheel.Time, Enum.EasingStyle.Quad)
	local turn = CFrame.new(origin.Position)
		* CFrame.fromAxisAngle(origin.RightVector, angle)
		* CFrame.new(-origin.Position)
	local offset = Vault.Unseat.Offset * ease(t, Vault.Unseat.Start, Vault.Unseat.Time, Enum.EasingStyle.Sine)
		+ Vault.Slide.Offset * ease(t, Vault.Slide.Start, Vault.Slide.Time, Enum.EasingStyle.Quad)
	for _, part in movers do
		local base = if wheel[part] then turn * originals[part] else originals[part]
		part.CFrame = base + offset
	end
	for i, piston in pistons do
		local start = Vault.Pistons.Start + (i - 1) * Vault.Pistons.Stagger
		local retract = Vault.Pistons.Distance * ease(t, start, Vault.Pistons.Time, Enum.EasingStyle.Quad)
		piston.CFrame = originals[piston] + outward[piston] * retract
	end
end

local characterParams = OverlapParams.new()
characterParams.FilterType = Enum.RaycastFilterType.Include

local function characters(): { Instance }
	local list = {}
	for _, player in Players:GetPlayers() do
		if player.Character then
			table.insert(list, player.Character)
		end
	end
	return list
end

-- After Open the door collides again only once no character overlaps it, so it can never trap anyone.
local function restoreCollision(token: number)
	while token == generation do
		characterParams.FilterDescendantsInstances = characters()
		if #workspace:GetPartsInPart(disc, characterParams) == 0 then
			disc.CanCollide = defaults[disc].CanCollide
			return
		end
		task.wait(Vault.CollisionCheckInterval)
	end
end

local function writePlacard(lines: { string })
	for i, label in placardLines do
		label.Text = lines[i] or ""
	end
end

local function clearHolder()
	carry.Clear()
	door:SetAttribute("Holder", 0)
end

-- The carrier is gone (Carry calls this once): the artifact goes back into the world.
local function drop(player: Player, last: Vector3?)
	door:SetAttribute("Holder", 0)
	if not artifact or not artifactPrompt then
		return
	end
	local spot = last and DropSpot(rooms, last, graybox)
	artifact:PivotTo(spot or pedestalSpot)
	artifact.Parent = props
	-- The carrier's body lies beside the drop until the reset and would hide the prompt from about half the angles (the
	-- engine's sight check hits bodies). CanReach still checks sight on the server, ignoring characters only.
	artifactPrompt.RequiresLineOfSight = false
	artifactPrompt.Enabled = true
	print(`[Vault] artifact dropped by {player.UserId} at {if spot then "last floor spot" else "pedestal"}`)
end

local function onTake(player: Player)
	local prompt = artifactPrompt
	if not prompt or not artifact then
		return
	end
	if not triggerLimit:Allow(player) then
		return refuse(prompt, "rate")
	end
	local reachable, why = InteractionService.CanReach(player, artifact, Vault.DistanceSlack)
	if not reachable then
		return refuse(prompt, why :: string)
	end
	if state ~= "Open" or carry.Holder() ~= nil or artifact.Parent == nil then
		return refuse(prompt, "state")
	end
	local character, humanoid, root = CharacterService.GetAlive(player)
	if not character or not humanoid or not root then
		return refuse(prompt, "dead")
	end
	-- Check and set with no yield in between: exactly one player becomes the carrier.
	carry.Take(player, humanoid, root.Position)
	artifact.Parent = nil
	prompt.Enabled = false
	door:SetAttribute("Holder", player.UserId)
	print(`[Vault] artifact taken by {player.UserId}`)
end

-- Publishes the rolled artifact: model on the pedestal, identity attribute, placard, Take prompt, cell light.
local function reveal()
	local chosen = rolled :: Artifact
	local model = child(templates, chosen.Model):Clone() :: Model
	local prompt = model:FindFirstChildWhichIsA("ProximityPrompt", true)
	assert(prompt, `VaultService: template {chosen.Model} has no prompt`)
	model.Name = "Artifact"
	model:PivotTo(pedestalSpot)
	prompt.ObjectText = string.upper(chosen.Name)
	prompt.Enabled = true
	prompt.Triggered:Connect(onTake)
	artifact, artifactPrompt = model, prompt
	model.Parent = props
	door:SetAttribute("Artifact", chosen.Id)
	writePlacard({
		`SPECIMEN: {string.upper(chosen.Name)}`,
		`CLASS: {string.upper(chosen.Rarity)}`,
		`PROPERTY: {chosen.Benefit}`,
		`HAZARD: {chosen.Curse or "None recorded"}`,
	})
	local color = Artifacts.RarityLight[chosen.Rarity]
	cellLens.Material = Enum.Material.Neon
	cellLens.Color = color
	cellLight.Color = color
	cellLight.Brightness = 0
	cellLight.Enabled = true
	tween(cellLight, Vault.RevealFade, { Brightness = defaults[cellLight].Brightness })
end

local function open()
	pose(Vault.Duration)
	plug.CanCollide = false
	setState("Open")
	for _, light in emergencyLights do
		tween(light, Vault.LightTweenTime * 2, { Brightness = defaults[light].Brightness })
	end
	tween(hazeLight, Vault.LightTweenTime * 2, { Brightness = defaults[hazeLight].Brightness })
	reveal()
	print(`[Vault] open; revealed {(rolled :: Artifact).Id}`)
	task.spawn(restoreCollision, generation)
end

local function startTimeline()
	local started = os.clock()
	local noiseDone = 0
	local unseated = false
	timeline = RunService.Heartbeat:Connect(function()
		local t = os.clock() - started
		pose(math.min(t, Vault.Duration))
		while noiseDone < #Vault.NoiseAt and t >= Vault.NoiseAt[noiseDone + 1] do
			noiseDone += 1
			NoiseService.Emit(originals[disc].Position, Vault.Noise :: NoiseService.Tier, "vault")
		end
		if not unseated and t >= Vault.Unseat.Start then
			unseated = true
			disc.CanCollide = false -- the moving door never pushes or pins a character
			plug.Transparency = 1 -- the seal stays collidable (entrance blocked) until Open
			tween(hazeLight, Vault.LightTweenTime, { Brightness = Vault.HazeBrightness })
		end
		if t >= Vault.Duration then
			(timeline :: RBXScriptConnection):Disconnect()
			timeline = nil
			open()
		end
	end)
end

local function roll(): (Artifact, number)
	local forced = ServerStorage:GetAttribute("VaultForceRoll")
	if IS_STUDIO and type(forced) == "number" then
		return ArtifactRoll.Pick(CATALOG, forced), forced
	end
	return ArtifactRoll.Roll(CATALOG, rng)
end

local function onDoorTriggered(player: Player)
	if not triggerLimit:Allow(player) then
		return refuse(doorPrompt, "rate")
	end
	local reachable, why = InteractionService.CanReach(player, door, Vault.DistanceSlack)
	if not reachable then
		return refuse(doorPrompt, why :: string)
	end
	if state ~= "Authorized" then
		Tell(player, ChapterService.Refusal("evidence") or "state")
		return refuse(doorPrompt, "state")
	end
	-- Check and set with no yield in between: exactly one trigger opens the vault and rolls, once.
	local chosen, number = roll()
	rolled = chosen
	setState("Opening")
	for _, light in emergencyLights do
		tween(light, Vault.LightTweenTime, { Brightness = Vault.EmergencyBrightness })
	end
	startTimeline()
	print(`[Vault] released by {player.UserId}; roll {number}/{TOTAL} -> {chosen.Id}`)
end

local function lootSeed(seed: number): number
	local override = ServerStorage:GetAttribute("VaultSeed")
	local value = if IS_STUDIO and type(override) == "number" then override else seed
	print(`[Vault] loot seed {value}`)
	return value
end

-- Locked -> Authorized. Any other state: no change.
local function authorize()
	if state == "Locked" then
		setState("Authorized")
	end
end

function VaultService.GetState(): State
	return state
end

-- The way out (RoundService, non-yielding): the carrier's artifact left with the team. Returns what was carried, or nil
-- when nobody carries it. Holder and Artifact stay as they are for the results; only Reset clears them.
function VaultService.Secure(): (Player?, Artifact?)
	local holder = carry.Holder()
	if not holder or not rolled or state ~= "Open" then
		return nil, nil
	end
	secured = true
	carry.Freeze()
	return holder, rolled
end

-- A lift ride ended on this level (TransportService): an artifact lying in the other car came along.
function VaultService.Settle(level: Ride.Level)
	if artifact and artifact.Parent and Ride.Within(Ride.Other(level), artifact:GetPivot().Position) then
		artifact:PivotTo(artifact:GetPivot() + Ride.Shift(level))
	end
end

-- Results (RoundService): the expedition is over, so the opening timeline and the light tweens stop where they are:
-- no reveal (no loot shown or replicated), no noise, and no drop (a carrier's Died or CharacterRemoving that arrives
-- after Results began leaves the artifact where it is). Reset restores every value afterwards. Never yields.
function VaultService.Halt()
	halted = true
	carry.Freeze()
	if timeline then
		timeline:Disconnect()
		timeline = nil
	end
	for _, running in tweens do
		running:Cancel()
	end
	table.clear(tweens)
end

-- Server-only, never yields. Returns the vault to Locked with the loot seed `seed`: cancels the timeline, tweens,
-- the collision check and the carrier's callbacks, destroys the artifact and restores every Studio value.
-- Production resets go through RoundService, which resets the chapter first (its facts authorize the vault) and removes
-- characters only after this has run.
function VaultService.Reset(seed: number)
	generation += 1
	VaultService.Halt()
	-- Artifact before Holder: clients read Holder -> 0 with no artifact as a reset, not a drop (no false caption).
	door:SetAttribute("Artifact", nil)
	clearHolder()
	if artifact then
		artifact:Destroy()
	end
	artifact, artifactPrompt, rolled = nil, nil, nil
	secured, halted = false, false
	for part, cframe in originals do
		part.CFrame = cframe
	end
	for instance in defaults do
		restore(instance)
	end
	writePlacard({ "CONTAINMENT C-07", "STATUS: SEALED" })
	rng = Random.new(lootSeed(seed))
	setState("Locked")
end

function VaultService.Init()
	carry = Carry(drop)
	rooms = workspace:WaitForChild("Facility"):WaitForChild("Rooms")
	graybox = { workspace:WaitForChild("M8Blockout"), workspace:WaitForChild("M8Chapter"):WaitForChild("Lift") }
	local room = child(rooms, "VaultChamber")
	props = child(room, "Props")
	door = child(props, "VaultDoor") :: Model
	disc = child(door, "Disc") :: BasePart
	plug = child(door, "Plug") :: BasePart
	statusLamp = child(door, "StatusLamp") :: BasePart
	local hub = child(door, "Hub") :: BasePart
	local foundPrompt = hub:FindFirstChildWhichIsA("ProximityPrompt", true)
	assert(foundPrompt, "VaultService: door prompt missing")
	doorPrompt = foundPrompt
	for _, part in door:GetChildren() do
		if not part:IsA("BasePart") then
			continue
		end
		originals[part] = part.CFrame
		if part.Name == "Disc" or part.Name == "Hub" or part.Name == "HubCap" or part.Name == "Spoke" then
			table.insert(movers, part)
			wheel[part] = part.Name ~= "Disc"
		elseif part.Name == "Piston" then
			table.insert(pistons, part)
		end
	end
	assert(#movers == 5 and #pistons == 4, "VaultService: door leaf or pistons missing")
	for _, piston in pistons do
		local axis = piston.CFrame.RightVector
		outward[piston] = if axis:Dot(piston.Position - disc.Position) < 0 then -axis else axis
	end
	local lights = child(room, "Lights")
	for _, name in { "EmergencyWest", "EmergencyEast" } do
		local light = child(child(child(lights, name), "Lens"), "PointLight") :: Light
		table.insert(emergencyLights, light)
		remember(light, { "Brightness" })
	end
	hazeLight = child(child(child(lights, "DoorHazeStrip"), "Lens"), "PointLight") :: Light
	cellLens = child(child(lights, "CellLight"), "Lens") :: BasePart
	cellLight = child(cellLens, "SpotLight") :: SpotLight
	local placard = child(props, "Placard")
	local gui = child(placard, "SurfaceGui")
	for i = 1, 4 do
		placardLines[i] = child(gui, `Line{i}`) :: TextLabel
	end
	templates = child(ServerStorage, "Artifacts")
	for _, entry in CATALOG do
		child(templates, entry.Model)
	end
	local top = child(props, "PedestalTop") :: BasePart
	local marker = child(child(workspace.Facility, "Markers"), "ArtifactRevealPoint") :: BasePart
	pedestalSpot = CFrame.lookAlong(
		Vector3.new(marker.Position.X, top.Position.Y + top.Size.Y / 2, marker.Position.Z),
		marker.CFrame.LookVector
	)

	remember(hazeLight, { "Brightness" })
	remember(cellLight, { "Brightness", "Color", "Enabled" })
	remember(cellLens, { "Material", "Color" })
	remember(disc, { "CanCollide" })
	remember(plug, { "CanCollide", "Transparency" })
	remember(statusLamp, { "Color" })

	door:SetAttribute("Holder", 0)
	setState("Locked") -- the loot seed comes with RoundService's boot reset (Reset)
	doorPrompt.Triggered:Connect(onDoorTriggered)
	ChapterService.OnChanged(function()
		if ChapterService.Refusal("evidence") == nil then
			authorize()
		end
	end)
	Players.PlayerRemoving:Connect(function(player: Player)
		carry.Lose(player)
		triggerLimit:Forget(player)
	end)

	if IS_STUDIO then
		local hook = Instance.new("BindableFunction")
		hook.Name = "VaultTest"
		hook.OnInvoke = function(command: string, arg: any): any
			if command == "Trigger" then -- arg: { Player }; all in one frame
				for _, player in arg do
					onDoorTriggered(player)
				end
			elseif command == "Take" then
				for _, player in arg do
					onTake(player)
				end
			elseif command == "Authorize" then -- without the chapter: tests of the door alone
				authorize()
			elseif command == "Reset" then -- a vault-only reset for tests; rounds reset through RoundService
				VaultService.Reset(Random.new():NextInteger(1, MAX_SEED))
			elseif command == "DropFrom" then -- arg: Vector3, used as the carrier's last sample
				local carrier = carry.Holder()
				if carrier then
					carry.Sample(arg)
					carry.Lose(carrier)
				end
			end
			local holder = carry.Holder()
			return {
				State = state,
				Holder = if holder then holder.UserId else 0,
				Rolled = if rolled then rolled.Id else nil,
				Secured = secured,
				Halted = halted,
				ArtifactInWorld = artifact ~= nil and artifact.Parent ~= nil,
				ArtifactPivot = if artifact then artifact:GetPivot().Position else nil,
				Timeline = timeline ~= nil,
				Tweens = #tweens,
				Generation = generation,
			}
		end
		hook.Parent = ServerStorage
	end
end

function VaultService.Start()
	while true do
		task.wait(Vault.Drop.SampleInterval)
		local carrier = carry.Holder()
		if carrier then
			local _, _, root = CharacterService.GetAlive(carrier)
			if root and DropSpot(rooms, root.Position, graybox) then
				carry.Sample(root.Position)
			end
		end
	end
end

return VaultService
