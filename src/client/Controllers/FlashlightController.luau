--!strict
-- Draws every character's flashlight from its server-set "Flashlight" attribute.
-- Own light: a local part that follows the camera. Toggle predicts locally for responsiveness, only while the own
-- character is alive (dead or characterless: no request, no prediction); the attribute wins once the server answers
-- (or after PredictionTimeout if it rejected the request). Losing the character drops any prediction. Without a
-- flashlight, or with no battery left (EquipmentService's Player attributes), it says so and asks for nothing.
-- Teammates' lights: a local SpotLight on their Head. F / touch button sends SetFlashlight to the server.
local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Flashlight = require(ReplicatedStorage.Shared.Config.Flashlight)
local Notice = require(script.Parent.Parent:WaitForChild("Notice"))
local TouchButton = require(script.Parent.Parent:WaitForChild("TouchButton"))

local LIGHT_NAME = "UnsealedFlashlight"

local player = Players.LocalPlayer

local FlashlightController = {}

local remote: RemoteEvent
local ownLight: SpotLight
local rig: Part
local predicted: boolean? = nil
local predictedUntil = 0
-- Connections on a teammate's character, held until it leaves the workspace. A character the server destroys only
-- loses its parent here, so connections left in place keep it (and their closures) alive on this client.
local owned: { [Model]: { RBXScriptConnection } } = {}

local function makeLight(parent: Instance, shadows: boolean): SpotLight
	local light = Instance.new("SpotLight")
	light.Name = LIGHT_NAME
	light.Brightness = Flashlight.Brightness
	light.Range = Flashlight.Range
	light.Angle = Flashlight.Angle
	light.Color = Flashlight.Color
	light.Shadows = shadows
	light.Face = Enum.NormalId.Front
	light.Enabled = false
	light.Parent = parent
	return light
end

local function serverState(): boolean
	local character = player.Character
	return character ~= nil and character:GetAttribute("Flashlight") == true
end

local function alive(): boolean
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	return humanoid ~= nil and humanoid.Health > 0
end

-- Why the light cannot be switched on; nil: it can (an empty battery is replaced by a spare).
local function dark(): string?
	if player:GetAttribute("Light") ~= true then
		return "YOU HAVE NO FLASHLIGHT"
	elseif player:GetAttribute("Charge") == 0 and player:GetAttribute("Spares") == 0 then
		return "BATTERY DEAD, NO SPARES LEFT"
	end
	return nil
end

local function onToggle(_: string, state: Enum.UserInputState): Enum.ContextActionResult
	if state == Enum.UserInputState.Begin and alive() then
		local want = not ownLight.Enabled
		local why = if want then dark() else nil
		if why then
			Notice(why, true)
			return Enum.ContextActionResult.Sink
		end
		predicted, predictedUntil = want, os.clock() + Flashlight.PredictionTimeout
		remote:FireServer(want)
	end
	return Enum.ContextActionResult.Sink
end

local function step()
	local camera = workspace.CurrentCamera
	if rig.Parent ~= camera then
		rig.Parent = camera
	end
	rig.CFrame = camera.CFrame * Flashlight.LocalOffset
	local actual = serverState()
	if predicted ~= nil and (predicted == actual or os.clock() > predictedUntil or not alive()) then
		predicted = nil
	end
	local on = if predicted ~= nil then predicted else actual
	if ownLight.Enabled ~= on then
		ownLight.Enabled = on
	end
end

-- Releases a teammate character's connections. Safe to call more than once.
local function release(character: Model)
	local connections = owned[character]
	if connections then
		owned[character] = nil
		for _, connection in connections do
			connection:Disconnect()
		end
	end
end

-- Teammates: keep a head light in step with the character's attribute.
local function watchCharacter(character: Model)
	release(character) -- watching again never doubles the listeners
	local function refresh()
		local head = character:FindFirstChild("Head")
		if not head or not head:IsA("BasePart") then
			return
		end
		local attachment = head:FindFirstChild(LIGHT_NAME)
		if not attachment then
			local created = Instance.new("Attachment")
			created.Name = LIGHT_NAME
			created.CFrame = Flashlight.RemoteOffset
			makeLight(created, Flashlight.RemoteShadows)
			created.Parent = head
			attachment = created
		end
		local light = (attachment :: Instance):FindFirstChildOfClass("SpotLight")
		if light then
			light.Enabled = character:GetAttribute("Flashlight") == true
		end
	end
	owned[character] = {
		character:GetAttributeChangedSignal("Flashlight"):Connect(refresh),
		character.ChildAdded:Connect(function(child: Instance)
			if child.Name == "Head" then
				refresh()
			end
		end),
		character.AncestryChanged:Connect(function()
			if not character:IsDescendantOf(workspace) then
				release(character) -- respawned, removed, departed or streamed out
			end
		end),
	}
	refresh()
end

local function watchPlayer(other: Player)
	if other == player then
		return
	end
	other.CharacterAdded:Connect(watchCharacter)
	if other.Character then
		watchCharacter(other.Character)
	end
end

function FlashlightController.Init()
	rig = Instance.new("Part")
	rig.Name = "FlashlightRig"
	rig.Anchored = true
	rig.CanCollide = false
	rig.CanQuery = false
	rig.CanTouch = false
	rig.CastShadow = false
	rig.Transparency = 1
	rig.Size = Vector3.new(0.2, 0.2, 0.2)
	ownLight = makeLight(rig, Flashlight.LocalShadows)

	player.CharacterAdded:Connect(function()
		predicted = nil
	end)
	player.CharacterRemoving:Connect(function()
		predicted = nil
	end)
	Players.PlayerAdded:Connect(watchPlayer)
end

function FlashlightController.Start()
	remote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("SetFlashlight") :: RemoteEvent
	for _, other in Players:GetPlayers() do
		watchPlayer(other)
	end
	RunService.RenderStepped:Connect(step)
	ContextActionService:BindAction("UnsealedFlashlight", onToggle, true, Enum.KeyCode.F)
	TouchButton("UnsealedFlashlight", "LIGHT", Vector2.new(0.1, -1.1))
end

return FlashlightController
