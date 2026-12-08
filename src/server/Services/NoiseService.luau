--!strict
-- Server-derived noise for The Listener (M5). Client claims never set noise.
-- Footsteps: every SampleInterval each living character is sampled from server-observed root positions.
--   Horizontal ground speed + the server-accepted Stance give the tier (see Classify).
--   Respawns and server teleports restart the track (call Reset before moving a player on purpose).
--   An unexplained jump in position counts as High. In the air (server raycast, not the humanoid state the
--   client reports) the take-off tier holds briefly, then a long fall goes silent.
-- Discrete sources (machinery, tasks, vault mechanisms) call Emit. Consumers subscribe with OnNoise.
-- Studio only: characters show NoiseTier and NoiseSpeed attributes; Workspace shows LastNoise and
-- NoiseCount_<source> (discrete sources).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Noise = require(ReplicatedStorage.Shared.Config.Noise)
local CharacterService = require(script.Parent.CharacterService)

export type Tier = "None" | "Low" | "Moderate" | "High"
export type NoiseEvent = { position: Vector3, tier: Tier, radius: number, source: string, player: Player? }
export type Track = {
	body: any,
	position: Vector3?,
	time: number,
	graceUntil: number,
	airSince: number?,
	speed: number,
	tier: Tier,
}

local IS_STUDIO = RunService:IsStudio()

local NoiseService = {}

local tracks: { [Player]: Track } = {}
local listeners: { (NoiseEvent) -> () } = {}

function NoiseService.NewTrack(): Track
	return { body = nil, position = nil, time = 0, graceUntil = 0, airSince = nil, speed = 0, tier = "None" }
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

-- Advances a track with one server-observed sample and returns the footstep tier.
-- body identifies the character's root; a different body (respawn) or a fresh track starts a grace period.
function NoiseService.Step(
	track: Track,
	body: any,
	position: Vector3,
	now: number,
	grounded: boolean,
	crouching: boolean
): Tier
	local last, lastTime = track.position, track.time
	track.position, track.time = position, now
	if track.body ~= body then
		track.body = body
		track.graceUntil = now + Noise.SpawnGrace
		track.airSince = nil
		track.speed, track.tier = 0, "None"
		return "None"
	end
	if now < track.graceUntil or last == nil then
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
		track.tier = "High"
		return "High"
	end
	if not grounded then
		local airSince = track.airSince or now
		track.airSince = airSince
		if now - airSince > Noise.AirHoldTime then
			track.tier = "None"
		end
		return track.tier
	end
	track.airSince = nil
	track.tier = NoiseService.Classify(speed, crouching)
	return track.tier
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

-- Server-side ground probe; the humanoid state is client-reported and could fake a fall.
local function isGrounded(character: Model, humanoid: Humanoid, root: BasePart): boolean
	probeParams.FilterDescendantsInstances = { character }
	local depth = humanoid.HipHeight + root.Size.Y / 2 + Noise.GroundProbeSlack
	return workspace:Raycast(root.Position, Vector3.new(0, -depth, 0), probeParams) ~= nil
end

local function sample(now: number)
	for _, player in Players:GetPlayers() do
		local track = tracks[player]
		if not track then
			track = NoiseService.NewTrack()
			tracks[player] = track
		end
		local character, humanoid, root = CharacterService.GetAlive(player)
		if not character or not humanoid or not root then
			track.body, track.speed, track.tier = nil, 0, "None"
			continue
		end
		local crouching = character:GetAttribute("Stance") == "Crouch"
		local position = root.Position
		local tier = NoiseService.Step(track, root, position, now, isGrounded(character, humanoid, root), crouching)
		if tier ~= "None" then
			NoiseService.Emit(position, tier, "footsteps", player)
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
