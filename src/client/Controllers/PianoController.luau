--!strict
-- The piano's keys on this screen, and what anybody hears of his call and her answer (M8-C1a step 2). Rules: the server's
-- PianoService.
--   The eight keys lie along the bottom edge: 1 to 8, or a tap. Nobody is seated and the view stays free, so the player
--   decides whether to watch the keys, the garden or her. Any movement key, E, or walking away closes them in the same
--   frame, without waiting for the server, which is told and drops the half answer. The fourth note closes them too.
--   A key sounds here at once; the others hear it from the attribute Key of M8Chapter.Duet. Sounds: Config/DuetAudio.
-- Studio only: BindableFunction ReplicatedStorage.PianoInspect.
local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local AudioBus = require(script.Parent.Parent:WaitForChild("AudioBus"))
local ChapterState = require(script.Parent.Parent:WaitForChild("ChapterState"))
local Notice = require(script.Parent.Parent:WaitForChild("Notice"))
local Takes = require(script.Parent.Parent:WaitForChild("Takes"))
local Audio = require(ReplicatedStorage.Shared.Config.DuetAudio) :: any
local Melody = require(ReplicatedStorage.Shared.Config.Melody)
local Zones = require(ReplicatedStorage.Shared.Zones)

local SHADOW, SHEET = Color3.fromHex("07090B"), Color3.fromHex("0D1114")
local STENCIL, AMBER = Color3.fromHex("B8C0C6"), Color3.fromHex("E8A64A")
local MONO_BOLD = Font.new("rbxasset://fonts/families/RobotoMono.json", Enum.FontWeight.Bold)
local KEY, GAP = 56, 8 -- px
local LAST_SHOWN = 0.5 -- seconds the finished answer stays to be read
local FAR, LINE = { Min = 8, Max = 90 }, { Min = 4, Max = 45 } -- studs

local DIGITS = {
	Enum.KeyCode.One,
	Enum.KeyCode.Two,
	Enum.KeyCode.Three,
	Enum.KeyCode.Four,
	Enum.KeyCode.Five,
	Enum.KeyCode.Six,
	Enum.KeyCode.Seven,
	Enum.KeyCode.Eight,
}
local LEAVE = {
	[Enum.KeyCode.W] = true,
	[Enum.KeyCode.A] = true,
	[Enum.KeyCode.S] = true,
	[Enum.KeyCode.D] = true,
	[Enum.KeyCode.Up] = true,
	[Enum.KeyCode.Down] = true,
	[Enum.KeyCode.Left] = true,
	[Enum.KeyCode.Right] = true,
	[Enum.KeyCode.Space] = true,
	[Enum.KeyCode.E] = true,
	[Enum.KeyCode.ButtonB] = true,
}

local player = Players.LocalPlayer

local PianoController = {}

local site: Instance
local piano: BasePart
local receiver: BasePart
local prompt: ProximityPrompt
local remote: RemoteEvent
local gui: ScreenGui
local hint: TextLabel
local keys: { TextButton } = {}
local slots: { TextLabel } = {}
local session: number? = nil
local notes: { number } = {}
local hiss: Sound? = nil

local function above(): boolean
	return not Zones.Underground(workspace.CurrentCamera.CFrame.Position)
end

local function tone(at: BasePart, key: number, octave: number, loud: number)
	if above() then
		local take = Audio.Piano[1]
		local pitch = Melody.Hz * octave * 2 ^ (Melody.Semitones[key] / 12) / take.Hz
		Takes.Play(at, take, pitch, loud, FAR, AudioBus.Gameplay)
	end
end

local function strike(key: number, dead: boolean)
	if not dead then
		tone(piano, key, 1, 1)
	elseif above() then
		Takes.Play(piano, Audio.DeadKey[1], 1, 1, LINE, AudioBus.Gameplay)
	end
end

local press: (number) -> ()

local function onKey(_: string, state: Enum.UserInputState, input: InputObject): Enum.ContextActionResult
	local key = table.find(DIGITS, input.KeyCode)
	if key and state == Enum.UserInputState.Begin then
		press(key)
	end
	return Enum.ContextActionResult.Sink
end

-- told: the server knows already, or closed them itself.
local function leave(told: boolean)
	local mine = session
	if not mine then
		return
	end
	session = nil
	gui.Enabled = false
	ContextActionService:UnbindAction("UnsealedPiano")
	if not told then
		remote:FireServer(mine, 0)
	end
	task.delay(0.3, function() -- the E that left must not sit down again
		prompt.Enabled = session == nil
	end)
end

function press(key: number)
	local mine = session
	if not mine then
		return
	end
	table.insert(notes, key)
	slots[#notes].Text = tostring(key)
	local button = keys[key]
	button.BackgroundColor3 = AMBER
	task.delay(0.15, function()
		button.BackgroundColor3 = SHEET
	end)
	strike(key, table.find(Melody.Dead, key) ~= nil and not ChapterState().facts.hammers)
	remote:FireServer(mine, key)
	if #notes == #slots then
		leave(true)
		gui.Enabled = true
		task.delay(LAST_SHOWN, function()
			gui.Enabled = session ~= nil
		end)
	end
end

local function open(new: number)
	session = new
	table.clear(notes)
	for _, slot in slots do
		slot.Text = ""
	end
	prompt.Enabled = false
	hint.Text = if UserInputService.PreferredInput == Enum.PreferredInput.Touch
		then "WALK TO LEAVE"
		else `1 TO {Melody.Keys} PLAY   E OR WALK: LEAVE`
	gui.Enabled = true
	ContextActionService:BindActionAtPriority(
		"UnsealedPiano",
		onKey,
		false,
		Enum.ContextActionPriority.High.Value,
		table.unpack(DIGITS)
	)
end

local function label(class: string, name: string, parent: Instance, size: UDim2, position: UDim2): any
	local new = Instance.new(class) :: any
	new.Name = name
	new.Size, new.Position = size, position
	new.BackgroundColor3, new.BorderSizePixel = SHEET, 0
	new.FontFace, new.TextSize, new.TextColor3, new.Text = MONO_BOLD, 22, STENCIL, ""
	new.Parent = parent
	return new
end

local function build()
	gui = Instance.new("ScreenGui")
	gui.Name = "PianoUI"
	gui.ResetOnSpawn = false
	gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
	gui.DisplayOrder = 4 -- as the journal: under the cues and the round's blackouts
	gui.Enabled = false
	local width = Melody.Keys * KEY + (Melody.Keys - 1) * GAP
	local frame = Instance.new("Frame")
	frame.Name = "Keys"
	frame.AnchorPoint = Vector2.new(0.5, 1)
	frame.Position = UDim2.new(0.5, 0, 1, -12)
	frame.Size = UDim2.fromOffset(width, KEY + GAP + 32)
	frame.BackgroundTransparency = 1
	frame.Parent = gui
	for i = 1, #Melody.Answer do
		local slot = label("TextLabel", `Note{i}`, frame, UDim2.fromOffset(40, 32), UDim2.fromOffset((i - 1) * 48, 0))
		slot.BackgroundColor3, slot.BackgroundTransparency, slot.TextColor3 = SHADOW, 0.3, AMBER
		slots[i] = slot
	end
	local at = #Melody.Answer * 48 + GAP
	hint = label("TextLabel", "Hint", frame, UDim2.new(1, -at, 0, 32), UDim2.fromOffset(at, 0))
	hint.BackgroundColor3, hint.BackgroundTransparency, hint.TextSize = SHADOW, 0.3, 14
	for i = 1, Melody.Keys do
		local size, position = UDim2.fromOffset(KEY, KEY), UDim2.fromOffset((i - 1) * (KEY + GAP), 32 + GAP)
		local button = label("TextButton", `Key{i}`, frame, size, position)
		button.Text, button.AutoButtonColor = tostring(i), false
		button.Activated:Connect(function()
			press(i)
		end)
		keys[i] = button
	end
	gui.Parent = player:WaitForChild("PlayerGui")
end

-- The line: a hiss while a call waits, his four notes when one is sent, the relay when it is lost.
local function line()
	local waits = site:GetAttribute("Waiting") == true
	if waits and not hiss then
		hiss = Takes.Play(receiver, Audio.Hiss[1], 1, 1, LINE, AudioBus.Gameplay, true)
		Notice("HIS CALL WAITS FOR AN ANSWER IN THE PARLOUR")
	elseif not waits and hiss then
		Takes.Stop(hiss, 0.05)
		hiss = nil
	end
end

function PianoController.Start()
	site = workspace:WaitForChild("M8Chapter"):WaitForChild("Duet")
	piano, receiver = site:WaitForChild("Piano") :: BasePart, site:WaitForChild("Receiver") :: BasePart
	prompt = piano:FindFirstChildWhichIsA("ProximityPrompt", true) :: ProximityPrompt
	remote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Piano") :: RemoteEvent
	build()
	remote.OnClientEvent:Connect(function(what: string, id: number?)
		if what == "Open" and id then
			open(id)
		else
			leave(true)
		end
	end)
	UserInputService.InputBegan:Connect(function(input: InputObject)
		if LEAVE[input.KeyCode] and not UserInputService:GetFocusedTextBox() then
			leave(false)
		end
	end)
	RunService.PreRender:Connect(function()
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if session and (not humanoid or humanoid.Health <= 0 or humanoid.MoveDirection.Magnitude > 0.1) then
			leave(false)
		end
	end)

	site:GetAttributeChangedSignal("Waiting"):Connect(line)
	line()
	site:GetAttributeChangedSignal("Key"):Connect(function()
		local value = site:GetAttribute("Key")
		local fields = if type(value) == "string" then string.split(value, ";") else {}
		if fields[2] and fields[3] ~= tostring(player.UserId) then
			strike(tonumber(fields[2]) :: number, fields[4] == "1")
		end
	end)
	site:GetAttributeChangedSignal("Sent"):Connect(function()
		if site:GetAttribute("Sent") == nil then
			return
		end
		local sender = site:FindFirstChild("hisCall") :: BasePart
		for _, key in Melody.Call do
			tone(sender, key, 2, 0.4)
			tone(receiver, key, 2, 0.4)
			task.wait(Melody.NoteTime / 2)
		end
	end)
	site:GetAttributeChangedSignal("Dropped"):Connect(function()
		if site:GetAttribute("Dropped") ~= nil then
			if above() then
				Takes.Play(receiver, Audio.Relay[1], 1, 1, FAR, AudioBus.Gameplay)
			end
			Notice("WRONG ANSWER. THE LINE WENT DEAD", true)
		end
	end)

	if RunService:IsStudio() then
		local hook = Instance.new("BindableFunction")
		hook.Name = "PianoInspect"
		hook.OnInvoke = function(command: string?, key: number?): any
			if command == "Press" and key then
				press(key)
			end
			return { session = session, notes = #notes, open = gui.Enabled, hiss = hiss ~= nil }
		end
		hook.Parent = ReplicatedStorage
	end
end

return PianoController
