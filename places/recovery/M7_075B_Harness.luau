-- #075B test-only capture harness (Play, Client). Pairs with M7_074_grab.ps1 (same wall-clock schedule).
local Flashlight = require(game.ReplicatedStorage.Shared.Config.Flashlight)
local Mock = require(game.ReplicatedStorage.M075B_Mockup)
local RunService = game:GetService("RunService")
local player = game:GetService("Players").LocalPlayer
local H = { cf = nil }
local V = Vector3.new
H.views = {
	MC_01 = { V(0, -95.4, -17.5), V(0, -95, -80) },
	MC_junction = { V(6, -95.4, -70.5), V(-10, -95, -92) },
	ST_A = { V(-58.2, -95.4, -111.5), V(-54.5, -95.85, -120.8) },
	ST_bend = { V(-57, -95.4, -114), V(-55, -95.5, -142) },
	ST_B = { V(-24, -95.4, -142), V(-58, -95.5, -140) },
	MC_back = { V(1.5, -95.4, -70), V(0, -94.5, -10) },
	MC_bay3 = { V(-3.5, -95.4, -33.5), V(5.5, -95.2, -40) },
	MC_hub = { V(11, -95.4, -84.5), V(-20, -92.5, -81) },
	ST_station = { V(-55.2, -95.4, -134), V(-58, -93.3, -146) },
	ST_door = { V(-57, -95.4, -99), V(-57, -94.8, -125) },
	MC_spec = { V(1.5, -91.2, -50), V(-0.5, -96.5, -40) },
	ST_spec = { V(-56.5, -91.6, -127), V(-57.2, -96.5, -137) },
}
RunService:BindToRenderStep("H075B", Enum.RenderPriority.Last.Value, function()
	if not H.cf then return end
	local cam = workspace.CurrentCamera
	cam.CameraType, cam.FieldOfView, cam.CFrame, cam.Focus = Enum.CameraType.Scriptable, 70, H.cf, H.cf
	local rig = cam:FindFirstChild("FlashlightRig")
	if rig then rig.CFrame = H.cf * Flashlight.LocalOffset end
	if player.Character then
		for _, d in player.Character:GetDescendants() do
			if d:IsA("BasePart") then d.LocalTransparencyModifier, d.CastShadow = 1, false end
		end
	end
end)
local cur
function H.apply(view, level, flash, variant)
	if cur ~= variant then
		Mock.revert()
		if variant ~= "base" then Mock.build() end
		if variant == "mockL" then Mock.lights() end
		cur = variant
	end
	H.cf = CFrame.lookAt(H.views[view][1], H.views[view][2])
	local q = settings().Rendering
	local want = Enum.QualityLevel[string.format("Level%02d", level)]
	if q.QualityLevel ~= want then q.QualityLevel = want end
	if player.Character then player.Character:SetAttribute("Flashlight", flash == "fl") end
end
function H.run(t0, shots, step)
	game:GetService("UserInputService").MouseIconEnabled = false
	for _, g in player.PlayerGui:GetChildren() do if g:IsA("ScreenGui") then g.Enabled = false end end
	game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.All, false)
	for i, s in shots do
		local p = string.split(s, "|")
		local w = (t0 + (i - 1) * step - DateTime.now().UnixTimestampMillis) / 1000
		if w > 0 then task.wait(w) end
		H.apply(p[1], tonumber(p[2]), p[3], p[4])
	end
end
return H
