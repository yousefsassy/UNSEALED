--!strict
-- The ordinary night as a place (M8-C1a): brings ServerStorage.M8Night (places/recovery/M8_C1A_Patch.luau) into the
-- world, dims the lamps, and runs the front door. Only while the Mourner is on (Config/Mourner Enabled; Studio only: the
-- ServerStorage attribute MournerEnabled overrides it, read once at start). Off: Night() is nil and nothing is touched.
-- The door has one state. Fully shut: solid, opaque, closed to strikes. In every other state the opening is free for all
-- three, so what is seen, walked and struck through always agree. The leaves are only a picture. It is never locked.
-- C1a.5: whether a player left it open, the dining chair and the dining lamp; step 2: the hall lamp. Only the Mourner's
-- hand changes those three.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local TweenService = game:GetService("TweenService")

local Mourner = require(ReplicatedStorage.Shared.Config.Mourner)
local RateLimit = require(script.Parent.Parent.RateLimit)
local Tell = require(script.Parent.Parent.Tell)
local CharacterService = require(script.Parent.CharacterService)
local InteractionService = require(script.Parent.InteractionService)

export type Lamp = { light: Light, night: number, dining: boolean }

local HouseService = {}

local night: Folder? = nil
local lamps: { Lamp } = {}
local door: Model
local blocker: BasePart
local prompt: ProximityPrompt
local state = "Shut" -- Shut | Opening | Open | Shutting
local leftAt: number? = nil -- when a player opened it; nil once anybody works it again
local chair: Model
local chairOut: CFrame
local chairParts: { [BasePart]: CFrame } = {} -- from its seat
local turn = 0 -- the current movement of the leaves; an older one never finishes a newer one
local limit = RateLimit.new(Mourner.Door.Rate.Burst, Mourner.Door.Rate.PerSecond)

local function setState(new: string)
	state = new
	local shut = new == "Shut"
	blocker.CanCollide, blocker.CanQuery = shut, shut
	blocker.Transparency = if shut then 0 else 1
	prompt.ActionText = if shut or new == "Shutting" then "OPEN" else "SHUT"
	prompt.Enabled = shut or new == "Open"
	door:SetAttribute("State", new)
end

local function swing(open: boolean, time: number)
	for _, leaf in door:GetChildren() do
		local hinge, side = leaf:GetAttribute("Hinge"), leaf:GetAttribute("Side")
		if leaf:IsA("BasePart") and typeof(hinge) == "CFrame" and type(side) == "number" then
			local angle = if open then side * math.pi else 0
			local goal = hinge * CFrame.Angles(0, angle, 0) * CFrame.new(0, 0, -side * leaf.Size.Z / 2)
			if time > 0 then
				-- By way of the half-open leaf: a straight tween between the ends would pass through the wall. A newer tween
				-- ends an older one, so the last movement always wins, a reset's too.
				local half = hinge * CFrame.Angles(0, side * math.pi / 2, 0) * CFrame.new(0, 0, -side * leaf.Size.Z / 2)
				local info = TweenInfo.new(time / 2, Enum.EasingStyle.Linear)
				TweenService:Create(leaf, info, { CFrame = half }):Play()
				task.delay(time / 2, function()
					if (state == "Opening" or state == "Open") == open then
						TweenService:Create(leaf, info, { CFrame = goal }):Play()
					end
				end)
			else
				TweenService:Create(leaf, TweenInfo.new(0), { CFrame = goal }):Play()
			end
		end
	end
end

-- Distance from the door's line, for a point level with the opening; math.huge beside or above it.
local function offLine(position: Vector3): number
	local at = blocker.CFrame:PointToObjectSpace(position)
	local inside = math.abs(at.Z) <= blocker.Size.Z / 2 + 1 and math.abs(at.Y) <= blocker.Size.Y / 2 + 1
	return if inside then math.abs(at.X) else math.huge
end

local function inTheWay(body: Vector3?): boolean
	if body and offLine(body) < Mourner.Door.Clear then
		return true
	end
	for _, player in Players:GetPlayers() do
		local _, _, root = CharacterService.GetAlive(player)
		if root and offLine(root.Position) < Mourner.Door.Clear then
			return true
		end
	end
	return false
end

-- Opens or shuts it. body: where she stands, when she is about. Returns why not, or nil when it begins or is done.
function HouseService.Work(open: boolean, body: Vector3?): string?
	if open and (state == "Open" or state == "Opening") or not open and (state == "Shut" or state == "Shutting") then
		return nil
	elseif state == "Opening" or state == "Shutting" then
		return "busy"
	elseif not open and inTheWay(body) then
		return "inway"
	end
	turn += 1
	leftAt = nil
	local mine = turn
	setState(if open then "Opening" else "Shutting")
	swing(open, Mourner.Door.Time)
	task.delay(Mourner.Door.Time, function()
		if mine ~= turn then
			return
		elseif not open and inTheWay(HouseService.Body and HouseService.Body() or nil) then
			setState("Opening") -- somebody stepped in while it moved: it gives way
			swing(true, 0)
			setState("Open")
			return
		end
		setState(if open then "Open" else "Shut")
	end)
	return nil
end

-- Set by MournerService: where she stands, so a leaf never shuts on her either.
HouseService.Body = nil :: (() -> Vector3?)?

function HouseService.DoorState(): string
	return state
end

-- A player opened it a while ago and nobody has shut it since.
function HouseService.LeftOpen(): boolean
	return state == "Open" and leftAt ~= nil and os.clock() - leftAt >= Mourner.Notices.LeftFor
end

local function moveChair(goal: CFrame, time: number)
	local info = TweenInfo.new(time, Enum.EasingStyle.Quad)
	for piece, offset in chairParts do
		TweenService:Create(piece, info, { CFrame = goal * offset }):Play()
	end
end

function HouseService.TidyChair()
	moveChair(chair:GetAttribute("Tidy") :: CFrame, 0.6)
end

function HouseService.PutOutDining()
	for _, lamp in lamps do
		if lamp.dining then
			lamp.light.Brightness = 0
		end
	end
end

-- Recognition: she lights the hall for somebody who comes home. It stays lit until the next expedition.
function HouseService.LightHall()
	local place = Mourner.Scenes.Recognition
	for _, lamp in lamps do
		if ((lamp.light.Parent :: BasePart).Position - place.Lamp).Magnitude < 1 then
			lamp.light.Brightness = place.Bright
		end
	end
end

-- Which side of the door a point is on (-1 inside the house, 1 outside), how far off its line, and whether it is level
-- with the opening.
function HouseService.DoorSide(position: Vector3): (number, number, boolean)
	local across = position.X - blocker.Position.X
	return if across < 0 then -1 else 1, math.abs(across), offLine(position) < math.huge
end

function HouseService.DoorAt(): Vector3
	return blocker.Position
end

-- The night's folder in the world, or nil while she is off.
function HouseService.Night(): Folder?
	return night
end

function HouseService.Lamps(): { Lamp }
	return lamps
end

function HouseService.Reset()
	if night then
		turn += 1
		leftAt = nil
		setState("Shut")
		swing(false, 0)
		moveChair(chairOut, 0)
		for _, lamp in lamps do
			lamp.light.Brightness = lamp.night
		end
	end
end

-- A player at the door: opens it, or shuts it.
function HouseService.Use(player: Player)
	if not limit:Allow(player) or not InteractionService.CanReach(player, door, Mourner.Door.Slack) then
		return
	end
	local opens = state ~= "Open"
	local refusal = HouseService.Work(opens, HouseService.Body and HouseService.Body() or nil)
	if refusal == "inway" then
		Tell(player, refusal)
	elseif not refusal and opens then
		leftAt = os.clock()
	end
end

local function enabled(): boolean
	local override = if RunService:IsStudio() then ServerStorage:GetAttribute("MournerEnabled") else nil
	return if type(override) == "boolean" then override else Mourner.Enabled
end

function HouseService.Init()
	if not enabled() then
		return
	end
	local source = ServerStorage:FindFirstChild("M8Night")
	assert(source, "HouseService: run places/recovery/M8_C1A_Patch.luau")
	local copy = source:Clone() :: Folder
	(copy:FindFirstChild("Mourner") :: Instance):Destroy() -- MournerService makes her own
	door = copy:FindFirstChild("FrontDoor") :: Model
	blocker = door:FindFirstChild("Blocker") :: BasePart
	prompt = blocker:FindFirstChildWhichIsA("ProximityPrompt", true) :: ProximityPrompt
	for _, value in (copy:FindFirstChild("Lamps") :: Instance):GetChildren() do
		local light = (value :: ObjectValue).Value
		assert(light and light:IsA("Light"), "HouseService: lamps are gone, rerun places/recovery/M8_C1A_Patch.luau")
		light.Brightness = value:GetAttribute("Night") :: number
		table.insert(lamps, { light = light, night = light.Brightness, dining = value:GetAttribute("Dining") == true })
	end
	chair = (copy:FindFirstChild("Things") :: any).Chair
	chairOut = (chair.PrimaryPart :: BasePart).CFrame
	for _, piece in chair:GetChildren() do
		chairParts[piece :: BasePart] = chairOut:ToObjectSpace((piece :: BasePart).CFrame)
	end
	night = copy
	setState("Shut")
	copy.Parent = workspace
	prompt.Triggered:Connect(HouseService.Use)
	Players.PlayerRemoving:Connect(function(player: Player)
		limit:Forget(player)
	end)
end

return HouseService
