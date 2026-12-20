--!strict
-- #074 test-only harness (not a recovery script, not Rojo-managed). Paste into Studio MCP execute_luau on the CLIENT
-- during a Play session. Everything it changes is local to that client and lost when Play stops.
-- Pairs with M7_074_grab.ps1: both follow the same wall-clock schedule (T0 + i * STEP), so a batch needs one call each.
--   _G.H.run(T0, { "B_room|21|fl|base", ... })  views: H.views, level 1-21, "fl" or "dark", variant from H.variants
--   _G.H.measure(view, level, flash, variant, seconds)   _G.H.free()
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")
local Lighting = game:GetService("Lighting")
local Flashlight = require(game.ReplicatedStorage.Shared.Config.Flashlight)
local player = game:GetService("Players").LocalPlayer
local STEP = 2

local H: any = _G.H or {}
_G.H = H
H.views = {
	A_passage = { Vector3.new(-24, -95.4, -84.6), Vector3.new(-52, -94.2, -86) },
	B_room = { Vector3.new(-35, -95.4, -84), Vector3.new(-62, -95.5, -89) },
	C_T1 = { Vector3.new(-55.5, -95.4, -92), Vector3.new(-61, -92.6, -79) },
	D_T2 = { Vector3.new(-57.5, -95.4, -92.5), Vector3.new(-46, -92.6, -99.5) },
	E_back = { Vector3.new(-66.3, -95.4, -92), Vector3.new(-43, -93.6, -91) },
	F_valve = { Vector3.new(-25.2, -95.4, -85.6), Vector3.new(-31, -91.6, -79.6) },
	-- detail views added for #074
	G_jb2 = { Vector3.new(-55, -95.4, -91), Vector3.new(-68.9, -95.5, -91) },
	H_breaker = { Vector3.new(-63.5, -95.4, -87), Vector3.new(-66.6, -96, -77.5) },
	I_ceiling = { Vector3.new(-44, -95.4, -86), Vector3.new(-58, -86, -93) },
	-- flashlight views: 4.5 studs from a switchgear front, and the ServiceTunnel leg with the #067 no-beam defect
	J_close = { Vector3.new(-50.3, -95.4, -82.05), Vector3.new(-50.3, -96, -77.55) },
	ST_A = { Vector3.new(-58.2, -95.4, -111.5), Vector3.new(-54.5, -95.85, -120.8) },
}
H.variants = H.variants or {}

-- Remembers each property before its first change, so a variant switch always starts from the approved state.
local saved: { [Instance]: { [string]: any } } = {}
local made: { Instance } = {}
function H.set(inst: Instance, props: { [string]: any })
	local s = saved[inst] or {}
	saved[inst] = s
	for k, v in props do
		if s[k] == nil then
			s[k] = (inst :: any)[k]
		end
		(inst :: any)[k] = v
	end
end
function H.add(inst: Instance, parent: Instance)
	inst.Parent = parent
	table.insert(made, inst)
	return inst
end
function H.reset()
	for inst, props in saved do
		for k, v in props do
			(inst :: any)[k] = v
		end
	end
	table.clear(saved)
	for _, i in made do
		i:Destroy()
	end
	table.clear(made)
end
function H.light(path: string): any
	local node: any = workspace.Facility.Rooms
	for s in string.gmatch(path, "[^%.]+") do
		node = node:WaitForChild(s, 5)
	end
	return node
end
H.variants.base = function() end

H.flash = {} -- flashlight overrides, applied to the live rig light (Offset: see H.own)
H.cf = nil
pcall(RunService.UnbindFromRenderStep, RunService, "H074")
RunService:BindToRenderStep("H074", Enum.RenderPriority.Last.Value, function()
	if not H.cf then
		return
	end
	local cam = workspace.CurrentCamera
	cam.CameraType, cam.FieldOfView, cam.CFrame, cam.Focus = Enum.CameraType.Scriptable, 70, H.cf, H.cf
	local rig = cam:FindFirstChild("FlashlightRig") :: any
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

-- The controller rewrites the rig CFrame after every render step, so an offset has to live on an attachment instead.
local own: any
function H.own(): any
	local rig = workspace.CurrentCamera:FindFirstChild("FlashlightRig") :: any
	if not own and rig then
		own = rig:FindFirstChildOfClass("SpotLight")
		if own then
			own.Parent = Instance.new("Attachment", rig)
		end
	end
	return own
end

local current
function H.apply(view: string, level: number, flash: string, variant: string)
	if current ~= variant then
		H.reset()
		local ok, err = pcall(H.variants[variant])
		if not ok then
			error(`variant {variant}: {err}`)
		end
		current = variant
	end
	local v = H.views[view]
	H.cf = CFrame.lookAt(v[1], v[2])
	local q = settings().Rendering
	local want = (Enum.QualityLevel :: any)[string.format("Level%02d", level)]
	if q.QualityLevel ~= want then
		q.QualityLevel = want
	end
	if player.Character then
		player.Character:SetAttribute("Flashlight", flash == "fl")
	end
	local own = H.own()
	if own then
		own.Parent.CFrame = Flashlight.LocalOffset:Inverse() * (H.flash.Offset or Flashlight.LocalOffset)
		for _, k in { "Brightness", "Range", "Angle" } do
			own[k] = H.flash[k] or (Flashlight :: any)[k]
		end
		own.Shadows = if H.flash.Shadows ~= nil then H.flash.Shadows else Flashlight.LocalShadows
	end
end

function H.prep()
	for _, g in player.PlayerGui:GetChildren() do
		if g:IsA("ScreenGui") then
			g.Enabled = false
		end
	end
	game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.All, false)
end

function H.run(t0: number, shots: { string }, step: number?)
	local s = step or STEP
	local now = DateTime.now().UnixTimestampMillis
	assert(now < t0, `too late by {now - t0} ms`)
	H.prep()
	local lo, hi = math.huge, 0
	for i, shot in shots do
		local p = string.split(shot, "|")
		while DateTime.now().UnixTimestampMillis < t0 + (i - 1) * s * 1000 do
			task.wait()
		end
		H.apply(p[1], tonumber(p[2]) :: number, p[3], p[4])
		task.wait(0.4)
		local n, c = 0, os.clock()
		while os.clock() - c < 0.5 do
			task.wait()
			n += 1
		end
		lo, hi = math.min(lo, n * 2), math.max(hi, n * 2)
	end
	task.wait(s - 0.9)
	return `{#shots} shots, fps {lo}-{hi}`
end

-- Uncapped-cost metrics: render CPU and GPU ms per frame (frame time itself is capped at 16.67 ms).
function H.measure(view: string, level: number, flash: string, variant: string, seconds: number?)
	H.prep()
	H.apply(view, level, flash, variant)
	task.wait(1.5)
	local ft, cpu, gpu = {}, {}, {}
	local t = os.clock()
	while os.clock() - t < (seconds or 4) do
		RunService.RenderStepped:Wait()
		table.insert(ft, Stats.FrameTime * 1000)
		table.insert(cpu, Stats.RenderCPUFrameTime * 1000)
		table.insert(gpu, Stats.RenderGPUFrameTime * 1000)
	end
	local function med(a: { number }): (number, number)
		table.sort(a)
		return a[math.ceil(#a / 2)], a[math.ceil(#a * 0.95)]
	end
	local f, f95 = med(ft)
	local c, c95 = med(cpu)
	local g, g95 = med(gpu)
	return { f = f, f95 = f95, c = c, c95 = c95, g = g, g95 = g95 }
end

function H.free()
	H.reset()
	H.cf, current = nil, nil
end
return "harness ready"
