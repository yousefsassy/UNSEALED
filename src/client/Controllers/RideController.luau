--!strict
-- The passenger's side of a lift ride (server: TransportService; rules: Shared/Ride). Only this client can move its own
-- body without a visible jump, so at the time on the ticket (Player attribute Ride, written by the server) it moves it
-- by the exact offset, just before the camera is placed. Each ticket is used once, and only while the body stands in the
-- car the ride left from. It sends nothing: the server checks where the body is and corrects it if this did not happen.
-- Teammates move at the same moment on their own machines, but their new positions arrive later. Until then they are
-- drawn on this level; the next position from the network replaces that.
-- A light shake covers the ride. There is no ride sound yet: it needs a real recording (owner, M7).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Lift = require(ReplicatedStorage.Shared.Config.Lift)
local Ride = require(ReplicatedStorage.Shared.Ride)

local player = Players.LocalPlayer

local CATCH_UP = 3 -- seconds a teammate's position may still come from the other level
local SHAKE = 0.04 -- studs

local RideController = {}

local used = 0 -- the last ticket this client acted on
local places: { [Player]: CFrame } = {} -- where each teammate was last drawn in the car

local function rootOf(other: Player): BasePart?
	local character = other.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	return if humanoid and humanoid.Health > 0 then humanoid.RootPart else nil
end

local function onLevel(level: Ride.Level, position: Vector3): boolean
	return math.abs(position.Y - Lift.Floor[level]) < Lift.Offset / 2
end

local function drawTeammates(ticket: Ride.Ticket, from: Ride.Level, to: Ride.Level, late: number)
	for _, other in Players:GetPlayers() do
		local theirs = if other ~= player then Ride.Read(other:GetAttribute("Ride")) else nil
		local root = if theirs and theirs.token == ticket.token then rootOf(other) else nil
		if not root then
			continue
		end
		if late < CATCH_UP and not onLevel(to, root.Position) then
			if onLevel(from, root.Position) then
				root.CFrame += Ride.Shift(to)
			elseif places[other] then
				root.CFrame = places[other]
			end
		end
		places[other] = root.CFrame
	end
end

local function beforeCamera()
	local ticket = Ride.Read(player:GetAttribute("Ride"))
	if not ticket then
		return
	end
	local late = workspace:GetServerTimeNow() - ticket.swapAt
	if late < 0 then
		return
	end
	local from: Ride.Level, to: Ride.Level = "Top", "Bottom"
	if ticket.up then
		from, to = to, from
	end
	if ticket.token > used then
		used = ticket.token
		table.clear(places)
		local root = rootOf(player)
		if root and Ride.Within(from, root.Position) then
			root.CFrame += Ride.Shift(to)
		end
	end
	drawTeammates(ticket, from, to, late)
end

local function shake()
	if player:GetAttribute("Ride") then
		local t = os.clock()
		workspace.CurrentCamera.CFrame *= CFrame.new(math.noise(t * 9) * SHAKE, math.noise(t * 11, 5) * SHAKE, 0)
	end
end

function RideController.Start()
	RunService:BindToRenderStep("UnsealedRide", Enum.RenderPriority.Camera.Value - 1, beforeCamera)
	RunService:BindToRenderStep("UnsealedRideShake", Enum.RenderPriority.Camera.Value + 1, shake)
end

return RideController
