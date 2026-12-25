--!strict
-- His call and her answer (M8-C1a step 2). Contract: docs/m8_c1a/STEP2_BRIEF_094.md section 4. Rules and layouts:
-- src/server/Duet. Parts: Workspace.M8Chapter.Duet (places/recovery/M8_C1A2_Patch.luau).
--   The call is sent from the hut by hand, or by the repeat switch while none waits. It waits, four lamps and a hiss in the
--     parlour, until a complete answer or a new expedition; nothing else ends it. The first one sets the fact `hisCall`.
--   What the Mourner makes of a call, of a wrong and of a right answer is hers (MournerService Call, Disturb, Recognise).
--   The piano has one operator with a session number. Leaving, death, distance, disconnect and a new expedition free it at
--     once; half an answer is dropped, and a key with an old number is refused. The fourth note judges and ends the session.
--   A right answer sets the fact `duet` (once in an expedition), then she comes. While she does, and only then, the
--     workroom stays shut for her hand (SiteService.Hold).
-- Remote Piano: client to server (session, key); key 0 leaves. Server to client "Open", session | "Close".
-- Replicated: attributes of the folder Duet: Waiting, Repeat, Sent and Dropped (server times), Key = "n;key;userId;dead";
-- Workspace Clues = JSON { fact = line }, only of what somebody has read. The score's text is a part of the world.
-- Studio only: BindableFunction ServerStorage.PianoTest (command, player, argument); every server check applies.
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local Clues = require(ReplicatedStorage.Shared.Config.Clues)
local Melody = require(ReplicatedStorage.Shared.Config.Melody)
local Piano = require(ReplicatedStorage.Shared.Config.Piano)
local Duet = require(script.Parent.Parent.Duet)
local RateLimit = require(script.Parent.Parent.RateLimit)
local Remote = require(script.Parent.Parent.Remote)
local RoundState = require(script.Parent.Parent.RoundState)
local Tell = require(script.Parent.Parent.Tell)
local ChapterService = require(script.Parent.ChapterService)
local InteractionService = require(script.Parent.InteractionService)
local MournerService = require(script.Parent.MournerService)
local SiteService = require(script.Parent.SiteService)

local PANEL = "Piano" -- OpenPanel value

local PianoService = {}

local site: Instance
local piano: Instance
local lamps: { BasePart } = {}
local remote: RemoteEvent
local limit = RateLimit.new(Piano.TriggerRate.Burst, Piano.TriggerRate.PerSecond)

local layout: Duet.Layout = Duet.Deal(0)
local waiting = false
local repeating = false
local nextRepeat = 0 -- os.clock()
local operator: Player? = nil
local session = 0
local answer: { number } = {}
local played = 0

local function publish()
	site:SetAttribute("Waiting", waiting)
	site:SetAttribute("Repeat", repeating)
	for _, lamp in lamps do
		lamp.Material = if waiting then Enum.Material.Neon else Enum.Material.SmoothPlastic
		lamp.Color = Color3.fromHex(if waiting then "e8a64a" else "2b3238")
	end
	local glow = (site :: any).Receiver.Glow :: PointLight
	glow.Enabled = waiting
	local switch = (site :: any).Repeat :: BasePart
	switch.Material = if repeating then Enum.Material.Neon else Enum.Material.Metal
	switch:FindFirstChildWhichIsA("ProximityPrompt", true).ActionText = if repeating then "Switch off" else "Switch on"
end

local function writeScore()
	local words = {}
	for _, note in Duet.Score(layout) do
		table.insert(words, if note then tostring(note) else Clues.Blot)
	end
	(site :: any).Score.SurfaceGui.TextLabel.Text = `{Clues.Score}\n{table.concat(words, "  ")}`
end

-- What the team has read, and nothing else.
local function tellClues()
	local lines: { [string]: string } = {}
	for place, at in layout.clues do
		if ChapterService.Has(place) then
			lines[place] = string.format(Clues.Note, Clues.Order[at], Melody.Answer[at])
		end
	end
	if ChapterService.Has("hisCall") then
		lines.hisCall = string.format(Clues.Call, table.concat(Melody.Call, " "))
	end
	workspace:SetAttribute("Clues", HttpService:JSONEncode(lines))
end

-- Whoever sits at the piano gets up, on their screen too. Their half answer is gone.
local function release()
	local player = operator
	operator = nil
	table.clear(answer)
	if not player then
		return
	end
	if player:GetAttribute("OpenPanel") == PANEL then
		player:SetAttribute("OpenPanel", nil)
	end
	if player.Parent == Players then
		remote:FireClient(player, "Close")
	end
end

local function atPiano(player: Player): (boolean, string?)
	return InteractionService.CanReach(player, piano, Piano.Slack)
end

local function send(byHand: boolean)
	waiting = true
	nextRepeat = os.clock() + Piano.RepeatTime
	site:SetAttribute("Sent", workspace:GetServerTimeNow())
	publish()
	MournerService.Call(layout, byHand)
end

local function endCall()
	waiting = false
	nextRepeat = os.clock() + Piano.RepeatTime
	publish()
end

-- The fourth note.
local function judge(player: Player, keys: { number })
	if ChapterService.Has("duet") then
		return -- played for its own sake
	elseif not waiting then
		Tell(player, "nocall")
		return
	end
	local refusal = ChapterService.Refusal("duet")
	if refusal then
		Tell(player, refusal) -- without the hammers nobody can have played it; the call goes on waiting
		return
	elseif not Duet.Right(keys) then
		endCall()
		site:SetAttribute("Dropped", workspace:GetServerTimeNow())
		print("[Piano] wrong answer")
		MournerService.Disturb()
		return
	end
	SiteService.Hold(true) -- before the fact opens the door
	refusal = ChapterService.Complete("duet", player)
	if refusal then
		SiteService.Hold(false)
		Tell(player, refusal)
		return
	end
	endCall()
	repeating = false
	publish()
	if not MournerService.Recognise(layout) then
		SiteService.Hold(false) -- without her nothing is held
	end
end

local function key(player: Player, given: number, which: number): string?
	if player ~= operator or given ~= session then
		return "nosession"
	end
	local ok, why = atPiano(player)
	if not ok or which == 0 then
		release()
		return why
	end
	played += 1
	local dead = table.find(Melody.Dead, which) ~= nil and not ChapterService.Has("hammers")
	site:SetAttribute("Key", `{played};{which};{player.UserId};{if dead then 1 else 0}`)
	table.insert(answer, which)
	if #answer == #Melody.Answer then
		local keys = table.clone(answer)
		release()
		judge(player, keys)
	end
	return nil
end

-- Prompts ---------------------------------------------------------------------------------------------------------------

local function pullPiano(player: Player): string?
	local ok, why = atPiano(player)
	if not ok then
		return why
	end
	if operator and not atPiano(operator) then
		release()
	end
	if operator then
		if operator ~= player then
			Tell(player, "piano")
		end
		return "occupied"
	elseif player:GetAttribute("OpenPanel") ~= nil then
		return "panel"
	end
	operator = player
	session += 1
	player:SetAttribute("OpenPanel", PANEL)
	remote:FireClient(player, "Open", session)
	return nil
end

local function pullSend(player: Player): string?
	local ok, why = InteractionService.CanReach(player, (site :: any).hisCall, Piano.Slack)
	if not ok then
		return why
	end
	local refusal = ChapterService.Complete("hisCall", player)
	if refusal and refusal ~= "done" then
		Tell(player, refusal)
		return refusal
	end
	send(true)
	return nil
end

local function pullRepeat(player: Player): string?
	local ok, why = InteractionService.CanReach(player, (site :: any).Repeat, Piano.Slack)
	if not ok then
		return why
	elseif not ChapterService.Has("hisCall") then
		local refusal = ChapterService.Refusal("hisCall") or "needs hisCall"
		Tell(player, refusal)
		return refusal
	end
	repeating = not repeating
	publish()
	return nil
end

local pulls: { [string]: (Player) -> string? } = { Piano = pullPiano, hisCall = pullSend, Repeat = pullRepeat }

local function pull(name: string, player: Player): string?
	if not limit:Allow(player) then
		return "rate"
	elseif name ~= "Piano" and ChapterService.Has("duet") then
		return "done" -- he is answered: nobody calls her back to the window
	end
	return pulls[name](player)
end

-- RoundService, a new expedition. Never yields.
function PianoService.Reset(seed: number)
	release()
	layout = Duet.Deal(seed)
	waiting, repeating, nextRepeat = false, false, 0
	site:SetAttribute("Sent", nil)
	site:SetAttribute("Dropped", nil)
	site:SetAttribute("Key", nil)
	publish()
	writeScore()
	tellClues()
	print(`[Piano] seed {seed}`)
end

local function test(command: string?, player: Player?, argument: any): any
	local result: string? = nil
	if command == "Play" and player then -- the keys, one after another, through the same handler
		result = pull("Piano", player)
		for _, which in if result then {} else argument do
			result = key(player, session, which) or result
		end
	elseif command == "Second" and player then -- a right answer by somebody else than this player, who may be in a closet
		judge(player, table.clone(Melody.Answer))
	elseif command == "Key" and player then -- { session, key }
		result = key(player, argument[1], argument[2])
	elseif command and pulls[command] and player then
		result = pull(command, player)
	end
	return {
		Result = result,
		Answer = Melody.Answer,
		Layout = layout,
		Waiting = waiting,
		Repeating = repeating,
		Operator = operator and operator.Name,
		Session = session,
		Held = SiteService.Held(),
		Notes = #answer,
	}
end

function PianoService.Init()
	site = workspace:WaitForChild("M8Chapter"):WaitForChild("Duet", 10) :: Instance
	assert(site, "PianoService: run places/recovery/M8_C1A2_Patch.luau")
	piano = site:WaitForChild("Piano")
	for i = 1, #Melody.Answer do
		table.insert(lamps, (site :: any).Receiver[`Lamp{i}`])
	end
	for name in pulls do
		local prompt = site:WaitForChild(name):FindFirstChildWhichIsA("ProximityPrompt", true) :: ProximityPrompt
		prompt.Triggered:Connect(function(player: Player)
			pull(name, player)
		end)
	end
	local function isWhole(least: number, most: number): (any) -> boolean
		return function(value: any): boolean
			return type(value) == "number" and value % 1 == 0 and value >= least and value <= most
		end
	end
	remote = Remote.Listen("Piano", Piano.KeyRate, { isWhole(1, 2 ^ 31), isWhole(0, Melody.Keys) }, key)
	MournerService.RepeatOff = function()
		repeating = false
		publish()
	end
	ChapterService.OnChanged(function()
		tellClues()
		for _, name in { "hisCall", "Repeat" } do -- there is nobody left to call
			local prompt = site:FindFirstChild(name):FindFirstChildWhichIsA("ProximityPrompt", true) :: ProximityPrompt
			prompt.Enabled = not ChapterService.Has("duet")
		end
	end)
	Players.PlayerRemoving:Connect(function(player: Player)
		if operator == player then
			release()
		end
		limit:Forget(player)
	end)
	if RunService:IsStudio() then
		local hook = Instance.new("BindableFunction")
		hook.Name = "PianoTest"
		hook.OnInvoke = test
		hook.Parent = ServerStorage
	end
end

function PianoService.Start()
	while true do
		task.wait(Piano.Check)
		if operator and not atPiano(operator) then
			release()
		end
		if repeating and not waiting and os.clock() >= nextRepeat and RoundState.Active() then
			if ChapterService.Has("hisCall") and not ChapterService.Has("duet") then
				send(false)
			end
		end
	end
end

return PianoService
