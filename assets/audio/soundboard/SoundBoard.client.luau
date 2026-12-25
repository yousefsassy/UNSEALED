--!strict
-- Listening file for the owner (#094, #096): every sound of the Creator Store that is a candidate, used the way the game
-- uses it. Recordings from elsewhere need an upload first and are in assets/audio/external/prepared/AUDITION.html. Not part
-- of the game. Built with:  rojo build assets/audio/soundboard -o places/UNSEALED_M8_SOUNDS.rbxl
-- Open it in Studio, press Play, click. Nothing here is saved or sent anywhere.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

local Audio = require(ReplicatedStorage:WaitForChild("DuetAudio")) :: any
local Candidates = require(ReplicatedStorage:WaitForChild("Candidates")) :: any
local Melody = require(ReplicatedStorage:WaitForChild("Melody")) :: any
local Takes = require(ReplicatedStorage:WaitForChild("Takes")) :: any

local playing = 0 -- a newer click ends the older one
local sounds: { Sound } = {}

local function silence()
	playing += 1
	for _, sound in sounds do
		if sound.Parent then
			Takes.Stop(sound, 0.1)
		end
	end
	table.clear(sounds)
end

local function start(take: any, speed: number?, loop: boolean?)
	table.insert(sounds, Takes.Play(SoundService, take, speed, 1, nil, nil, loop))
end

-- One voice, as in the game: a note ends before the next one.
local function sing(take: any, speed: number)
	local last = sounds[#sounds]
	if last and last.Parent then
		Takes.Stop(last)
	end
	start(take, speed)
end

local function pitch(take: any, key: number, octave: number): number
	return Melody.Hz * octave * 2 ^ (Melody.Semitones[key] / 12) / take.Hz
end

local function tune(notes: { number | false }, play: (number) -> ())
	local mine = playing
	for _, key in notes do
		if playing ~= mine then
			return
		elseif key then
			play(key :: number)
		end
		task.wait(Melody.NoteTime)
	end
end

local function hum(take: any)
	local mine = playing
	for i = 1, 4 do
		if playing ~= mine then
			return
		end
		local speed = 2 ^ (take.Drift[(i - 1) % #take.Drift + 1] / 12)
		start(take, speed)
		task.wait((take.To - take.From) / ((take.Speed or 1) * speed) + 0.8)
	end
end

local GROUPS: { { title: string, list: string, ways: { { label: string, run: (any) -> () } } } } = {
	{ title = "HER ORDINARY HUM (no tune, she hunts nobody)", list = "Hum", ways = { { label = "HUM", run = hum } } },
	{
		title = "HER VOICE IN THE TUNE (at the window; at recognition)",
		list = "Voice",
		ways = {
			{
				label = "TWO NOTES",
				run = function(take)
					tune({ 2, false, 7 }, function(key)
						sing(take, pitch(take, key, Melody.VoiceOctave))
					end)
				end,
			},
			{
				label = "ALL FOUR",
				run = function(take)
					tune(Melody.Answer, function(key)
						sing(take, pitch(take, key, Melody.VoiceOctave))
					end)
				end,
			},
		},
	},
	{
		title = "THE PIANO",
		list = "Piano",
		ways = {
			{
				label = "EIGHT KEYS",
				run = function(take)
					tune({ 1, 2, 3, 4, 5, 6, 7, 8 }, function(key)
						start(take, pitch(take, key, 1))
					end)
				end,
			},
			{
				label = "HER ANSWER",
				run = function(take)
					tune(Melody.Answer, function(key)
						start(take, pitch(take, key, 1))
					end)
				end,
			},
		},
	},
	{
		title = "THE LINE, WHILE A CALL WAITS",
		list = "Hiss",
		ways = { {
			label = "LOOP",
			run = function(take)
				start(take, 1, true)
			end,
		} },
	},
}
for _, group in
	{
		{ "THE RELAY DROPS (wrong answer)", "Relay" },
		{ "A KEY WITHOUT ITS HAMMER", "DeadKey" },
		{ "HER STEP INDOORS", "StepFloor" },
		{ "HER STEP ON SNOW", "StepSnow" },
		{ "FLOORBOARDS (not used yet)", "Creak" },
		{ "DOORS (not used yet)", "Door" },
		{ "KEY AND LOCK (not used yet)", "Lock" },
		{ "A WINDOW RATTLES (not used yet)", "Rattle" },
		{ "THE WINDOW BREAKS (later, S2.3)", "Glass" },
		{ "SHE BREATHES (not used yet)", "Breath" },
	}
do
	table.insert(GROUPS, { title = group[1], list = group[2], ways = { { label = "PLAY", run = start } } })
end

local gui = Instance.new("ScreenGui")
gui.Name = "SoundBoard"
gui.ResetOnSpawn = false
local frame = Instance.new("ScrollingFrame")
frame.Size = UDim2.fromScale(1, 1)
frame.BackgroundColor3 = Color3.fromHex("07090B")
frame.AutomaticCanvasSize = Enum.AutomaticSize.Y
frame.CanvasSize = UDim2.new()
frame.Parent = gui
local layout = Instance.new("UIListLayout")
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Padding = UDim.new(0, 6)
layout.Parent = frame
local padding = Instance.new("UIPadding")
padding.PaddingLeft, padding.PaddingTop = UDim.new(0, 24), UDim.new(0, 16)
padding.Parent = frame

local order = 0
local function text(parent: Instance, class: string, words: string, size: UDim2): any
	order += 1
	local new = Instance.new(class) :: any
	new.LayoutOrder = order
	new.Size = size
	new.BackgroundColor3 = Color3.fromHex("2B3238")
	new.BackgroundTransparency = if class == "TextLabel" then 1 else 0
	new.BorderSizePixel = 0
	new.FontFace = Font.fromEnum(Enum.Font.RobotoMono)
	new.TextSize = 18
	new.TextXAlignment = if class == "TextLabel" then Enum.TextXAlignment.Left else Enum.TextXAlignment.Center
	new.TextColor3 = Color3.fromHex("B8C0C6")
	new.Text = words
	new.Parent = parent
	return new
end

text(frame, "TextButton", "SILENCE", UDim2.fromOffset(180, 40)).Activated:Connect(silence)
text(
	frame,
	"TextLabel",
	"Creator Store sounds: usable without an upload. Recordings from elsewhere: page AUDITION.html, letters from P.",
	UDim2.new(1, -40, 0, 30)
)
for _, group in GROUPS do
	text(frame, "TextLabel", group.title, UDim2.new(1, -40, 0, 34)).TextColor3 = Color3.fromHex("E8A64A")
	local now = Audio[group.list] or {} -- the game plays the first of these
	local all = table.move(Candidates[group.list] or {}, 1, #(Candidates[group.list] or {}), #now + 1, table.clone(now))
	for i, take in all do
		local row = Instance.new("Frame")
		order += 1
		row.LayoutOrder = order
		row.BackgroundTransparency = 1
		row.Size = UDim2.new(1, -40, 0, 40)
		row.Parent = frame
		local across = Instance.new("UIListLayout")
		across.FillDirection = Enum.FillDirection.Horizontal
		across.SortOrder = Enum.SortOrder.LayoutOrder
		across.Padding = UDim.new(0, 8)
		across.Parent = row
		for _, way in group.ways do
			text(row, "TextButton", way.label, UDim2.fromOffset(150, 40)).Activated:Connect(function()
				silence()
				task.spawn(way.run, take)
			end)
		end
		text(
			row,
			"TextLabel",
			`{string.char(64 + i)}   {take.Name}{if take == now[1] and group.list ~= "Glass"
				then "   (in the game now)"
				else ""}`,
			UDim2.fromOffset(620, 40)
		)
	end
end
gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
