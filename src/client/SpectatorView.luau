--!strict
-- The spectator view, used by RoundController: the watched agent's own view direction (M6 #049), seen by a
-- third-person camera behind and above the body (M7 #059). Two halves:
--   Send: while this player is a living agent and somebody spectates, its camera angles go to the server.
--   Show: while the camera's subject is the watched body, every frame right after the PlayerModule's camera step the
--     camera is rebuilt from the body and the agent's replayed angles. The PlayerModule (LockFirstPerson) reads its
--     look direction back from the camera, so spectator mouse, stick or touch input is overwritten and never
--     accumulates: no orbit, no zoom, no free look.
-- Camera (Config.Camera): a pivot at the body's root (height eased, lowered by the crouch drop from the replicated
-- Stance, because the agent's own CameraOffset does not replicate), raised by Height, then a boom of Distance back
-- along the agent's view (eased, pitch capped). Two sphere sweeps of the camera's radius, root to raised pivot and
-- pivot to camera, stop it short of anything bodies collide with. The boom then settles clear of visual-only art
-- (CameraOccluders, M7 #075A): the camera does not rest inside it, but a piece it only passes does not pull it in.
-- Only when the pivot itself is in art, and so leaves the camera no clear place, is the pivot lowered out of it. The Listener and every character are ignored, and nothing is made transparent. A shorter boom applies at once, a
-- longer one eases back.
-- Body: the PlayerModule's transparency controller hides the subject for its own first-person camera; the body is
-- shown again every frame (hidden only while the boom is shorter than HideDistance) and reset on release or a new
-- target. Flashlight: the watched agent's light (FlashlightController's head attachment) points along the agent's
-- replayed view, not the spectator camera's, and gets its usual offset back on release or a new target.
-- Until a first sample arrives the view is level along the body's heading. When samples stop (loss, Results) the
-- last view holds. No binding or camera setting changes, so handing the camera to another subject ends the lock.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config.SpectatorView)
local Flashlight = require(Shared.Config.Flashlight)
local Movement = require(Shared.Config.Movement)
local Spectate = require(Shared.Spectate)
local CameraOccluders = require(script.Parent.CameraOccluders)

local CAMERA = Config.Camera
local LIGHT_NAME = "UnsealedFlashlight" -- FlashlightController's teammate light attachment, in the Head

local player = Players.LocalPlayer

local SpectatorView = {}

local tracks: { [number]: Spectate.Track } = {} -- by UserId, this expedition only
local tracksEpoch: any = nil
local watched: Humanoid? = nil
local watchedId = 0
local yaw, pitch = 0, 0 -- the agent's replayed view
local LEVEL_CHANGE = 30 -- studs of height between two frames that no body falls or climbs
local camYaw, camPitch, pivotY, boom = 0, 0, 0, 0 -- the camera's eased state
local fresh = true -- the next frame places the camera without easing (a new target)
local drop = 0 -- eased crouch drop of the pivot
local sinceSend = 0

local sweep = RaycastParams.new()
sweep.FilterType = Enum.RaycastFilterType.Exclude
sweep.RespectCanCollide = true -- walls, ceilings, closed doors; visual-only art is CameraOccluders' part

local function dropGoal(subject: Humanoid): number
	local body = subject.Parent
	return if body and body:GetAttribute("Stance") == "Crouch" then Movement.CrouchCameraOffset else 0
end

-- Parts and decals, as the PlayerModule's transparency controller handles them; 1 hides, 0 shows.
local function setHidden(body: Instance, hidden: boolean)
	local value = if hidden then 1 else 0
	for _, item in body:GetDescendants() do
		if (item:IsA("BasePart") or item:IsA("Decal")) and item.LocalTransparencyModifier ~= value then
			item.LocalTransparencyModifier = value
		end
	end
end

local function lightOf(body: Instance): Attachment?
	local head = body:FindFirstChild("Head")
	local attachment = head and head:FindFirstChild(LIGHT_NAME)
	return if attachment and attachment:IsA("Attachment") then attachment else nil
end

-- Undoes the per-frame overrides on a body that is no longer watched.
local function restore(subject: Humanoid)
	local body = subject.Parent
	if body then
		setHidden(body, false)
		local attachment = lightOf(body)
		if attachment then
			attachment.CFrame = Flashlight.RemoteOffset
		end
	end
end

function SpectatorView.Watch(subject: Humanoid, userId: number)
	if subject ~= watched then
		if watched then
			restore(watched)
		end
		watched, watchedId = subject, userId
		drop = dropGoal(subject)
		fresh = true
	end
end

function SpectatorView.Release()
	if watched then
		restore(watched)
		watched = nil
	end
end

-- Sweeps the camera volume along `direction` from `origin` (which is in open air) and returns how far it got.
local function reach(origin: Vector3, direction: Vector3): number
	local length = direction.Magnitude
	if length < 1e-3 then
		return length
	end
	local hit = workspace:Spherecast(origin, CAMERA.Radius, direction, sweep)
	return if hit then hit.Distance else length
end

local function show(dt: number)
	local camera = workspace.CurrentCamera
	local subject = watched
	if not subject or camera.CameraSubject ~= subject then
		return
	end
	local root = subject.RootPart
	local body = subject.Parent
	if not root or not body then
		return
	end
	local track = tracks[watchedId]
	local newYaw, newPitch = nil, nil
	if track then
		newYaw, newPitch = Spectate.View(track, dt, Config.Delay)
	end
	if newYaw and newPitch then
		yaw, pitch = newYaw, newPitch
	else
		local _, heading = root.CFrame:ToOrientation()
		yaw, pitch = heading, 0
	end
	drop = Spectate.Ease(drop, dropGoal(subject), Movement.TransitionRate, dt)
	local goalPitch = math.clamp(pitch, -CAMERA.PitchLimit, CAMERA.PitchLimit)
	local origin = root.Position
	if math.abs(origin.Y - pivotY) > LEVEL_CHANGE then
		fresh = true -- the watched agent rode the lift: cut to the other level instead of flying there
	end
	if fresh then
		camYaw, camPitch, pivotY = yaw, goalPitch, origin.Y
	else
		camYaw = Spectate.EaseAngle(camYaw, yaw, CAMERA.FollowRate, dt)
		camPitch = Spectate.Ease(camPitch, goalPitch, CAMERA.FollowRate, dt)
		pivotY = Spectate.Ease(pivotY, origin.Y, CAMERA.HeightRate, dt)
	end

	local ignore: { Instance } = { body } -- the watched body may no longer be its player's character
	for _, other in Players:GetPlayers() do
		if other.Character then
			table.insert(ignore, other.Character)
		end
	end
	sweep.FilterDescendantsInstances = ignore
	-- The root is inside the body's own collision space, so the first sweep starts in open air.
	local lift = Vector3.new(0, pivotY + drop + CAMERA.Height - origin.Y, 0)
	local up = if lift.Y < 0 then -Vector3.yAxis else Vector3.yAxis
	local rise = reach(origin, lift)
	local rotation = CFrame.fromOrientation(camPitch, camYaw, 0)
	local back = -rotation.LookVector
	local function place(height: number): (Vector3, number, boolean)
		local pivot = origin + up * height
		local allowed = reach(pivot, back * CAMERA.Distance)
		local length = if fresh then allowed else Spectate.Boom(boom, allowed, CAMERA.RestoreRate, dt)
		return pivot, CameraOccluders.Settle(pivot, back, length)
	end
	local pivot, length, clear = place(rise)
	if not clear then
		-- The pivot itself is in art (a jump into a ceiling beam), so only a lower one helps. Only then: settling every
		-- pivot dropped the view beside each pilaster, whose bounding box is deeper than its mesh (#075A).
		local lower = CameraOccluders.Settle(origin, up, rise)
		pivot, length = place(lower)
	end
	boom, fresh = length, false
	camera.CFrame = CFrame.new(pivot + back * boom) * rotation

	setHidden(body, boom < CAMERA.HideDistance)
	local attachment = lightOf(body)
	if attachment then
		local head = attachment.Parent :: BasePart
		attachment.WorldCFrame = CFrame.new((head.CFrame * Flashlight.RemoteOffset).Position)
			* CFrame.fromOrientation(pitch, yaw, 0)
	end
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
	for _, name in { "Facility", "M8Blockout", "M8Chapter" } do
		CameraOccluders.Mirror(workspace:WaitForChild(name))
	end
end

return SpectatorView
