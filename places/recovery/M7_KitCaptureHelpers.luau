--!strict
-- #069 test-only helpers (not a recovery script, not Rojo-managed). Paste into Studio MCP
-- execute_luau on the CLIENT during a Play session. Nothing here is saved to the place.
-- Why a RenderStep binding: RoundController.look() resets CameraType to Custom on every
-- refresh, so a one-off Scriptable camera gets overridden. Binding at Last priority wins.
-- Usage: _G.kitView("V3") · _G.kitView(nil, pos, target) · _G.kitMeasure("V2", 3) · _G.kitFree()
-- Measure at settings().Rendering.QualityLevel = Level08 (set it on the Client too).
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")
local SAS = game:GetService("SceneAnalysisService")
local Flashlight = require(game.ReplicatedStorage.Shared.Config.Flashlight)

local VIEWS = {
	V1b = { Vector3.new(-35, -95.4, -84), Vector3.new(-62, -95.5, -89) },
	V2 = { Vector3.new(-55, -95.4, -91), Vector3.new(-68.9, -95.5, -91) },
	V3 = { Vector3.new(-63.5, -95.4, -87), Vector3.new(-66.6, -96, -77.5) },
	V4 = { Vector3.new(-43, -94.5, -96), Vector3.new(-60, -96, -80) },
}

_G.kitCF = nil
pcall(RunService.UnbindFromRenderStep, RunService, "KitTestCam")
RunService:BindToRenderStep("KitTestCam", Enum.RenderPriority.Last.Value, function()
	if _G.kitCF then
		local cam = workspace.CurrentCamera
		cam.CameraType = Enum.CameraType.Scriptable
		cam.FieldOfView = 70
		cam.CFrame = _G.kitCF
		cam.Focus = _G.kitCF
		-- fwjelaa-ignore: findfirstchild-chain (result is nil-checked on the next line)
		local rig = cam:FindFirstChild("FlashlightRig") :: BasePart?
		if rig then
			rig.CFrame = _G.kitCF * Flashlight.LocalOffset
		end
	end
end)

_G.kitView = function(name: string?, pos: Vector3?, target: Vector3?)
	local v = name and VIEWS[name]
	_G.kitCF = CFrame.lookAt(pos or v[1], target or v[2])
end

_G.kitFree = function()
	_G.kitCF = nil
	RunService:UnbindFromRenderStep("KitTestCam")
end

_G.kitMeasure = function(name: string, seconds: number?)
	_G.kitView(name)
	task.wait(1.5)
	local ft, cpu, gpu = {}, {}, {}
	local t0 = os.clock()
	local conn = RunService.RenderStepped:Connect(function()
		table.insert(ft, Stats.FrameTime * 1000)
		table.insert(cpu, Stats.RenderCPUFrameTime * 1000)
		table.insert(gpu, Stats.RenderGPUFrameTime * 1000)
	end)
	while os.clock() - t0 < (seconds or 3) do
		task.wait()
	end
	conn:Disconnect()
	local function st(a)
		table.sort(a)
		local s = 0
		for _, x in a do
			s += x
		end
		return string.format("mean %.2f p95 %.2f max %.2f", s / #a, a[math.max(1, math.floor(#a * 0.95))], a[#a])
	end
	local tri = SAS:GetTriangleCompositionAsync() -- Play only
	local passes = {}
	for _, c in tri.Children do
		passes[c.Name] = `{c.Sizes.Triangles}/{c.Sizes.Drawcalls}`
	end
	local mem = {}
	for _, t in { "GraphicsMeshParts", "GraphicsParts", "GraphicsTexture", "GraphicsSolidModels", "GraphicsSlimModels" } do
		mem[t] = string.format("%.2f", Stats:GetMemoryUsageMbForTag((Enum.DeveloperMemoryTag :: any)[t]))
	end
	return {
		view = name,
		frames = #ft,
		frame = st(ft),
		renderCPU = st(cpu),
		renderGPU = st(gpu),
		tris = tri.Sizes.Triangles,
		draws = tri.Sizes.Drawcalls,
		passes = passes,
		mem = mem,
		totalMB = string.format("%.0f", Stats:GetTotalMemoryUsageMb()),
		viewport = tostring(workspace.CurrentCamera.ViewportSize),
		renderQ = tostring(settings().Rendering.QualityLevel),
	}
end

return "kit helpers ready"
