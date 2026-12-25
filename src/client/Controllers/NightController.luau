--!strict
-- How dark it is, for this player alone (M8-C1a step 2, S2.0): night above ground, and below ground the accepted light of
-- the place, untouched. It goes by the height of the camera and by nothing else, so whoever watches somebody sees what
-- they see, two players on two levels each have their own light, and there is nothing to send or to put back. The place
-- keeps its own values; they are read once and never written into it. Her eyes know nothing of this: lamps and
-- flashlights decide what she sees.
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Chapter = require(ReplicatedStorage.Shared.Config.Chapter)
local Ride = require(ReplicatedStorage.Shared.Ride)

local NIGHT = { Ambient = Color3.fromRGB(18, 20, 25), Exposure = 0.1 }
-- On the maintenance stair the change lies around the line between the levels.
local TOP, BOTTOM = Chapter.SurfaceY + 8, Chapter.SurfaceY - 8
-- In the lift there is no way between them: a ride moves the body from level to level in one frame (RideController). There
-- the change takes these seconds, in the shut car, and is over before it arrives. Whoever watches a passenger sees the same.
local IN_CAR = 2.5

local NightController = {}

function NightController.Start()
	local ambient, outdoor = Lighting.Ambient, Lighting.OutdoorAmbient
	local exposure = Lighting.ExposureCompensation
	local shown = -1
	RunService.PreRender:Connect(function(dt: number)
		local at = workspace.CurrentCamera.CFrame.Position
		local dark = math.clamp((at.Y - BOTTOM) / (TOP - BOTTOM), 0, 1)
		if shown >= 0 and (Ride.Within("Top", at) or Ride.Within("Bottom", at)) then
			dark = shown + math.clamp(dark - shown, -dt / IN_CAR, dt / IN_CAR)
		end
		if dark == shown then
			return
		end
		shown = dark
		Lighting.Ambient = ambient:Lerp(NIGHT.Ambient, dark)
		Lighting.OutdoorAmbient = outdoor:Lerp(NIGHT.Ambient, dark)
		Lighting.ExposureCompensation = exposure + (NIGHT.Exposure - exposure) * dark
	end)
end

return NightController
