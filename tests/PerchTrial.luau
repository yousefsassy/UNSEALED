--!nocheck
-- C1a.6: five answers to somebody on a tank, a truck or a roof, to be compared by playing. Nothing of this is in the game:
-- it runs only in the play copy places/UNSEALED_M8_PERCHES.rbxl, where a Script calls it on the server and a LocalScript
-- on the client. Sheet: docs/m8_c1a/PLAYTEST_PERCHES.md. The Mourner herself is the real one throughout; the variants are
-- added around her through ServerStorage.MournerTest.
-- Decided (#091): answer 5, built into the game. This belongs to C1A7's geometry and jump; never run it on a later place.
-- shortcut: snow, shaking and captions are stand-ins without sound or art, enough to judge the idea.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local V = Vector3.new
local G = -36

local VARIANTS = {
	"1  SHE WAITS BELOW, THEN LEAVES (as it is now)",
	"2  SHE REACHES HIGHER",
	"3  THE SNOW GIVES WAY",
	"4  SHE SHAKES IT",
	"5  A LOWER JUMP: NOBODY GETS UP THERE, AND SHE REACHES A LITTLE HIGHER",
}
local WINDOWS = { "OPEN", "ONLY THE GARDEN SIDE", "SHUT" }

-- up: where you stand. foot: where variant 5 puts you instead, to try to get up. her: where she stands, in view.
local PLACES = {
	{ name = "FUEL TANK", up = V(-30, G + 7, 84), foot = V(-20, G, 90), her = V(-12, G, 84) },
	{ name = "TRUCK", up = V(28, G + 7, 70), foot = V(20, G, 80), her = V(12, G, 70) },
	{ name = "PIPE RACK", up = V(-40.5, G + 11, 100), foot = V(-34, G, 108), her = V(-26, G, 104) },
	{ name = "PORCH ROOF", up = V(-52, G + 12.3, 103), foot = V(-44, G, 112), her = V(-30, G, 116) },
	{ name = "MACHINE", up = V(63, G + 7, 78), her = V(63, G, 100) }, -- stays as low as it is: in variant 5 she reaches it
	{ name = "WINDER", up = V(0, G + 8, -4), foot = V(-13, G, -4), her = V(-14, G, 8) },
}
local PERCH = { FuelTank = true, Truck = true, PipeRack = true, Porch = true, Machine = true, Winder = true }
PERCH.Roof, PERCH.LeanTo, PERCH.FallenDish = true, true, true
local CREAK, GIVES = 1, 4 -- seconds up there until the snow stirs, and until it goes: three seconds of warning
local HOLD, THROWS = 1, 4 -- the same for her shaking it, from when she stands below
local PUSH = 30

if not RunService:IsServer() then
	local remote = ReplicatedStorage:WaitForChild("PerchTrialRemote")
	local gui = Instance.new("ScreenGui")
	gui.Name, gui.ResetOnSpawn, gui.DisplayOrder = "PerchTrialUI", false, 6
	local function label(y, size, color)
		local new = Instance.new("TextLabel")
		new.AnchorPoint, new.Position = Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, y)
		new.AutomaticSize, new.BackgroundTransparency = Enum.AutomaticSize.XY, 0.35
		new.BackgroundColor3, new.TextColor3 = Color3.new(0, 0, 0), color
		new.Font, new.TextSize = Enum.Font.GothamMedium, size
		new.Parent = gui
		return new
	end
	local head = label(44, 18, Color3.fromRGB(235, 235, 225))
	local help = label(70, 13, Color3.fromRGB(170, 170, 165))
	local event = label(108, 24, Color3.fromRGB(255, 225, 150))
	help.Text = "1-5 answer    P next place    R again here    B windows    (the trial's own words, not the game's)"
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	RunService.RenderStepped:Connect(function()
		local variant, place = workspace:GetAttribute("TrialVariant"), workspace:GetAttribute("TrialPlace")
		head.Text =
			`{VARIANTS[variant or 1]}    |    {PLACES[place or 1].name}    |    WINDOWS {WINDOWS[workspace:GetAttribute(
				"TrialWindows"
			) or 1]}`
		local text = Players.LocalPlayer:GetAttribute("TrialEvent")
		event.Visible, event.Text = text ~= nil, text or ""
	end)
	local NUMBERS = { One = 1, Two = 2, Three = 3, Four = 4, Five = 5 }
	UserInputService.InputBegan:Connect(function(input, taken)
		if taken then
			return
		end
		local number = NUMBERS[input.KeyCode.Name]
		if number then
			remote:FireServer("Variant", number)
		elseif input.KeyCode == Enum.KeyCode.P or input.KeyCode == Enum.KeyCode.R then
			remote:FireServer(if input.KeyCode == Enum.KeyCode.P then "Next" else "Again")
		elseif input.KeyCode == Enum.KeyCode.B then
			remote:FireServer("Windows")
		end
	end)
	return true
end

local ServerStorage = game:GetService("ServerStorage")
local PhysicsService = game:GetService("PhysicsService")
local blockout = workspace:WaitForChild("M8Blockout")

local remote = Instance.new("RemoteEvent")
remote.Name = "PerchTrialRemote"
remote.Parent = ReplicatedStorage
script:Clone().Parent = ReplicatedStorage -- the client's half
workspace:SetAttribute("TrialVariant", 1)
workspace:SetAttribute("TrialPlace", 1)
workspace:SetAttribute("TrialWindows", 1)

local function hook(command, arg)
	return ServerStorage:WaitForChild("MournerTest"):Invoke(command, arg)
end
local reach = require(ReplicatedStorage.Shared.Config.Mourner).StrikeVertical

-- Variant 5, the set that docs/m8_c1a/safe_spots.luau found complete: a jump of 2.5 instead of 7.2 (ledges under 6 instead
-- of 10.5), three edits that take the last steps away, she reaches 7, and nobody stands on anybody. In every other variant
-- all of it is as it was.
local JUMP, LOW = 7.2, 2.5
local step -- the low wall that is the step up to the fuel tank; there are three of that name
for _, part in blockout.Yard:GetChildren() do
	step = if part.Name == "LowWall" and part.Size.Z == 20 then part else step
end
local edits = {
	{ part = step, more = V(0, 0, -5), by = V(0, 0, 2.5) },
	{ part = blockout.Headworks.Winder, more = V(0, 3, 0), by = V(0, 1.5, 0) },
	{ part = blockout.MirrorsTerrace.FallenDish, more = V(0, 0, 0), by = V(0, -4, 0) },
}
for _, edit in edits do
	edit.size, edit.cframe = edit.part.Size, edit.part.CFrame
end
local function closed(on)
	for _, edit in edits do
		edit.part.Size = edit.size + (if on then edit.more else Vector3.zero)
		edit.part.CFrame = edit.cframe + (if on then edit.by else Vector3.zero)
	end
	PhysicsService:CollisionGroupSetCollidable("TrialPlayers", "TrialPlayers", not on)
end
PhysicsService:RegisterCollisionGroup("TrialPlayers")

-- The two parlour windows: x -57..-56, z 118..124 and z 131..132, x -84.5..-76.5; sill at 2.5.
local boards = {}
for _, at in { { V(-56.5, G + 6, 121), V(0.6, 7, 6) }, { V(-80.5, G + 6, 131.5), V(8, 7, 0.6) } } do
	local board = Instance.new("Part")
	board.Name, board.Anchored, board.Size, board.Position = "TrialBoards", true, at[2], at[1]
	board.Material, board.Color = Enum.Material.WoodPlanks, Color3.fromRGB(74, 60, 48)
	table.insert(boards, board)
end
local function windows(state)
	boards[1].Parent = if state >= 2 then workspace else nil
	boards[2].Parent = if state == 3 then workspace else nil
end

local function start(player)
	local place = PLACES[workspace:GetAttribute("TrialPlace")]
	local at = if workspace:GetAttribute("TrialVariant") == 5 and place.foot then place.foot else place.up
	local way = V(place.her.X - at.X, 0, place.her.Z - at.Z).Unit
	hook("MovePlayer", { player, CFrame.lookAlong(at + V(0, 3.4, 0), way) })
	hook("Place", { place.her, -way })
end

remote.OnServerEvent:Connect(function(player, command, number)
	if command == "Variant" and VARIANTS[number] then
		workspace:SetAttribute("TrialVariant", number)
		hook("Set", { "StrikeVertical", if number == 2 or number == 5 then 7 else reach })
		closed(number == 5)
	elseif command == "Next" then
		workspace:SetAttribute("TrialPlace", workspace:GetAttribute("TrialPlace") % #PLACES + 1)
	elseif command == "Windows" then
		local state = workspace:GetAttribute("TrialWindows") % #WINDOWS + 1
		workspace:SetAttribute("TrialWindows", state)
		windows(state)
		return
	end
	start(player)
end)

-- The part under somebody's feet, when it is a perch.
local under = RaycastParams.new()
under.FilterType = Enum.RaycastFilterType.Include
under.FilterDescendantsInstances = { blockout }
local function perch(body)
	local hit = workspace:Raycast(body.Position, V(0, -4.5, 0), under)
	return if hit and PERCH[hit.Instance.Name] then hit.Instance else nil
end

local function throw(part, way)
	part.AssemblyLinearVelocity = way * PUSH
	task.delay(1.2, function()
		part.AssemblyLinearVelocity = Vector3.zero
	end)
end

-- Off the nearest edge.
local function outward(part, position)
	local at = part.CFrame:PointToObjectSpace(position)
	local best, way = math.huge, V(1, 0, 0)
	for _, axis in { V(1, 0, 0), V(0, 1, 0), V(0, 0, 1) } do
		local world = part.CFrame:VectorToWorldSpace(axis)
		if math.abs(world.Y) < 0.7 then
			local side = if at:Dot(axis) >= 0 then 1 else -1
			local left = part.Size:Dot(axis) / 2 - math.abs(at:Dot(axis))
			if left < best then
				best, way = left, V(world.X, 0, world.Z).Unit * side
			end
		end
	end
	return way
end

return function()
	local since, shaking = {}, {}
	local home = {} -- where a shaken part belongs
	RunService.Heartbeat:Connect(function()
		for part, at in home do
			local t = os.clock() * 40
			part.CFrame = if shaking[part] then at + V(math.sin(t) * 0.18, 0, math.cos(t * 1.3) * 0.18) else at
			if not shaking[part] then
				home[part] = nil
			end
		end
	end)
	while true do
		task.wait(0.1)
		local now, variant = os.clock(), workspace:GetAttribute("TrialVariant")
		local her = hook()
		table.clear(shaking)
		for _, player in Players:GetPlayers() do
			local character = player.Character
			local body = character and character.PrimaryPart
			for _, part in if character then character:GetChildren() else {} do
				if part:IsA("BasePart") then
					part.CollisionGroup = "TrialPlayers"
				end
			end
			local humanoid = character and character:FindFirstChildOfClass("Humanoid")
			if humanoid then
				humanoid.JumpHeight = if variant == 5 then LOW else JUMP
			end
			local part = body and player:GetAttribute("Agent") == "Alive" and perch(body)
			local open = part and not workspace:Raycast(body.Position + V(0, 3, 0), V(0, 80, 0), under)
			local mine = if variant == 3 and open then "snow" elseif variant == 4 and part then "shake" else nil
			if mine == "shake" then
				local away = V(her.Position.X - body.Position.X, 0, her.Position.Z - body.Position.Z).Magnitude
				if not (her.Below and her.Target == player.Name and away < 14) then
					mine = nil
				end
			end
			local s = since[player]
			if not mine or not s or s.part ~= part or s.kind ~= mine then
				s = if mine then { part = part, kind = mine, at = now } else nil
				since[player] = s
			end
			local text = nil
			if s then
				local up = now - s.at
				if up >= (if mine == "snow" then CREAK else HOLD) then
					text = if mine == "snow" then "THE SNOW SLIPS UNDER YOU" else "SHE SHAKES IT"
					home[part] = home[part] or part.CFrame
					shaking[part] = true
				end
				if up >= (if mine == "snow" then GIVES else THROWS) then
					local way = if mine == "snow"
						then outward(part, body.Position)
						else V(her.Position.X - body.Position.X, 0, her.Position.Z - body.Position.Z).Unit
					throw(part, way)
					since[player] = nil
				end
			end
			player:SetAttribute("TrialEvent", text)
		end
	end
end
