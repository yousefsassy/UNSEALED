--!strict
-- Local movement feel. Sprint: hold Left Shift (touch: toggle button that turns off when movement stops).
-- Crouch: C toggles (touch: button). Speed and first-person camera height ease between stances.
-- The wanted stance is sent to the server (SetStance), which validates it, sets WalkSpeed and owns noise.
-- Everything resets on respawn. Studio only: a corner readout shows Stance and the server-derived noise.
local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Movement = require(ReplicatedStorage.Shared.Config.Movement)
local TouchButton = require(script.Parent.Parent:WaitForChild("TouchButton"))

local SPEEDS: { [string]: number } = {
	Walk = Movement.WalkSpeed,
	Crouch = Movement.CrouchSpeed,
	Sprint = Movement.SprintSpeed,
}
local STOPPED = 0.1 -- MoveDirection magnitude below which a touch sprint toggle turns off

local player = Players.LocalPlayer

local CharacterController = {}

local humanoid: Humanoid? = nil
local crouching = false
local sprinting = false
local sprintToggled = false -- sprint came from the touch toggle, not a held key
local sent = "Walk" -- last stance the server accepted or was sent
local lastSend = -math.huge
local remote: RemoteEvent
local debugLabel: TextLabel? = nil

local function wantedStance(): string
	if sprinting then
		return "Sprint"
	elseif crouching then
		return "Crouch"
	end
	return "Walk"
end

local function onSprint(_: string, state: Enum.UserInputState, input: InputObject): Enum.ContextActionResult
	if input.UserInputType == Enum.UserInputType.Touch then
		if state == Enum.UserInputState.Begin then
			sprinting = not sprinting
			sprintToggled = sprinting
		end
	elseif state == Enum.UserInputState.Begin then
		sprinting, sprintToggled = true, false
	elseif state == Enum.UserInputState.End or state == Enum.UserInputState.Cancel then
		sprinting = false
	end
	if sprinting then
		crouching = false
	end
	return Enum.ContextActionResult.Sink
end

local function onCrouch(_: string, state: Enum.UserInputState): Enum.ContextActionResult
	if state == Enum.UserInputState.Begin then
		crouching = not crouching
		if crouching then
			sprinting = false
		end
	end
	return Enum.ContextActionResult.Sink
end

-- The player wants to go fast now; in a closet too (HidingController).
function CharacterController.Sprinting(): boolean
	return sprinting
end

local function onCharacter(character: Model)
	crouching, sprinting, sprintToggled = false, false, false
	sent = "Walk" -- the server resets every new character to Walk
	local found = character:WaitForChild("Humanoid", 10)
	humanoid = if found and found:IsA("Humanoid") then found else nil
end

local function makeDebugLabel(): TextLabel
	local gui = Instance.new("ScreenGui")
	gui.Name = "NoiseDebug"
	gui.ResetOnSpawn = false
	local label = Instance.new("TextLabel")
	label.AnchorPoint = Vector2.new(0, 1)
	label.Position = UDim2.new(0, 8, 1, -8)
	label.Size = UDim2.fromOffset(320, 18)
	label.BackgroundTransparency = 1
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.FontFace = Font.fromEnum(Enum.Font.RobotoMono)
	label.TextSize = 13
	label.TextColor3 = Color3.fromRGB(91, 227, 107)
	label.Parent = gui
	gui.Parent = player:WaitForChild("PlayerGui")
	return label
end

local function step(dt: number)
	local current = humanoid
	if not current or current.Health <= 0 then
		return
	end
	if sprintToggled and current.MoveDirection.Magnitude < STOPPED then
		sprinting, sprintToggled = false, false
	end

	local stance = wantedStance()
	local now = os.clock()
	if stance ~= sent and now - lastSend >= Movement.StanceSendInterval then
		sent, lastSend = stance, now
		remote:FireServer(stance)
	end

	local alpha = 1 - math.exp(-Movement.TransitionRate * dt)
	current.WalkSpeed += (SPEEDS[stance] - current.WalkSpeed) * alpha
	local cameraY = if stance == "Crouch" then Movement.CrouchCameraOffset else 0
	current.CameraOffset = current.CameraOffset:Lerp(Vector3.new(0, cameraY, 0), alpha)

	if debugLabel then
		local character = player.Character
		if character then
			debugLabel.Text =
				`STANCE {character:GetAttribute("Stance")}  NOISE {character:GetAttribute("NoiseTier")}  {character:GetAttribute(
					"NoiseSpeed"
				)} st/s`
		end
	end
end

function CharacterController.Init()
	ContextActionService:BindActionAtPriority(
		"UnsealedSprint",
		onSprint,
		true,
		Enum.ContextActionPriority.High.Value,
		Enum.KeyCode.LeftShift
	)
	-- Touch buttons arc above-left of the jump button (slots in jump-button widths, see TouchButton).
	TouchButton("UnsealedSprint", "RUN", Vector2.new(-1.05, 0.1))
	ContextActionService:BindActionAtPriority(
		"UnsealedCrouch",
		onCrouch,
		true,
		Enum.ContextActionPriority.High.Value,
		Enum.KeyCode.C
	)
	TouchButton("UnsealedCrouch", "DUCK", Vector2.new(-0.85, -0.95))

	player.CharacterAdded:Connect(onCharacter)
end

function CharacterController.Start()
	remote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("SetStance") :: RemoteEvent
	if RunService:IsStudio() then
		debugLabel = makeDebugLabel()
	end
	RunService.RenderStepped:Connect(step)
	if player.Character then
		onCharacter(player.Character)
	end
end

return CharacterController
