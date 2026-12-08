--!strict
-- Vault and artifact (M4). The only writer of VaultDoor.State; see docs/ARCHITECTURE.md "Vault" for the contract.
--   Locked -> Authorized   Authorize(), called by TaskService when the main breaker restores power.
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
-- Studio only: ServerStorage attributes VaultSeed (seed) and VaultForceRoll (1..total) override the roll, and the
-- BindableFunction ServerStorage.VaultTest drives tests. Neither exists outside Studio.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local TweenService = game:GetService("TweenService")

local Artifacts = require(ReplicatedStorage.Shared.Config.Artifacts)
local Vault = require(ReplicatedStorage.Shared.Config.Vault)
local ArtifactRoll = require(script.Parent.Parent.ArtifactRoll)
local RateLimit = require(script.Parent.Parent.RateLimit)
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
local holder: Player? = nil
local holderConnections: { RBXScriptConnection } = {}
local lastSpot: Vector3? = nil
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

local dropRay = RaycastParams.new()
dropRay.FilterType = Enum.RaycastFilterType.Exclude
dropRay.RespectCanCollide = true
local dropBox = OverlapParams.new()
dropBox.FilterType = Enum.RaycastFilterType.Exclude
dropBox.RespectCanCollide = true

-- A floor spot below origin where the artifact can rest and be recovered: a facility floor (Shell part, facing up)
-- with a clear standing box above it. nil when there is none.
local function dropSpot(origin: Vector3): CFrame?
	local exclude = characters()
	dropRay.FilterDescendantsInstances = exclude
	local hit = workspace:Raycast(origin, Vector3.new(0, -Vault.Drop.RayLength, 0), dropRay)
	if not hit or hit.Normal.Y < Vault.Drop.MinNormalY then
		return nil
	end
	local shell = hit.Instance:FindFirstAncestor("Shell")
	if not shell or not shell:IsDescendantOf(rooms) then
		return nil
	end
	dropBox.FilterDescendantsInstances = exclude
	local box = CFrame.new(hit.Position + Vector3.new(0, Vault.Drop.Clearance.Y / 2 + 0.05, 0))
	if #workspace:GetPartBoundsInBox(box, Vault.Drop.Clearance, dropBox) > 0 then
		return nil
	end
	return CFrame.new(hit.Position)
end

local function writePlacard(lines: { string })
	for i, label in placardLines do
		label.Text = lines[i] or ""
	end
end

local function clearHolder()
	for _, connection in holderConnections do
		connection:Disconnect()
	end
	table.clear(holderConnections)
	holder = nil
	lastSpot = nil
	door:SetAttribute("Holder", 0)
end

-- Puts the carried artifact back into the world. Idempotent: only the current carrier's first call does anything.
local function drop(player: Player)
	if holder ~= player or not artifact or not artifactPrompt then
		return
	end
	local spot = lastSpot and dropSpot(lastSpot)
	clearHolder()
	artifact:PivotTo(spot or pedestalSpot)
	artifact.Parent = props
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
	if not InteractionService.CanReach(player, artifact, Vault.DistanceSlack) then
		return refuse(prompt, "reach")
	end
	if state ~= "Open" or holder ~= nil or artifact.Parent == nil then
		return refuse(prompt, "state")
	end
	local character, humanoid, root = CharacterService.GetAlive(player)
	if not character or not humanoid or not root then
		return refuse(prompt, "dead")
	end
	-- Check and set with no yield in between: exactly one player becomes the carrier.
	holder = player
	lastSpot = root.Position
	artifact.Parent = nil
	prompt.Enabled = false
	door:SetAttribute("Holder", player.UserId)
	table.insert(
		holderConnections,
		humanoid.Died:Connect(function()
			drop(player)
		end)
	)
	table.insert(
		holderConnections,
		player.CharacterRemoving:Connect(function()
			drop(player)
		end)
	)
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
	if not InteractionService.CanReach(player, door, Vault.DistanceSlack) then
		return refuse(doorPrompt, "reach")
	end
	if state ~= "Authorized" then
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

local function newSeed(): number
	local override = ServerStorage:GetAttribute("VaultSeed")
	local seed = if IS_STUDIO and type(override) == "number" then override else Random.new():NextInteger(1, MAX_SEED)
	print(`[Vault] loot seed {seed}`)
	return seed
end

-- Locked -> Authorized (main breaker). Any other state: no change.
function VaultService.Authorize()
	if state == "Locked" then
		setState("Authorized")
	end
end

-- The current carrier, if any (M6 extraction).
function VaultService.GetHolder(): Player?
	return holder
end

-- Server-only. Returns the vault to Locked with a new seed: cancels the timeline, tweens, the collision check and
-- the carrier's drop callbacks, destroys the artifact and restores every Studio value. Production resets must go
-- through M6 RoundService, which resets TaskService in the same step (the breaker re-authorizes the vault).
function VaultService.Reset()
	generation += 1
	if timeline then
		timeline:Disconnect()
		timeline = nil
	end
	for _, running in tweens do
		running:Cancel()
	end
	table.clear(tweens)
	clearHolder()
	if artifact then
		artifact:Destroy()
	end
	artifact, artifactPrompt, rolled = nil, nil, nil
	for part, cframe in originals do
		part.CFrame = cframe
	end
	for instance in defaults do
		restore(instance)
	end
	writePlacard({ "CONTAINMENT C-07", "STATUS: SEALED" })
	door:SetAttribute("Artifact", nil)
	rng = Random.new(newSeed())
	setState("Locked")
end

function VaultService.Init()
	rooms = workspace:WaitForChild("Facility"):WaitForChild("Rooms")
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
	rng = Random.new(newSeed())
	setState("Locked")
	doorPrompt.Triggered:Connect(onDoorTriggered)
	Players.PlayerRemoving:Connect(function(player: Player)
		drop(player)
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
			elseif command == "Authorize" then
				VaultService.Authorize()
			elseif command == "Reset" then
				VaultService.Reset()
			elseif command == "DropFrom" then -- arg: Vector3, used as the carrier's last sample
				local carrier = holder
				if carrier then
					lastSpot = arg
					drop(carrier)
				end
			end
			return {
				State = state,
				Holder = if holder then holder.UserId else 0,
				Rolled = if rolled then rolled.Id else nil,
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
		local carrier = holder
		if carrier then
			local _, _, root = CharacterService.GetAlive(carrier)
			if root and dropSpot(root.Position) then
				lastSpot = root.Position
			end
		end
	end
end

return VaultService
