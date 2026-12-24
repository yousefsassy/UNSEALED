--!strict
-- Server-derived noise for The Listener (M5). Client claims never set noise.
-- Footsteps: every SampleInterval each living character is sampled from server-observed root positions.
--   Horizontal ground speed + the server-accepted Stance give the tier (see Classify).
--   Respawns and server teleports restart the track (call Reset before moving a player on purpose). A lift passenger
--   (Player attribute Ride) makes no footsteps.
--   An unexplained jump in position counts as High. In the air (server raycast, not the humanoid state the
--   client reports) the take-off tier holds briefly, then a long fall goes silent.
-- Landings (M5): a fall of at least Landing.MinDrop from the highest airborne sample emits one "landing" event.
--   The drop ends at the standing height over the probed ground, not at the root sample (it dips on impact).
-- Structural (M5): facility-wide machinery tier; only Noise.StructuralSources may emit it.
-- Discrete sources (machinery, tasks, vault mechanisms) call Emit. Consumers subscribe with OnNoise.
-- Studio only: characters show NoiseTier and NoiseSpeed attributes; Workspace shows LastNoise and
-- NoiseCount_<source> (discrete sources).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Noise = require(ReplicatedStorage.Shared.Config.Noise)
local CharacterService = require(script.Parent.CharacterService)

export type Tier = "None" | "Low" | "Moderate" | "High" | "Structural"
export type NoiseEvent = { position: Vector3, tier: Tier, radius: number, source: string, player: Player? }
export type Track = {
	body: any,
	position: Vector3?,
	time: number,
	graceUntil: number,
	airSince: number?,
	peakY: number?,
	speed: number,
	tier: Tier,
}

local IS_STUDIO = RunService:IsStudio()

local NoiseService = {}

local tracks: { [Player]: Track } = {}
local listeners: { (NoiseEvent) -> () } = {}

function NoiseService.NewTrack(): Track
	return {
		body = nil,
		position = nil,
		time = 0,
		graceUntil = 0,
		airSince = nil,
		peakY = nil,
		speed = 0,
		tier = "None",
	}
end

-- Footstep tier for a grounded horizontal speed. Crouching only earns Low while moving at crouch pace.
function NoiseService.Classify(speed: number, crouching: boolean): Tier
	if speed < Noise.StationarySpeed then
		return "None"
	end
	if crouching and speed <= Noise.LowMaxSpeed then
		return "Low"
	end
	if speed <= Noise.ModerateMaxSpeed then
		return "Moderate"
	end
	return "High"
end

-- Landing tier for a drop in studs; nil for an ordinary landing. The stance is deliberately not an input.
function NoiseService.LandingTier(drop: number): Tier?
	if drop >= Noise.Landing.HighDrop then
		return "High"
	elseif drop >= Noise.Landing.MinDrop then
		return "Moderate"
	end
	return nil
end

-- Advances a track with one server-observed sample. Returns the footstep tier and, on the one sample where a
-- meaningful fall lands, the landing tier.
-- body identifies the character's root; a different body (respawn) or a fresh track starts a grace period.
-- standY is the root height when standing on the ground under this sample (defaults to the sample's own height).
function NoiseService.Step(
	track: Track,
	body: any,
	position: Vector3,
	now: number,
	grounded: boolean,
	crouching: boolean,
	standY: number?
): (Tier, Tier?)
	local last, lastTime = track.position, track.time
	track.position, track.time = position, now
	if track.body ~= body then
		track.body = body
		track.graceUntil = now + Noise.SpawnGrace
		track.airSince, track.peakY = nil, nil
		track.speed, track.tier = 0, "None"
		return "None"
	end
	if now < track.graceUntil or last == nil then
		track.airSince, track.peakY = nil, nil
		track.speed, track.tier = 0, "None"
		return "None"
	end
	local dt = now - lastTime
	if dt <= 0 then
		return track.tier
	end
	local delta = position - last
	local speed = Vector3.new(delta.X, 0, delta.Z).Magnitude / dt
	track.speed = speed
	-- NaN fails every comparison below, so a corrupt position also lands on High.
	if not (speed <= Noise.TeleportSpeed) then
		track.airSince, track.peakY = nil, nil -- a jump in position is not a fall
		track.tier = "High"
		return "High"
	end
	if not grounded then
		local airSince = track.airSince or now
		-- The take-off point counts, so walking off a ledge measures from the ledge.
		track.peakY = math.max(track.peakY or last.Y, position.Y)
		track.airSince = airSince
		if now - airSince > Noise.AirHoldTime then
			track.tier = "None"
		end
		return track.tier
	end
	local landing = if track.peakY then NoiseService.LandingTier(track.peakY - (standY or position.Y)) else nil
	track.airSince, track.peakY = nil, nil
	track.tier = NoiseService.Classify(speed, crouching)
	return track.tier, landing
end

-- Current footstep tier of a player ("None" when unknown or dead).
function NoiseService.GetTier(player: Player): Tier
	local track = tracks[player]
	return if track then track.tier else "None"
end

-- Restart a player's track; call before any intentional server teleport so it is not read as High.
function NoiseService.Reset(player: Player)
	tracks[player] = nil
end

-- Broadcast a noise event to every subscriber.
function NoiseService.Emit(position: Vector3, tier: Tier, source: string, player: Player?)
	assert(tier ~= "Structural" or Noise.StructuralSources[source], `NoiseService: {source} cannot emit Structural`)
	local event: NoiseEvent =
		{ position = position, tier = tier, radius = Noise.Tiers[tier].Radius, source = source, player = player }
	for _, listener in listeners do
		task.spawn(listener, event)
	end
	if IS_STUDIO and source ~= "footsteps" then
		workspace:SetAttribute("LastNoise", `{source}:{tier}`)
		-- Counts real emissions per source so playtests can check exactly-once events (test code runs in its own VM).
		local key = `NoiseCount_{source}`
		workspace:SetAttribute(key, ((workspace:GetAttribute(key) :: number?) or 0) + 1)
	end
end

-- Subscribe to noise events; returns a function that unsubscribes.
function NoiseService.OnNoise(listener: (NoiseEvent) -> ()): () -> ()
	table.insert(listeners, listener)
	return function()
		local index = table.find(listeners, listener)
		if index then
			table.remove(listeners, index)
		end
	end
end

local probeParams = RaycastParams.new()
probeParams.FilterType = Enum.RaycastFilterType.Exclude
probeParams.IgnoreWater = false
probeParams.RespectCanCollide = true

-- Server-side ground probe; the humanoid state is client-reported and could fake a fall.
-- Returns the root height when standing on the ground found, or nil when airborne.
local function probeGround(character: Model, humanoid: Humanoid, root: BasePart): number?
	probeParams.FilterDescendantsInstances = { character }
	local stand = humanoid.HipHeight + root.Size.Y / 2
	local hit = workspace:Raycast(root.Position, Vector3.new(0, -(stand + Noise.GroundProbeSlack), 0), probeParams)
	return if hit then hit.Position.Y + stand else nil
end

local function sample(now: number)
	for _, player in Players:GetPlayers() do
		local track = tracks[player]
		if not track then
			track = NoiseService.NewTrack()
			tracks[player] = track
		end
		local character, humanoid, root = CharacterService.GetAlive(player)
		if not character or not humanoid or not root or player:GetAttribute("Ride") then
			track.body, track.speed, track.tier = nil, 0, "None"
			continue
		end
		local crouching = character:GetAttribute("Stance") == "Crouch"
		local position = root.Position
		local standY = probeGround(character, humanoid, root)
		local tier, landing = NoiseService.Step(track, root, position, now, standY ~= nil, crouching, standY)
		if tier ~= "None" then
			NoiseService.Emit(position, tier, "footsteps", player)
		end
		if landing then
			NoiseService.Emit(position, landing, "landing", player)
		end
		if IS_STUDIO then
			character:SetAttribute("NoiseTier", tier)
			character:SetAttribute("NoiseSpeed", math.round(track.speed * 10) / 10)
		end
	end
end

function NoiseService.Init()
	Players.PlayerRemoving:Connect(function(player: Player)
		tracks[player] = nil
	end)
end

function NoiseService.Start()
	while true do
		task.wait(Noise.SampleInterval)
		sample(os.clock())
	end
end

return NoiseService
