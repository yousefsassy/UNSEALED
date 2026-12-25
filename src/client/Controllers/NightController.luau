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

local NIGHT = { Ambient = Color3.fromRGB(18, 20, 25), Exposure = 0.1 }
-- The change lies inside the lift shaft and the maintenance stair, around the line between the levels.
local TOP, BOTTOM = Chapter.SurfaceY + 8, Chapter.SurfaceY - 8

local NightController = {}

function NightController.Start()
	local ambient, outdoor = Lighting.Ambient, Lighting.OutdoorAmbient
	local exposure = Lighting.ExposureCompensation
	local shown = -1
	RunService.PreRender:Connect(function()
		local dark = math.clamp((workspace.CurrentCamera.CFrame.Position.Y - BOTTOM) / (TOP - BOTTOM), 0, 1)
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
