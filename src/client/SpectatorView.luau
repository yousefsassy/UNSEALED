--!strict
-- The locked spectator view (M6 #049), used by RoundController. Two halves:
--   Send: while this player is a living agent and somebody spectates, its camera angles go to the server.
--   Show: while the camera's subject is the watched body, every frame right after the PlayerModule's camera step the
--     view is rebuilt from the body's eye point and the agent's own angles. The PlayerModule reads its look direction
--     back from the camera, so spectator mouse, stick or touch input is overwritten and never accumulates.
-- The eye point is the PlayerModule's (Camera.Focus) plus the crouch drop: the agent's own CameraOffset does not
-- replicate, its Stance does. Until a first sample arrives the view is level along the body's heading.
-- When samples stop (loss, Results) the last view holds. Nothing here changes a body, a binding or a camera setting,
-- so handing the camera to another subject is enough to end the lock.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config.SpectatorView)
local Movement = require(Shared.Config.Movement)
local Spectate = require(Shared.Spectate)

local EYE_BACK = CFrame.new(0, 0, 0.5) -- the PlayerModule's first-person distance behind the eye point

local player = Players.LocalPlayer

local SpectatorView = {}

local tracks: { [number]: Spectate.Track } = {} -- by UserId, this expedition only
local tracksEpoch: any = nil
local watched: Humanoid? = nil
local watchedId = 0
local yaw, pitch = 0, 0
local drop = 0 -- eased crouch drop of the eye point
local sinceSend = 0

local function dropGoal(subject: Humanoid): number
	local body = subject.Parent
	return if body and body:GetAttribute("Stance") == "Crouch" then Movement.CrouchCameraOffset else 0
end

function SpectatorView.Watch(subject: Humanoid, userId: number)
	if subject ~= watched then
		watched, watchedId = subject, userId
		drop = dropGoal(subject)
	end
end

function SpectatorView.Release()
	watched = nil
end

local function show(dt: number)
	local camera = workspace.CurrentCamera
	local subject = watched
	if not subject or camera.CameraSubject ~= subject then
		return
	end
	local track = tracks[watchedId]
	local newYaw, newPitch = nil, nil
	if track then
		newYaw, newPitch = Spectate.View(track, dt, Config.Delay)
	end
	local root = subject.RootPart
	if newYaw and newPitch then
		yaw, pitch = newYaw, newPitch
	elseif root then
		local _, heading = root.CFrame:ToOrientation()
		yaw, pitch = heading, 0
	end
	drop += (dropGoal(subject) - drop) * (1 - math.exp(-Movement.TransitionRate * dt))
	camera.CFrame = CFrame.new(camera.Focus.Position + Vector3.new(0, drop, 0))
		* CFrame.fromOrientation(pitch, yaw, 0)
		* EYE_BACK
end

local function observed(phase: any): boolean
	for _, other in Players:GetPlayers() do
		if other ~= player and Spectate.Active(phase, other:GetAttribute("Agent")) then
			return true
		end
	end
	return false
end

function SpectatorView.Start()
	local remote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("SpectatorView") :: UnreliableRemoteEvent
	remote.OnClientEvent:Connect(
		function(userId: number, epoch: number, sentAt: number, newYaw: number, newPitch: number)
			if epoch ~= workspace:GetAttribute("Expedition") then
				return
			end
			if epoch ~= tracksEpoch then
				tracksEpoch = epoch
				table.clear(tracks)
			end
			local track = tracks[userId] or Spectate.NewTrack()
			tracks[userId] = track
			Spectate.Push(track, sentAt, newYaw, newPitch)
		end
	)
	RunService:BindToRenderStep("UnsealedSpectatorView", Enum.RenderPriority.Camera.Value + 1, show)
	RunService.Heartbeat:Connect(function(dt: number)
		sinceSend += dt
		if sinceSend < Config.Interval then
			return
		end
		sinceSend = math.min(sinceSend - Config.Interval, Config.Interval) -- keeps the rate when a frame is about as long
		local phase = workspace:GetAttribute("Phase")
		if phase == "Expedition" and player:GetAttribute("Agent") == "Alive" and observed(phase) then
			local ownPitch, ownYaw = workspace.CurrentCamera.CFrame:ToOrientation()
			remote:FireServer(workspace:GetAttribute("Expedition"), workspace:GetServerTimeNow(), ownYaw, ownPitch)
		end
	end)
end

return SpectatorView
