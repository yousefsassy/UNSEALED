--!strict
-- The place side of the door table: panels, bolts, one-way passages and the corridor lights. It decides nothing:
-- ChapterService.Door says what a door is, and this makes the part in Workspace.M8Blockout.Doors behave that way.
--   open          not solid, not visible
--   shut, bolt    solid
--   inside        solid, but whoever comes from its inner side walks through it. The server puts that character in a
--                 collision group the door ignores, until they are clear of it. So nobody outside can slip in behind
--                 them, and there is no open door left to close.
--   lift          the seal: shut unless the upper lift car stands in it (CarAtTop, from TransportService)
-- A door never becomes solid while somebody living stands in it: it stays open until they have left.
-- The workroom is held shut while the Mourner is on her way to unlock it (Hold), and only then: the chapter has opened it
-- already. If her hand does not come it opens by itself, so she can never block the way.
-- Inner sides: zones in Workspace.M8Chapter.Inside, named after the door. Prompts for real steps: M8Chapter.Steps.
local PhysicsService = game:GetService("PhysicsService")
local Players = game:GetService("Players")

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Chapter = require(ReplicatedStorage.Shared.Config.Chapter)
local Mourner = require(ReplicatedStorage.Shared.Config.Mourner)
local Step = require(script.Parent.Parent.Step)
local Within = require(script.Parent.Parent.Within)
local ChapterService = require(script.Parent.ChapterService)
local CharacterService = require(script.Parent.CharacterService)

local TICK = 0.1
-- Studs around a panel that must be clear before it becomes solid: a sprinting player's own screen is that far ahead.
local MARGIN = Vector3.new(4, 0, 4)
local ONE_WAY, LEAVING = "OneWayDoor", "LeavingInside"
local HELD = "WorkroomMain"

local SiteService = {}

local doors: { [string]: BasePart } = {}
local inner: { [string]: BasePart } = {}
local waiting: { [BasePart]: Vector3 } = {} -- shut as soon as nobody stands in them (or this close)
local panels: Instance
local leaving: { [Player]: string } = {} -- the one-way door each player may walk out of
local lamps: { Light } = {}
local glass: { BasePart } = {} -- what glows at those lamps while they are lit
local carAtTop = false
local heldUntil: number? = nil

local params = OverlapParams.new()
params.FilterType = Enum.RaycastFilterType.Include

local function overlaps(part: BasePart, margin: Vector3, bodies: { Instance }): boolean
	params.FilterDescendantsInstances = bodies
	return #workspace:GetPartBoundsInBox(part.CFrame, part.Size + margin, params) > 0
end

local function setSolid(part: BasePart, solid: boolean)
	part.CanCollide, part.CanQuery = solid, solid
	if part.Parent == panels then -- the lift's parts keep their own look
		part.Transparency = if solid then 0 else 1
	end
end

local function shutWaiting()
	if next(waiting) == nil then
		return
	end
	local living = {}
	for _, player in Players:GetPlayers() do
		table.insert(living, (CharacterService.GetAlive(player)))
	end
	for part, margin in waiting do
		if #living == 0 or not overlaps(part, margin, living) then
			waiting[part] = nil
			setSolid(part, true)
		end
	end
end

local function apply()
	for name, part in doors do
		local rule = if heldUntil and name == HELD then "shut" else ChapterService.Door(name)
		part.CollisionGroup = if rule == "inside" then ONE_WAY else "Default"
		if rule == "open" or (rule == "lift" and carAtTop) then
			waiting[part] = nil
			setSolid(part, false)
		elseif not part.CanCollide then
			waiting[part] = MARGIN
		end
	end
	shutWaiting()
	local lit = ChapterService.Lit()
	for _, light in lamps do
		light.Enabled = lit
	end
	for _, part in glass do
		part.Material = if lit then Enum.Material.Neon else Enum.Material.SmoothPlastic
	end
end

-- Who may walk through a one-way door now: anyone on its inner side, and then until they are clear of the panel.
local function updateLeaving()
	for _, player in Players:GetPlayers() do
		local character, _, root = CharacterService.GetAlive(player)
		local before = leaving[player]
		local now: string? = nil
		if character and root then
			for name, zone in inner do
				if Within(zone, root.Position) then
					now = name
				end
			end
			if not now and before and overlaps(doors[before], Vector3.zero, { character }) then
				now = before
			end
		end
		if now ~= before then
			leaving[player] = now :: string
			for _, part in if character then character:GetDescendants() else {} do
				if part:IsA("BasePart") then
					part.CollisionGroup = if now then LEAVING else CharacterService.BODIES
				end
			end
		end
	end
end

-- TransportService: a part of the lift car. Solid now, or as soon as nobody living is inside it; or not solid at all.
function SiteService.SetSolid(part: BasePart, solid: boolean)
	if solid and not part.CanCollide then
		waiting[part] = Vector3.zero
		shutWaiting()
	elseif not solid then
		waiting[part] = nil
		setSolid(part, false)
	end
end

-- TransportService: the upper car stands in the seal's opening and is its floor, or has left it.
function SiteService.CarAtTop(there: boolean)
	carAtTop = there
	apply()
end

-- MournerService and PianoService: recognition begins, or she has turned the key or left the scene for any reason.
function SiteService.Hold(on: boolean)
	heldUntil = if on then os.clock() + Mourner.Scenes.Recognition.Hold else nil
	apply()
end

function SiteService.Held(): boolean
	return heldUntil ~= nil
end

function SiteService.Init()
	PhysicsService:RegisterCollisionGroup(ONE_WAY)
	PhysicsService:RegisterCollisionGroup(LEAVING)
	PhysicsService:CollisionGroupSetCollidable(ONE_WAY, LEAVING, false)
	PhysicsService:CollisionGroupSetCollidable(LEAVING, LEAVING, false) -- still a player's body
	PhysicsService:CollisionGroupSetCollidable(LEAVING, CharacterService.BODIES, false)
	panels = workspace:WaitForChild("M8Blockout"):WaitForChild("Doors")
	local site = workspace:WaitForChild("M8Chapter")
	for name, row in Chapter.Doors do
		doors[name] = panels:WaitForChild(name) :: BasePart
		if table.find(row, "inside") or table.find(row, "circuit") then
			inner[name] = site.Inside:WaitForChild(name) :: BasePart
		end
	end
	local corridor = workspace:WaitForChild("Facility").Rooms.MainCorridor
	for _, name in Chapter.CircuitLamps do
		local lens = corridor.Lights[name].Lens :: BasePart
		table.insert(lamps, lens:FindFirstChildWhichIsA("Light") :: Light)
		for _, part in corridor:GetDescendants() do -- the finished art has its own glass around the old, hidden lens
			if
				part:IsA("BasePart")
				and part.Material == Enum.Material.Neon
				and (part.Position - lens.Position).Magnitude < 2
			then
				table.insert(glass, part)
			end
		end
	end
	for _, part in site.Steps:GetChildren() do
		Step(part)
	end
	ChapterService.OnChanged(apply)
	Players.PlayerRemoving:Connect(function(player: Player)
		leaving[player] = nil
	end)
end

function SiteService.Start()
	while true do
		task.wait(TICK)
		if heldUntil and os.clock() >= heldUntil then
			warn("[Site] the workroom opened by its time limit, not by her hand")
			SiteService.Hold(false)
		end
		shutWaiting()
		updateLeaving()
	end
end

return SiteService
