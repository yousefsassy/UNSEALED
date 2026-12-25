--!strict
-- Closets (M8-C1a, Workspace.M8Night.Closets; exists only while HouseService.Night() does). One occupant each, decided
-- here. Contract: docs/m8_c1a/ACCEPTANCE_NOTES_088B.md section 3.
--   empty -> Entering (door open, body in view, EntryTime) -> In (door shut) -> Leaving (door open) -> empty
-- One position: the server moves the occupant's real root along the rail (Shared/Rail); the client only sends what it
-- wants (ClosetMove) and runs the same steps ahead for its own camera (HidingController). While somebody is In, their
-- avatar is replaced by the closet's Figure, exactly as wide as she judges it (an avatar's arms would reach through the
-- wall), so what others see through a gap and what she sees are the same body.
-- The door always rests shut: an occupied closet looks like an empty one. Only its use and her hand open it.
-- Player attribute Closet: the name of the closet they are in. Frees itself on death, leaving, respawn and Reset.
-- What she sees, and what happens then, is MournerService's.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Mourner = require(ReplicatedStorage.Shared.Config.Mourner)
local Rail = require(ReplicatedStorage.Shared.Rail)
local RateLimit = require(script.Parent.Parent.RateLimit)
local Remote = require(script.Parent.Parent.Remote)
local RoundState = require(script.Parent.Parent.RoundState)
local Tell = require(script.Parent.Parent.Tell)
local CharacterService = require(script.Parent.CharacterService)
local EquipmentService = require(script.Parent.EquipmentService)
local HouseService = require(script.Parent.HouseService)
local InteractionService = require(script.Parent.InteractionService)

local Closet = Mourner.Closet
local Coats = Mourner.Coats
local SLIDE = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

export type Opening = "Shut" | "Gap" | "Wide"
export type Phase = "Entering" | "In" | "Leaving"
export type Occupant = {
	player: Player,
	character: Model,
	humanoid: Humanoid,
	root: BasePart,
	height: number, -- of the root above the floor
	phase: Phase,
	since: number,
	from: CFrame,
	to: CFrame,
	body: Rail.Body,
	looks: { [Instance]: number }, -- the avatar's own transparencies
	names: Enum.HumanoidDisplayDistanceType,
}
export type Hide = {
	name: string,
	inside: BasePart, -- front face: the plane of the door, looking out
	width: number,
	floor: number,
	panels: { BasePart },
	figure: BasePart,
	face: BasePart,
	opening: Opening,
	occupant: Occupant?,
}

local HidingService = {}

local closets: { [string]: Hide } = {}
local whereabouts: { [Player]: Hide } = {}
local limit = RateLimit.new(Closet.Rate.Burst, Closet.Rate.PerSecond)
local solid = OverlapParams.new()
solid.RespectCanCollide = true
solid.FilterType = Enum.RaycastFilterType.Exclude

-- A point in front of the door plane (out > 0) or behind it, `u` along the rail, on the floor.
function HidingService.Point(closet: Hide, u: number, out: number): Vector3
	local at = closet.inside.CFrame * CFrame.new(u, 0, -closet.inside.Size.Z / 2 - out)
	return Vector3.new(at.X, closet.floor, at.Z)
end

function HidingService.All(): { [string]: Hide }
	return closets
end

-- The closet this player is in and what they are doing there.
function HidingService.Of(player: Player): (Hide?, Phase?)
	local closet = whereabouts[player]
	local occupant = closet and closet.occupant
	return closet, if occupant then occupant.phase else nil
end

-- Behind a shut door: nobody can see them.
function HidingService.Hidden(player: Player): boolean
	local _, phase = HidingService.Of(player)
	return phase == "In"
end

function HidingService.Open(closet: Hide, opening: Opening)
	if closet.opening == opening then
		return
	end
	closet.opening = opening
	local slide = if opening == "Gap"
		then Coats.Gap * closet.width
		else if opening == "Wide" then closet.width / 2 else 0
	for _, panel in closet.panels do
		panel.CanCollide = opening ~= "Wide"
		local shut = panel:GetAttribute("Shut") :: CFrame
		local side = if panel.Name == "Left" then -1 else 1
		TweenService:Create(panel, SLIDE, { CFrame = shut * CFrame.new(side * slide, 0, 0) }):Play()
	end
end

local function showFigure(closet: Hide, shown: boolean)
	closet.figure.Transparency = if shown then 0 else 1
	closet.face.Transparency = if shown then 0 else 1
end

local function conceal(occupant: Occupant)
	occupant.humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	for _, item in occupant.character:GetDescendants() do
		if (item:IsA("BasePart") or item:IsA("Decal")) and item.Transparency < 1 then
			occupant.looks[item] = item.Transparency
			item.Transparency = 1
		end
	end
end

local function reveal(occupant: Occupant)
	occupant.humanoid.DisplayDistanceType = occupant.names
	for item, transparency in occupant.looks do
		(item :: any).Transparency = transparency
	end
	table.clear(occupant.looks)
end

local function railFrame(closet: Hide, occupant: Occupant): CFrame
	local at = HidingService.Point(closet, occupant.body.u, -Rail.Depth(occupant.body, Coats))
	return CFrame.new(at + Vector3.new(0, occupant.height, 0)) * closet.inside.CFrame.Rotation
end

-- Moves the real body and the figure that stands for it.
local function place(closet: Hide, occupant: Occupant, at: CFrame)
	occupant.root.CFrame = at
	local floor = Vector3.new(at.X, closet.floor, at.Z)
	closet.figure.CFrame = CFrame.new(floor + Vector3.new(0, 1.9, 0)) * closet.inside.CFrame.Rotation
	closet.face.CFrame = CFrame.new(floor + Vector3.new(0, 4.3, 0)) * closet.inside.CFrame.Rotation
end

-- Where somebody can step out: in front or to a side, clear, and as far as possible from `threat`.
local function exitSpot(closet: Hide, occupant: Occupant, threat: Vector3?): CFrame
	local ignore: { Instance } = { closet.inside.Parent :: Instance }
	for _, player in Players:GetPlayers() do
		if player.Character then
			table.insert(ignore, player.Character)
		end
	end
	solid.FilterDescendantsInstances = ignore
	local front = HidingService.Point(closet, 0, Closet.ExitRoom)
	local best, most = front, -1
	for _, u in { 0, -Closet.ExitRoom, Closet.ExitRoom } do
		local spot = HidingService.Point(closet, u, Closet.ExitRoom)
		local space = CFrame.new(spot + Vector3.new(0, 2.8, 0))
		local free = #workspace:GetPartBoundsInBox(space, Vector3.new(2, 4.6, 2), solid) == 0
			and (u == 0 or workspace:Raycast(front + Vector3.new(0, 3, 0), spot - front) == nil)
		local away = if threat then (threat - spot).Magnitude else 10 - math.abs(u)
		if free and away > most then
			best, most = spot, away
		end
	end
	return CFrame.new(best + Vector3.new(0, occupant.height, 0)) * closet.inside.CFrame.Rotation
end

-- Free again. The body, if there still is one, stands where it is now.
local function free(closet: Hide)
	local occupant = closet.occupant
	if not occupant then
		return
	end
	closet.occupant = nil
	if whereabouts[occupant.player] == closet then
		whereabouts[occupant.player] = nil
	end
	reveal(occupant)
	showFigure(closet, false)
	HidingService.Open(closet, "Shut")
	if occupant.root.Parent then
		occupant.root.Anchored = false
		occupant.root.AssemblyLinearVelocity = Vector3.zero
	end
	occupant.player:SetAttribute("Closet", nil)
end

-- At once in front of the door: she has caught them, or they died in there.
function HidingService.Expel(player: Player, threat: Vector3?)
	local closet = whereabouts[player]
	local occupant = closet and closet.occupant
	if closet and occupant then
		if occupant.root.Parent then
			occupant.root.CFrame = exitSpot(closet, occupant, threat)
		end
		free(closet)
	end
end

function HidingService.Leave(player: Player): string?
	local closet = whereabouts[player]
	local occupant = closet and closet.occupant
	if not closet or not occupant or occupant.phase ~= "In" then
		return "nothiding"
	end
	occupant.phase, occupant.since = "Leaving", os.clock()
	occupant.from = occupant.root.CFrame
	occupant.to = exitSpot(closet, occupant, if HouseService.Body then HouseService.Body() else nil)
	reveal(occupant)
	showFigure(closet, false)
	HidingService.Open(closet, "Wide")
	return nil
end

-- All checks but reach. The first accepted request has the closet; a second player is told and stays outside.
function HidingService.Enter(player: Player, closet: Hide): string?
	local character, humanoid, root = CharacterService.GetAlive(player)
	if not RoundState.CanAct(player) or not character or not humanoid or not root then
		return "inactive"
	elseif whereabouts[player] or root.Anchored then
		return "busy"
	elseif closet.occupant or closet.opening ~= "Shut" then
		return "occupied"
	end
	local occupant: Occupant = {
		player = player,
		character = character,
		humanoid = humanoid,
		root = root,
		height = humanoid.HipHeight + root.Size.Y / 2,
		phase = "Entering",
		since = os.clock(),
		from = root.CFrame,
		to = root.CFrame,
		body = Rail.Body(closet.width),
		looks = {},
		names = humanoid.DisplayDistanceType,
	}
	occupant.to = railFrame(closet, occupant)
	closet.occupant, whereabouts[player] = occupant, closet
	EquipmentService.PutOut(player)
	root.Anchored = true
	player:SetAttribute("Closet", closet.name)
	HidingService.Open(closet, "Wide")
	return nil
end

local function onPrompt(player: Player, closet: Hide)
	if not limit:Allow(player) then
		return
	elseif whereabouts[player] then
		if whereabouts[player] == closet then
			HidingService.Leave(player)
		end
		return
	elseif not InteractionService.CanReach(player, closet.inside.Parent :: Instance, Closet.Slack) then
		return
	end
	local refusal = HidingService.Enter(player, closet)
	if refusal == "occupied" then
		Tell(player, refusal)
	end
end

local function step(closet: Hide, occupant: Occupant, now: number, dt: number)
	if CharacterService.GetAlive(occupant.player) ~= occupant.character then
		if occupant.root.Parent then
			occupant.root.CFrame = exitSpot(closet, occupant, nil) -- the body does not stay behind a shut door
		end
		free(closet)
		return
	end
	local phase = occupant.phase
	if phase == "In" then
		if not RoundState.Active() then
			return
		end
		local body = occupant.body
		local u, lean = body.u, body.lean
		Rail.Move(body, Closet, Coats, now, dt)
		if body.u ~= u or body.lean ~= lean then
			place(closet, occupant, railFrame(closet, occupant))
		end
		return
	end
	local time = if phase == "Entering" then Closet.EntryTime else Closet.ExitTime
	local part = math.min(1, (now - occupant.since) / time)
	occupant.root.CFrame = occupant.from:Lerp(occupant.to, part)
	if part < 1 then
		return
	elseif phase == "Leaving" then
		free(closet)
	else
		occupant.phase, occupant.since = "In", now
		conceal(occupant)
		place(closet, occupant, occupant.to)
		showFigure(closet, true)
		HidingService.Open(closet, "Shut")
	end
end

-- RoundService, a new expedition: every closet empty and shut. Never yields.
function HidingService.Reset()
	for _, closet in closets do
		free(closet)
	end
end

function HidingService.Init()
	local night = HouseService.Night()
	if not night then
		return
	end
	for _, model in (night:FindFirstChild("Closets") :: Instance):GetChildren() do
		local inside = model:FindFirstChild("Inside") :: BasePart
		local closet: Hide = {
			name = model.Name,
			inside = inside,
			width = inside.Size.X,
			floor = inside.Position.Y - 4, -- all are 8 high (places/recovery/M8_C1A_Patch.luau)
			panels = { model:FindFirstChild("Left") :: BasePart, model:FindFirstChild("Right") :: BasePart },
			figure = model:FindFirstChild("Figure") :: BasePart,
			face = model:FindFirstChild("Face") :: BasePart,
			opening = "Shut",
			occupant = nil,
		}
		closets[model.Name] = closet
		local prompt = inside:FindFirstChildWhichIsA("ProximityPrompt", true) :: ProximityPrompt
		prompt.Triggered:Connect(function(player: Player)
			onPrompt(player, closet)
		end)
	end
	local function flag(value: any): boolean
		return type(value) == "boolean"
	end
	Remote.Listen("ClosetMove", Closet.MoveRate, {
		function(value: any): boolean
			return value == -1 or value == 0 or value == 1
		end,
		flag, -- fast
		flag, -- leaning to the slats
	}, function(player: Player, direction: number, fast: boolean, leaning: boolean): string?
		local closet, phase = HidingService.Of(player)
		if not closet or phase ~= "In" then
			return "nothiding"
		end
		local body = (closet.occupant :: Occupant).body
		body.direction, body.fast, body.leaning = direction, fast, leaning
		return nil
	end)
	Players.PlayerRemoving:Connect(function(player: Player)
		limit:Forget(player)
		HidingService.Expel(player) -- what they leave behind lies in front of the door, not behind it
	end)
	RunService.Heartbeat:Connect(function(dt: number)
		local now = os.clock()
		for _, closet in closets do
			local occupant = closet.occupant
			if occupant then
				step(closet, occupant, now, dt)
			end
		end
	end)
end

return HidingService
