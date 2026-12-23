-- #076A test-only capture harness (Play, Client). Pairs with M7_074_grab.ps1 (same wall-clock schedule).
-- Shots are "view|level|fl or dark|base or mock"; base/mock toggles the built mockup on this client only.
local Flashlight = require(game.ReplicatedStorage.Shared.Config.Flashlight)
local RunService = game:GetService("RunService")
local player = game:GetService("Players").LocalPlayer
local H = { cf = nil }
local V = Vector3.new
H.views = {
	-- the real spawn camera: 15 degrees down, random point on the 12 x 12 pad (measured #076A)
	FE_spawn = { V(4.89, -95.27, 11.94), V(4.89, -98.03, 1.63) },
	FE_spawn0 = { V(0, -95.27, 12), V(0, -98.03, 1.7) },
	FE_01 = { V(0, -95.4, 17), V(0, -94.6, -20) }, -- inside the cage, level view out
	FE_shaft = { V(3, -95.4, 17), V(-1, -76, 5) }, -- looking up the shaft
	FE_shaftS = { V(0, -95.4, 6), V(0.5, -72, 21) },
	FE_02 = { V(-2.5, -95.4, 9), V(-9, -95.2, 2.4) }, -- control station
	FE_03 = { V(0, -95.4, -20), V(0, -94.4, 12) }, -- the return view from the corridor
	FE_landing = { V(9, -95.4, -3), V(-9, -95, -13) },
	FE_landingE = { V(-8.5, -95.4, -3), V(9, -95.2, -12) },
	SA_01 = { V(0, -95.4, -103), V(0, -95, -150) }, -- the axis
	SA_axis = { V(0, -95.4, -124), V(0, -94.6, -160) },
	SA_booth = { V(4, -95.4, -141), V(15, -95.2, -130) },
	SA_02 = { V(11.8, -95.4, -127.2), V(16, -97, -128.2) }, -- the terminal
	SA_lockers = { V(-8, -95.4, -124), V(-17.5, -96, -130.5) },
	SA_west = { V(7, -95.4, -130), V(-18, -94.6, -141) },
	FE_return = { V(0, -95.4, -46), V(0, -94, 12) }, -- the lift as a destination
	FE_lever = { V(-5.5, -95.4, 7.5), V(-8.2, -95.4, 3) },
	SA_entry = { V(0, -95.4, -90), V(0, -93.5, -130) }, -- from the junction
	SA_vault = { V(0, -95.4, -145), V(0, -94.6, -175) }, -- must look like BEFORE
	ST_door = { V(-30, -95.4, -142), V(0, -95, -140) }, -- from the tunnel
	SA_back = { V(0, -95.4, -147), V(0, -94.5, -110) },
}
local Rooms = workspace.Facility.Rooms
local state, roots
local function show(on) -- client-side toggle
	if not state then
		state, roots = {}, {}
		for _, room in { Rooms.FreightElevator, Rooms.SecurityAntechamber } do
			for _, d in room:GetDescendants() do
				if d.Name == "Art076" then
					table.insert(roots, { d, d.Parent })
				end
				for k, v in d:GetAttributes() do
					if k:sub(1, 5) == "B076_" then
						local prop = k:sub(5 + 1)
						table.insert(state, { d, prop, v, d[prop] })
					end
				end
			end
		end
	end
	for _, s in state do
		s[1][s[2]] = if on then s[4] else s[3]
	end
	for _, r in roots do
		r[1].Parent = if on then r[2] else nil
	end
end
RunService:BindToRenderStep("H076", Enum.RenderPriority.Last.Value, function()
	if not H.cf then
		return
	end
	local cam = workspace.CurrentCamera
	cam.CameraType, cam.FieldOfView, cam.CFrame, cam.Focus = Enum.CameraType.Scriptable, 70, H.cf, H.cf
	local rig = cam:FindFirstChild("FlashlightRig")
	if rig then
		rig.CFrame = H.cf * Flashlight.LocalOffset
	end
	if player.Character then
		for _, d in player.Character:GetDescendants() do
			if d:IsA("BasePart") then
				d.LocalTransparencyModifier, d.CastShadow = 1, false
			end
		end
	end
end)
function H.apply(view, level, flash, variant)
	show(variant ~= "base")
	H.cf = CFrame.lookAt(H.views[view][1], H.views[view][2])
	local q = settings().Rendering
	local want = Enum.QualityLevel[string.format("Level%02d", level)]
	if q.QualityLevel ~= want then
		q.QualityLevel = want
	end
	if player.Character then
		player.Character:SetAttribute("Flashlight", flash == "fl")
	end
end
function H.run(t0, shots, step)
	game:GetService("UserInputService").MouseIconEnabled = false
	for _, g in player.PlayerGui:GetChildren() do
		if g:IsA("ScreenGui") then
			g.Enabled = false
		end
	end
	game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.All, false)
	for i, s in shots do
		local p = string.split(s, "|")
		local w = (t0 + (i - 1) * step - DateTime.now().UnixTimestampMillis) / 1000
		if w > 0 then
			task.wait(w)
		end
		H.apply(p[1], tonumber(p[2]), p[3], p[4])
	end
end
return H
