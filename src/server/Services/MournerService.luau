--!strict
-- The Mourner (M8-C1a): the body, eyes and hands of the pure MournerBrain. Exists only while HouseService.Night() does.
-- Contract: docs/M8_C1A_PLAN_088.md Part 1, docs/m8_c1a/ACCEPTANCE_NOTES_088B.md.
-- Eyes: rays from her head to a body's head, chest and hip, in the cone she faces. Glass and open doors let sight
-- through. She is fed only what those rays reach: never the position of somebody unseen, hidden or below ground.
--   A lit flashlight, or the spot it lights, only makes her curious. A body makes her certain (Sight).
-- Harm: the brain decides when, with the victim's own warnings (Warnings). Here a strike is judged against that one
-- player's body now; a miss never falls on somebody else. Every strike is logged as confirmed or not.
-- Closets: she walks to the one she saw somebody enter. Between the Coats (src/server/Coats) decides what she sees in it.
-- She exists only while somebody living is above ground, and no longer once the evidence is taken (the B2 finale).
-- Scenes of the duet (C1a step 2, src/server/Scenes): Call, Disturb, Recognise. The brain plays them; here are the hands,
--   the slow turns and the end of one: whatever ends recognition lets go of the workroom door (SiteService.Hold).
-- Navigation: her own short version; Walker computes and follows. Shut front door: she stops and opens it by hand.
-- Replicated: Workspace Mourner = Humming | Silent (nil: not there); her model's Gaze and Tilt (degrees her head is
-- turned and raised), Motif = "server time;2,0,7": what she begins to hum, 0 a place left empty, and Line = "server time;
-- name;UserId of whom she caught": what she says (src/server/MournerVoice decides, nil: she falls silent); closet attributes Phase, Wide and Eye (hers, in studs along the door), Side (Studio tests); Player attribute Watched (she saw them hide).
-- Remotes: MournerCue (to the one player it concerns), CueShown (their client's answer).
-- Studio only: BindableFunction ServerStorage.MournerTest; attribute ServerStorage CoatsTest (tryCoats).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local Mourner = require(ReplicatedStorage.Shared.Config.Mourner)
local Movement = require(ReplicatedStorage.Shared.Config.Movement)
local Zones = require(ReplicatedStorage.Shared.Zones)
local Brain = require(script.Parent.Parent.MournerBrain)
local Coats = require(script.Parent.Parent.Coats)
local Duet = require(script.Parent.Parent.Duet)
local Remote = require(script.Parent.Parent.Remote)
local RoundState = require(script.Parent.Parent.RoundState)
local Scenes = require(script.Parent.Parent.Scenes)
local Sight = require(script.Parent.Parent.Sight)
local Strike = require(script.Parent.Parent.Strike)
local Voice = require(script.Parent.Parent.MournerVoice)
local Walker = require(script.Parent.Parent.Walker)
local Warnings = require(script.Parent.Parent.Warnings)
local Within = require(script.Parent.Parent.Within)
local ChapterService = require(script.Parent.ChapterService)
local CharacterService = require(script.Parent.CharacterService)
local HidingService = require(script.Parent.HidingService)
local HouseService = require(script.Parent.HouseService)
local NoiseService = require(script.Parent.NoiseService)
local PhotographService = require(script.Parent.PhotographService)
local SiteService = require(script.Parent.SiteService)

local IS_STUDIO = RunService:IsStudio()
local LOG_SIZE = 200
local STAND = 4.5 -- her root above the floor
local GRACE = 8 -- seconds she stays after the last living player above ground is gone
local BEND, SINK = math.rad(14), 1.8 -- how she stoops to look into a closet
local HALF = 0.6 -- of that, between two looks: her face stays at the slats' height while she walks along the door
local GLIDE, FOLLOW = 5, 12 -- per second, of an anchored body to its pose; along the door she is where the rules say
-- Studio only, for a hands-on trial of the coats: the ServerStorage attribute CoatsTest names a closet.
local trial: string? = nil
local bottom = math.huge -- ten studs below her lowest place
local ASIDE = 3 -- studs
local DIRECT: any = table.clone(Mourner) -- a path to that very point, none beside it
DIRECT.AlternativeGoals = 0
local STOREY = 4 -- a path that ends this much higher or lower than its goal leads to another floor
local ARRIVED = 2.4 -- of her place before a closet; a path counts as walked 2 studs short of its end (Walker)

type Nav = {
	goal: Vector3?,
	waypoints: { PathWaypoint }?,
	index: number,
	request: number,
	computing: boolean,
	computedAt: number,
	failures: number,
	checkAt: number,
	checkFrom: Vector3?,
	below: boolean, -- this path ends as near as she gets to somebody out of reach
}
-- Her visit to one closet. Walk: on the way. Visit: Between the Coats. Open: Coats switched off. Empty: nobody there.
type Call = {
	closet: HidingService.Hide,
	player: Player,
	stage: "Walk" | "Visit" | "Open" | "Empty",
	visit: Coats.Visit?,
	cue: Warnings.Entry?,
	endsAt: number,
}

local MournerService = {}

local template: Model
local safes: { BasePart } = {}
local errands: { Brain.Errand } = {}
local places: { Vector3 } = {}
local sidesOf: { [string]: { Coats.Side } } = {} -- where she has room at each closet
local cueRemote: RemoteEvent

local model: Model? = nil
local humanoid: Humanoid
local root: BasePart
local brain: Brain.Brain? = nil
local rng = Random.new()
local cueSeq = 0 -- cue ids never repeat on a server, so an old answer fits no new cue
local present = false
local lastCompany = 0 -- os.clock() somebody living was last above ground
local nav: Nav
local call: Call? = nil
local pose: CFrame? = nil -- where an anchored root glides to
local gaze = Vector3.new(0, 0, -1) -- where her head points, level
local tilt = 0
local struck: { id: number, character: Model? }? = nil -- the body the windup was aimed at
local entering: { [Player]: number } = {} -- since when she has watched them get into a closet, without a break
local around: { [Player]: { lit: boolean, indoors: boolean } } = {}
local aroundAt = 0
local side = 0 -- of the front door she was on
local shutting: number? = nil -- since when she wants to shut it behind her
local working: Vector3? = nil -- the door she stands at and works
local stranded = 0
local playing: Brain.Scene? = nil -- as of the last tick, to see when one ends
local playingSince = 0
local waitedAt = -math.huge -- when she last gave up waiting at the window
local sung = 0
local voice = Voice.new()
local spoken = 0 -- voice.count as last shown
local sliding = false
local log: { any } = {}
local cost = { failed = 0, steps = 0, total = 0, most = 0, rays = 0, paths = 0, placed = 0, unreachable = 0 }

local function flat(v: Vector3): Vector3
	return Vector3.new(v.X, 0, v.Z)
end

-- `from` turned towards `to` (both level units) by at most `most` radians.
local function turned(from: Vector3, to: Vector3, most: number): Vector3
	local a, b = math.atan2(from.X, from.Z), math.atan2(to.X, to.Z)
	local turn = (b - a + math.pi) % (2 * math.pi) - math.pi
	local angle = a + math.clamp(turn, -most, most)
	return Vector3.new(math.sin(angle), 0, math.cos(angle))
end

-- Horror test only (NightTestService): told of every entry of the log.
MournerService.Noted = nil :: ((any) -> ())?

local function note(entry: any)
	entry.t = math.round(os.clock() * 100) / 100
	if MournerService.Noted then
		MournerService.Noted(entry)
	end
	table.insert(log, entry)
	if #log > LOG_SIZE then
		table.remove(log, 1)
	end
end

local function newNav(): Nav
	return {
		goal = nil,
		waypoints = nil,
		index = 0,
		request = if nav then nav.request + 1 else 0, -- a computation in flight is now stale
		computing = false,
		computedAt = -math.huge,
		failures = 0,
		checkAt = 0,
		checkFrom = nil,
		below = false,
	}
end
nav = newNav()

-- Somewhere she never goes and never harms anyone.
function MournerService.Safe(position: Vector3): boolean
	for _, zone in safes do
		if Within(zone, position) then
			return true
		end
	end
	return false
end

function MournerService.Near(position: Vector3, distance: number): boolean
	return present and (root.Position - position).Magnitude < distance
end

-- Hunting this player, or about to: their warning is out.
function MournerService.Hunting(player: Player): boolean
	local b = brain
	return present and b ~= nil and (b.target == player or (b.warning ~= nil and b.warning.player == player))
end

-- Scenes ----------------------------------------------------------------------------------------------------------------

-- PianoService: she switches off the repeating call by hand.
MournerService.RepeatOff = nil :: (() -> ())?

-- After every tick, and when she leaves the world: has a scene ended, for whatever reason?
local function watchScene(b: Brain.Brain, now: number)
	if playing == b.scene then
		return
	end
	if playing then
		note({ what = "sceneends", name = playing.name, after = now - playingSince })
		if playing.name == "Window" then
			waitedAt = now
		elseif playing.guarded then
			SiteService.Hold(false)
		end
		if not playing.guarded then
			(model :: Model):SetAttribute("Motif", nil) -- whatever ended it, her voice does not run on
		end
	end
	if b.scene then
		note({ what = "scene", name = b.scene.name })
	end
	playing, playingSince = b.scene, now
end

-- His call reaches her. byHand: somebody stands at the sender. She answers it unless she has something stronger to do.
function MournerService.Call(layout: Duet.Layout, byHand: boolean)
	local b, now = brain, os.clock()
	if b and present then
		local whose = byHand and now - waitedAt < Mourner.Scenes.Again
		Brain.Begin(b, if whose then Scenes.Hut() else Scenes.Window(rng, Duet.Performance(layout, 2)), now)
	end
end

-- A wrong answer: she comes to see who plays.
function MournerService.Disturb()
	local b = brain
	Voice.WrongAnswer(voice)
	if b and present then
		local place = Mourner.Scenes.Piano
		Brain.Hear(b, place.Keys, place.From + Vector3.new(0, 3, 0), os.clock())
	end
end

-- The right one. False: she is not there.
function MournerService.Recognise(layout: Duet.Layout): boolean
	local b = brain
	if not b or not present then
		return false
	end
	local function hears(count: number): Duet.Notes
		return Duet.Performance(layout, count)
	end
	Brain.Recognise(b, Scenes.Recognition(hears(2), hears(3), hears(4)))
	return true
end

-- Eyes ------------------------------------------------------------------------------------------------------------------

local rays = RaycastParams.new()
rays.FilterType = Enum.RaycastFilterType.Exclude
local bodies: { Instance } = {} -- never in the way of a look; refreshed every tick

local function clear(from: Vector3, to: Vector3): boolean
	rays.FilterDescendantsInstances = bodies
	for _ = 1, 5 do
		cost.rays += 1
		local hit = workspace:Raycast(from, to - from, rays)
		if not hit then
			return true
		elseif hit.Material ~= Enum.Material.Glass and hit.Instance.Transparency < 0.5 then
			return false
		end
		rays:AddToFilter(hit.Instance)
	end
	return false
end

local function eye(): Vector3
	return (root.CFrame * CFrame.new(0, Mourner.Eye - STAND, 0)).Position
end

local function facing(position: Vector3): number
	local offset = flat(position - root.Position)
	return if offset.Magnitude > 1e-3 then gaze:Dot(offset.Unit) else 1
end

local function inCone(position: Vector3): boolean
	return facing(position) >= math.cos(math.rad(Mourner.Sight.Cone / 2))
end

-- The share of a body in clear view. Whoever crouches is as low as their own camera, so cover hides what it seems to.
local function share(at: Vector3, stance: string): number
	local drop = if stance == "Crouch" then Movement.CrouchCameraOffset else 0
	local from, seen = eye(), 0
	for _, height in { 1.5 + drop, drop / 2, -1.5 } do
		if clear(from, at + Vector3.new(0, height, 0)) then
			seen += 1
		end
	end
	return seen / 3
end

-- Twice a second for each player: under a roof, and in lamp light.
local function survey(living: { [Player]: BasePart })
	for player, body in living do
		local at = body.Position
		local lit = false
		for _, lamp in HouseService.Lamps() do
			local light = lamp.light
			local from = (light.Parent :: BasePart).Position
			local reach = (light :: PointLight).Range * Mourner.Sight.LampShare
			if
				light.Enabled
				and light.Brightness >= Mourner.Sight.LampLeast
				and (from - at).Magnitude <= reach
				and clear(at, from)
			then
				lit = true
				break
			end
		end
		around[player] = { lit = lit, indoors = not clear(at, at + Vector3.new(0, 16, 0)) }
	end
end

-- A light she can see from where she stands: the lens, or the place it lights. nil: none.
local function lightOf(player: Player, body: BasePart, lens: boolean, seen: boolean): Vector3?
	local character = player.Character
	if not character or character:GetAttribute("Flashlight") ~= true then
		return nil
	elseif lens and seen then
		return body.Position
	end
	local from = body.Position + Vector3.new(0, 1.5, 0)
	rays.FilterDescendantsInstances = bodies
	cost.rays += 1
	local spot = workspace:Raycast(from, body.CFrame.LookVector * Mourner.Sight.SpotRange, rays)
	if spot then
		local at = spot.Position + spot.Normal * 0.2
		if (at - root.Position).Magnitude <= Mourner.Sight.Range.Light and inCone(at) and clear(eye(), at) then
			return at
		end
	end
	return nil
end

-- What she can notice of somebody behind a closet door: swinging coats, a face at the slats.
local function watchCloset(b: Brain.Brain, player: Player, now: number)
	local closet = HidingService.Of(player) :: HidingService.Hide
	local occupant = closet.occupant :: HidingService.Occupant
	if occupant.body.swingUntil <= now and occupant.body.lean <= 0.5 then
		return
	end
	local at = HidingService.Point(closet, occupant.body.u, 0.4) + Vector3.new(0, 4.5, 0)
	if (at - eye()).Magnitude <= Mourner.Coats.SeenAt and inCone(at) and clear(eye(), at) then
		Brain.Disturbed(b, player, closet.name, now)
	end
end

-- A client only claims its stance. Whoever the server measures running does not crouch.
local function moving(player: Player, claimed: string): string
	local tier = NoiseService.GetTier(player)
	return if tier == "High" then "Sprint" elseif tier == "Moderate" and claimed == "Crouch" then "Walk" else claimed
end

local function look(b: Brain.Brain, now: number, living: { [Player]: BasePart })
	for player, body in living do
		local closet, phase = HidingService.Of(player)
		if phase ~= "Entering" then
			entering[player] = nil
		end
		if closet and phase == "In" then
			watchCloset(b, player, now)
			continue
		end
		local at = body.Position
		if trial then
			Brain.Safe(b, player, at, now)
			continue
		end
		local character = player.Character :: Model
		local claimed = character:GetAttribute("Stance") :: string
		local stance = if closet then claimed else moving(player, claimed) -- into and out of a closet the server moves them
		local offset = eye() - at
		local lens = character:GetAttribute("Flashlight") == true
			and flat(offset).Magnitude > 0
			and body.CFrame.LookVector:Dot(offset.Unit) >= Mourner.Sight.LensDot
		local where = around[player] or { lit = false, indoors = false }
		local view: Sight.View = {
			distance = (at - root.Position).Magnitude,
			dot = facing(at),
			share = 1,
			-- Whoever she is already after does not vanish by crouching in front of her.
			stance = if b.state == "Hunt" and b.target == player then "Sprint" else stance,
			lens = lens,
			lit = where.lit,
			indoors = where.indoors,
		}
		if Sight.Rate(view, Mourner.Sight) > 0 then -- rays only for what could be seen at all
			view.share = share(at, stance)
		else
			view.share = 0
		end
		local rate = Sight.Rate(view, Mourner.Sight)
		if MournerService.Safe(at) then
			if rate > 0 then -- unseen in there, they are simply gone
				Brain.Safe(b, player, at, now)
			end
			continue
		elseif rate > 0 then
			Brain.See(b, player, at, rate, now)
		end
		if closet and phase == "Entering" then
			local since = if rate > 0 then entering[player] or now else nil
			entering[player] = since :: any
			if since and now - since >= Mourner.Closet.WitnessTime and b.hiding[player] ~= closet.name then
				Brain.Entered(b, player, closet.name, now)
				note({ what = "entered", player = player.Name, closet = closet.name, acts = b.state == "Closet" })
			end
		end
		if rate > 0 and phase ~= "Entering" and b.hiding[player] then
			Brain.Left(b, player, true, now) -- out again, and she sees it
		end
		local light = lightOf(player, body, lens, rate > 0)
		if light then
			local visit = call and call.visit
			if visit and b.target ~= player then
				if Coats.Distract(visit) then
					note({ what = "distracted", player = player.Name })
				end
			else
				Brain.Light(b, light, now)
			end
		end
	end
end

-- C1a.5: what she sees of her house from where she stands.
local tidies: { Brain.Chore } = {}
local doorChore: Brain.Chore
local photographChore: Brain.Chore

local function notices(b: Brain.Brain, now: number)
	if trial then
		return
	end
	local function sees(at: Vector3, range: number): boolean
		return (at - eye()).Magnitude <= range and inCone(at) and clear(eye(), at)
	end
	if HouseService.LeftOpen() and sees(HouseService.DoorAt(), Mourner.Notices.DoorRange) then
		local outside = HouseService.DoorSide(root.Position) > 0
		local stand = if outside then Mourner.Notices.DoorThrough else Mourner.Notices.DoorStand
		doorChore.position = HouseService.DoorAt() * Vector3.new(1, 0, 1) + Vector3.new(-stand, doorChore.position.Y, 0)
		Brain.Notice(b, doorChore, now)
	elseif PhotographService.Missing() and sees(photographChore.look, Mourner.Notices.PhotographRange) then
		Brain.Notice(b, photographChore, now)
	end
end

-- Legs ------------------------------------------------------------------------------------------------------------------

local function stop()
	nav = newNav()
	humanoid:MoveTo(root.Position)
	humanoid:Move(Vector3.zero)
end

local function unreachable(b: Brain.Brain, now: number)
	note({ what = "unreachable", state = b.state, goal = nav.goal, from = root.Position })
	cost.unreachable += 1
	stranded += 1
	stop()
	Brain.Unreachable(b, now)
end

-- Yields. No path can begin right beside something solid, and a corner taken too closely leaves her there: then it
-- begins a step beside her, where nothing is in between.
local function computeAside(goal: Vector3): { PathWaypoint }?
	local touching = OverlapParams.new()
	touching.FilterDescendantsInstances = { model :: Instance }
	touching.RespectCanCollide = true
	local box = Vector3.new(2 * Mourner.AgentRadius, 3, 2 * Mourner.AgentRadius)
	if #workspace:GetPartBoundsInBox(CFrame.new(root.Position), box, touching) == 0 then
		return nil
	end
	local from = root.Position
	for i = 0, 7 do
		local angle = i / 8 * 2 * math.pi
		local at = from + Vector3.new(math.cos(angle), 0, math.sin(angle)) * ASIDE
		if Strike.ClearLine(from, at, model) then
			local waypoints = Walker.Compute(at, goal, DIRECT, MournerService.Safe)
			if waypoints then
				return waypoints
			end
		end
	end
	return nil
end

-- The engine now and then puts a point of the path inside a thin wall beside a doorway, and she would walk against it for
-- good (#091: generator house). Such a point is left out: the way through it is blocked, the way past it is not.
local function straighten(waypoints: { PathWaypoint })
	local up = Vector3.new(0, 4, 0)
	local i = 2
	while i < #waypoints do
		local before, at, after =
			waypoints[i - 1].Position + up, waypoints[i].Position + up, waypoints[i + 1].Position + up
		local through = Strike.ClearLine(before, at, model) and Strike.ClearLine(at, after, model)
		if not through and Strike.ClearLine(before, after, model) then
			table.remove(waypoints, i)
		else
			i += 1
		end
	end
end

-- Yields. To somebody she sees on a perch or in a gap: the nearest place, on her side first, from which she sees them
-- still. From there a step closer, where only her body has to fit.
local function computeBelow(target: Vector3): { PathWaypoint }?
	local ground = RaycastParams.new()
	ground.FilterDescendantsInstances = bodies
	ground.RespectCanCollide = true
	local feet = target.Y - 3
	local mine = flat(root.Position - target)
	local towards = math.atan2(mine.Z, mine.X)
	local spots: { { at: Vector3, order: number } } = {}
	local perch = false
	for ring, away in Mourner.BelowRings do
		for i, turn in { 0, 1, -1, 2, -2, 3, -3, 4 } do
			local angle = towards + turn * math.pi / 4
			local out = Vector3.new(math.cos(angle), 0, math.sin(angle)) * away
			local floor = workspace:Raycast(target + out, Vector3.new(0, -50, 0), ground)
			if floor then
				local at = floor.Position
				local sees = clear(at + Vector3.new(0, Mourner.Eye, 0), target + Vector3.new(0, 1, 0))
				table.insert(spots, { at = at, order = (if sees then 0 else 1000) + ring * 10 + i })
				perch = perch or at.Y < feet - 2
			end
		end
	end
	table.sort(spots, function(x, y)
		return x.order < y.order
	end)
	local tries = 0
	for _, spot in spots do
		if perch and spot.at.Y > feet - 2 then
			continue -- up there with them
		end
		tries += 1
		if tries > Mourner.BelowTries then
			break
		end
		local waypoints = Walker.Compute(root.Position, spot.at + Vector3.new(0, 3, 0), DIRECT, MournerService.Safe)
		if waypoints and math.abs(waypoints[#waypoints].Position.Y - spot.at.Y) < STOREY then
			local last = waypoints[#waypoints].Position
			local closer = flat(target - last)
			if closer.Magnitude > 0.1 then
				local at = last + closer.Unit * math.min(Mourner.BelowStep, closer.Magnitude)
				if clear(at + Vector3.new(0, Mourner.Eye, 0), target + Vector3.new(0, 1, 0)) then
					table.insert(waypoints, PathWaypoint.new(at, Enum.PathWaypointAction.Walk))
				end
			end
			return waypoints
		end
	end
	return nil
end

local function requestPath(b: Brain.Brain, goal: Vector3, now: number)
	nav.request += 1
	local mine, id = nav, nav.request
	nav.computing, nav.goal, nav.computedAt = true, goal, now
	cost.paths += 1
	local hunting = b.state == "Hunt"
	local light = b.state == "Approach" and b.attention == nil -- may shine anywhere: she looks up at it
	task.spawn(function()
		local first, below = 2, false -- the first point is where she stands
		local waypoints = Walker.Compute(root.Position, goal, if hunting then DIRECT else Mourner, MournerService.Safe)
		if not waypoints then
			first, waypoints = 1, computeAside(goal)
		end
		if waypoints and not light and math.abs(waypoints[#waypoints].Position.Y - goal.Y + 3) > STOREY then
			waypoints = nil -- somebody on a cabinet is not upstairs, where the engine's nearest floor may be
		end
		if not waypoints and hunting then
			waypoints = computeBelow(goal)
			first, below = 2, waypoints ~= nil
		end
		if nav ~= mine or nav.request ~= id then
			return -- stopped, reset, or a newer request replaced this one
		end
		nav.computing, nav.below = false, below
		if waypoints then
			straighten(waypoints)
			nav.waypoints, nav.index = waypoints, math.min(first, #waypoints)
			nav.checkAt, nav.checkFrom = os.clock() + Mourner.StuckWindow, root.Position
		else
			nav.failures += 1
			nav.waypoints = nil
			if nav.failures >= Mourner.PathRetries then
				unreachable(b, os.clock())
			end
		end
	end)
end

local function navigate(b: Brain.Brain, goal: Vector3?, now: number)
	humanoid.WalkSpeed = b.speed
	if goal == nil or b.speed <= 0 then
		if nav.goal then
			stop()
		end
		return
	elseif MournerService.Safe(goal) then
		nav.goal = goal
		unreachable(b, now)
		return
	end
	local old = nav.goal
	local ended = Walker.AtEnd(nav.waypoints, nav.index, root)
	local moved = old == nil or (goal - old).Magnitude > (if ended then 1 else Mourner.RepathDistance)
	if not nav.computing then
		if moved and old and (goal - old).Magnitude > 12 then
			nav.failures = 0 -- another destination
		end
		if (moved and (old == nil or ended or now - nav.computedAt >= Mourner.RepathInterval)) or not nav.waypoints then
			requestPath(b, goal, now)
		end
	end
	local waypoints = nav.waypoints
	if not waypoints then
		return
	end
	-- Whether this path ever led to its goal, whoever has walked on since.
	local offset = goal - waypoints[#waypoints].Position - Vector3.new(0, STAND, 0) -- as she would stand there
	local short = nav.below
		or flat(offset).Magnitude > b.arrive
		or (b.state == "Hunt" and math.abs(offset.Y) > Mourner.StrikeVertical)
	if ended and not moved and not nav.computing and short then
		unreachable(b, now)
		return
	end
	if now >= nav.checkAt then
		local from = nav.checkFrom
		local gone = if from then (root.Position - from).Magnitude else 0
		if gone > 2 * Mourner.StuckProgress then
			nav.failures = 0 -- attempts count against one spot, not against a long way
		end
		if from and not ended and gone < Mourner.StuckProgress then
			nav.failures += 1
			note({ what = "stuck", at = root.Position, goal = goal })
			if nav.failures >= Mourner.PathRetries then
				unreachable(b, now)
				return
			end
			nav.waypoints, nav.computedAt = nil, -math.huge
		end
		nav.checkAt, nav.checkFrom = now + Mourner.StuckWindow, root.Position
	end
end

-- Close to somebody she sees, nothing between them: there she stands and turns to them. She never walks into a body.
local function stands(b: Brain.Brain, now: number): boolean
	local person = if b.state == "Hunt" then b.people[b.target] else nil
	if not person or person.seenAt < now then
		return false
	end
	local offset = person.position - root.Position
	return flat(offset).Magnitude < Mourner.WindupStop
		and math.abs(offset.Y) <= Mourner.StrikeVertical
		and Strike.ClearLine(root.Position, person.position, model)
end

-- The front door. Returns the point she turns to while she stands and works it; nil: nothing to do here.
local function doorway(b: Brain.Brain, now: number): Vector3?
	local door = Mourner.Door
	local at = HouseService.DoorAt()
	local before = side
	local off, level
	side, off, level = HouseService.DoorSide(root.Position)
	local calm = b.state == "Routine" or b.state == "Return" or b.state == "Scene"
	if before ~= 0 and before ~= side and level and calm then
		shutting = now
	elseif not calm then
		shutting = nil
	end
	local state = HouseService.DoorState()
	if shutting then
		if state == "Shut" then
			shutting = nil
		elseif off >= door.Behind then
			if HouseService.Work(false, root.Position) == "inway" and now - shutting > door.Patience then
				shutting = nil
			end
			return if shutting then at else nil
		end
	end
	local waypoints = nav.waypoints
	if not waypoints or state == "Open" or off > door.Stop or math.abs(root.Position.Z - at.Z) > 7 then
		return nil
	end
	for i = nav.index, math.min(nav.index + 6, #waypoints) do
		local ahead, _, through = HouseService.DoorSide(waypoints[i].Position + Vector3.new(0, 4, 0))
		if ahead ~= side then
			if through then
				HouseService.Work(true, root.Position)
			end
			return if through then at else nil
		end
	end
	return nil
end

-- Every frame: along the path, or gliding to a pose; the body turns, the head turns further.
local function move(dt: number)
	local b = brain
	if not present or not b or not RoundState.Active() then
		return
	end
	local target: Vector3? = working or b.look
	local towards: Vector3? = working or b.face or b.look
	local slide = b.slide
	if sliding and not slide then
		humanoid:Move(Vector3.zero)
	end
	sliding = slide ~= nil
	if root.Anchored then
		if pose then
			local c = call
			root.CFrame = root.CFrame:Lerp(pose, math.min(1, dt * (if c and c.visit then FOLLOW else GLIDE)))
		end
	elseif b.attack then
		-- Winding up: she comes on, but hardly turns, so stepping aside helps. In front of them she stops.
		local person = b.people[b.attack.target]
		local near = false
		if person then
			local wanted = flat(person.position - root.Position)
			near = wanted.Magnitude < Mourner.WindupStop
			if wanted.Magnitude > 0.1 then
				local most = math.rad(Mourner.WindupTurn) * dt
				b.attack.facing = turned(root.CFrame.LookVector, wanted.Unit, most)
			end
		end
		humanoid.AutoRotate = false
		root.CFrame = CFrame.lookAlong(root.Position, b.attack.facing)
		humanoid:Move(if Mourner.MovingWindup and not near then b.attack.facing else Vector3.zero)
	else
		local waypoints = nav.waypoints
		local walking = waypoints ~= nil and nav.checkFrom ~= nil -- nil: she stands at the door
		humanoid.AutoRotate = walking
		if walking and waypoints then
			nav.index = Walker.Follow(waypoints, nav.index, humanoid, root, Mourner.WaypointReach)
		elseif towards then
			local wanted = flat(towards - root.Position)
			if wanted.Magnitude > 0.1 then
				local most = math.rad(b.turn or Mourner.BodyTurn) * dt
				root.CFrame = CFrame.lookAlong(root.Position, turned(root.CFrame.LookVector, wanted.Unit, most))
			end
		end
	end
	if slide and not root.Anchored then -- a step or two, without turning round
		local away = flat(slide - root.Position)
		humanoid:Move(if away.Magnitude > 0.3 then away.Unit else Vector3.zero)
	end
	local forward = flat(root.CFrame.LookVector).Unit
	local wanted, rise = forward, 0
	if target then
		local offset = target - eye()
		if flat(offset).Magnitude > 0.1 then
			wanted = turned(forward, flat(offset).Unit, math.rad(Mourner.HeadLimit))
			rise = math.clamp(math.deg(math.atan2(offset.Y, flat(offset).Magnitude)), -40, 40)
		end
	end
	gaze = turned(gaze, wanted, math.rad(if b.turn then 1.4 * b.turn else Mourner.HeadTurn) * dt)
	tilt = rise
end

-- Hands -----------------------------------------------------------------------------------------------------------------

local function send(player: Player, kind: string, entry: Warnings.Entry?)
	cueRemote:FireClient(player, kind, if entry then entry.id else 0, workspace:GetServerTimeNow())
	note({ what = "cue", kind = kind, player = player.Name, id = entry and entry.id })
end

local function confirmed(b: Brain.Brain, entry: Warnings.Entry?, now: number): boolean
	return entry ~= nil and Warnings.Confirmed(b.warnings, entry, now)
end

-- result: what happened. last: the final cue before it (Windup, or Final in a closet).
local function record(b: Brain.Brain, player: Player, result: string, last: Warnings.Entry?, where: string, now: number)
	local warning = b.warning
	local fair = confirmed(b, warning, now) and confirmed(b, last, now)
	note({
		what = "strike",
		player = player.Name,
		result = result,
		where = where,
		confirmed = fair,
		sinceWarning = warning and now - warning.sentAt,
		sinceAnswer = warning and warning.answeredAt and now - warning.answeredAt :: number,
		sinceLast = last and now - last.sentAt,
		sinceLastAnswer = last and last.answeredAt and now - last.answeredAt :: number,
	})
	print(`[Mourner] {where} strike on {player.Name}: {result}, {if fair then "confirmed" else "UNCONFIRMED"}`)
end

local function kill(b: Brain.Brain, player: Player, now: number)
	local _, victim = CharacterService.GetAlive(player)
	if victim then
		victim:TakeDamage(victim.MaxHealth)
	end
	Voice.Catch(voice, player.UserId, now)
	Brain.Killed(b, player, now)
end

local function resolve(attack: Brain.Attack): string
	local player = attack.target :: Player
	local bound = struck
	struck = nil
	local character, _, body = CharacterService.GetAlive(player)
	if not bound or bound.id ~= attack.id or not character or character ~= bound.character or not body then
		return "stale"
	elseif not RoundState.CanAct(player) then
		return "invalid"
	elseif HidingService.Hidden(player) then
		return "hidden"
	elseif MournerService.Safe(body.Position) then
		return "safe"
	end
	local miss = Strike.Miss(root.Position, body.Position, attack.facing, Mourner)
	-- Who is inside her, which only a jump allows (shed), is at no side of her.
	if miss and not (miss == "arc" and flat(body.Position - root.Position).Magnitude < 1.5) then
		return miss
	elseif not Strike.ClearLine(root.Position, body.Position, model) then
		return "blocked"
	end
	return "hit"
end

-- What her hand does at a chore. Out of reach nothing happens: the house never changes by itself.
local function tendHand(b: Brain.Brain)
	local kind, chore = b.work, b.chore
	if not kind or not chore then
		return
	end
	local offset = flat(chore.look - root.Position)
	local reaches = offset.Magnitude <= Mourner.Notices.Reach and flat(root.CFrame.LookVector):Dot(offset.Unit) > 0.7
	local refusal = nil
	if reaches then
		if kind == "door" then
			refusal = HouseService.Work(false, root.Position) -- somebody in the way: she tries as long as she stands there
		elseif kind == "chair" then
			HouseService.TidyChair()
		elseif kind == "lamp" then
			HouseService.PutOutDining()
		elseif kind == "hall" then
			HouseService.LightHall()
		elseif kind == "workroom" then
			SiteService.Hold(false)
		elseif kind == "repeat" and MournerService.RepeatOff then
			MournerService.RepeatOff()
		end
	end
	if refusal == nil then
		b.work = nil
		note({ what = "hand", kind = kind, reaches = reaches, distance = offset.Magnitude })
	end
end

-- At the closet ---------------------------------------------------------------------------------------------------------

-- along: studs from the middle of the door. bent: 0 upright, 1 her eye at the gap.
local function stoop(closet: HidingService.Hide, along: number, bent: number): CFrame
	local out = Mourner.Coats.EyeBack + math.sin(BEND) * (Mourner.Eye - STAND) * bent + 0.6 * (1 - bent)
	local at = HidingService.Point(closet, along, out)
	local back = -closet.inside.CFrame.LookVector
	local stand = CFrame.lookAlong(at + Vector3.new(0, STAND, 0), back)
	return stand * CFrame.new(0, -SINK * bent, 0) * CFrame.Angles(-BEND * bent, 0, 0)
end

-- Her body, head and view as the rules have them now. She bends right down only to look in: that is the tell.
local function show(b: Brain.Brain, closet: HidingService.Hide, visit: Coats.Visit)
	local shell = closet.inside.Parent :: Instance
	pose = stoop(closet, visit.eye, if visit.phase == "Step" then HALF else 1)
	b.look = HidingService.Point(closet, visit.attention, -Mourner.Coats.Rail) + Vector3.new(0, 4.5, 0)
	shell:SetAttribute("Side", visit.side)
	shell:SetAttribute("Phase", visit.phase)
	shell:SetAttribute("Eye", math.round(visit.eye * 50) / 50)
	shell:SetAttribute("Wide", if Coats.Wide(visit) then true else nil)
end

local function setCue(b: Brain.Brain, c: Call, kind: string, now: number)
	Warnings.Close(b.warnings, c.cue)
	c.cue = Warnings.Send(b.warnings, kind, c.player, now)
	b.committed = kind == "Final" -- from here on not even recognition stops her
	send(c.player, kind, c.cue)
end

-- She lets go of the closet and stands in front of it.
local function endCall(b: Brain.Brain)
	local c = call
	if not c then
		return
	end
	call, pose = nil, nil
	b.committed = false
	Warnings.Close(b.warnings, c.cue)
	local shell = c.closet.inside.Parent :: Instance
	shell:SetAttribute("Phase", nil)
	shell:SetAttribute("Side", nil)
	shell:SetAttribute("Eye", nil)
	shell:SetAttribute("Wide", nil)
	local occupant = c.closet.occupant
	if not occupant or occupant.phase == "In" then
		HidingService.Open(c.closet, "Shut")
	end
	if root.Anchored then
		root.CFrame = stoop(c.closet, 0, 0)
		root.Anchored = false
		root:SetNetworkOwner(nil)
	end
	nav = newNav()
end

local function catch(b: Brain.Brain, c: Call, now: number)
	record(b, c.player, "hit", c.cue, "closet", now)
	HidingService.Expel(c.player, root.Position)
	endCall(b)
	kill(b, c.player, now)
end

local function attend(b: Brain.Brain, now: number, dt: number)
	local c = call
	if c and (b.state ~= "Closet" or b.target ~= c.player or b.closet ~= c.closet.name) then
		endCall(b)
		c = nil
	end
	if b.state ~= "Closet" then
		return
	end
	if not c then
		local closet = HidingService.All()[b.closet :: string]
		call = { closet = closet, player = b.target, stage = "Walk", visit = nil, cue = nil, endsAt = 0 }
		c = call
	end
	assert(c, "MournerService: no closet to attend")
	local closet = c.closet
	local shell = closet.inside.Parent :: Instance
	local occupant = closet.occupant
	local mine = occupant ~= nil and occupant.player == c.player
	b.look = HidingService.Point(closet, 0, 0) + Vector3.new(0, 5, 0)

	if c.stage == "Walk" then
		if mine and (occupant :: HidingService.Occupant).phase == "Leaving" then
			return -- eyes decide whether she sees them go
		end
		local front = HidingService.Point(closet, 0, Mourner.Closet.Stand)
		if flat(front - root.Position).Magnitude > ARRIVED or math.abs(front.Y + STAND - root.Position.Y) > 3 then
			return
		end
		stop()
		if occupant and not mine then
			note({ what = "wrong", closet = closet.name })
			endCall(b)
			Brain.ClosetWrong(b, now) -- somebody unseen: she leaves it shut
			return
		end
		root.Anchored = true
		if not occupant then
			c.stage, c.endsAt = "Empty", now + Mourner.Closet.Empty
			pose = stoop(closet, 0, 0)
			HidingService.Open(closet, "Wide")
			note({ what = "empty", closet = closet.name })
		elseif Mourner.Coats.Enabled then
			c.stage = "Visit"
			local more = math.clamp((b.watched[c.player] or 1) - 1, 0, 2) -- never a siege
			local visit = Coats.Visit(Mourner.Coats, rng, sidesOf[closet.name], closet.width, nil, more, now)
			c.visit = visit
			show(b, closet, visit)
			note({ what = "visit", closet = closet.name, player = c.player.Name })
		else
			c.stage = "Open"
			pose = stoop(closet, 0, 0)
		end
		return
	end

	if c.stage == "Empty" then
		if now >= c.endsAt then
			endCall(b)
			Brain.ClosetDone(b, now)
		end
		return
	end

	-- She is right in front of the door: whoever comes out is seen.
	if not mine or (occupant :: HidingService.Occupant).phase ~= "In" then
		endCall(b)
		if mine then
			note({ what = "slipped", player = c.player.Name })
			Brain.Left(b, c.player, true, now)
		else
			Brain.ClosetDone(b, now)
		end
		return
	end

	local cue = c.cue
	local warned = b.warning ~= nil and now >= b.warning.due
	if c.stage == "Open" then -- Between the Coats is off: the full warning, the door, one last chance
		if not cue and warned then
			shell:SetAttribute("Phase", "Final")
			shell:SetAttribute("Wide", true)
			setCue(b, c, "Final", now)
			HidingService.Open(closet, "Wide")
		elseif cue and now >= cue.due then
			catch(b, c, now)
		end
		return
	end

	local visit = c.visit :: Coats.Visit
	local body = (occupant :: HidingService.Occupant).body
	local ready = cue ~= nil and now >= cue.due and (visit.phase ~= "Final" or warned)
	local event = Coats.Tick(visit, body, now, dt, ready)
	show(b, closet, visit)
	if not event then
		return
	end
	b.committed = false -- a Final that was out has been judged; only a new one, below, commits her again
	note({ what = event, side = visit.side, found = visit.found, u = body.u, eye = visit.eye })
	if event == "step" then
		HidingService.Open(closet, "Shut")
	elseif event == "announce" then
		setCue(b, c, "Look", now)
	elseif event == "look" then
		HidingService.Open(closet, "Gap")
	elseif event == "final" then
		Voice.Found(voice, now)
		setCue(b, c, "Final", now)
		HidingService.Open(closet, if Coats.Wide(visit) then "Wide" else "Gap")
	elseif event == "caught" then
		catch(b, c, now)
	elseif event == "leave" then
		if visit.found == 0 then
			Voice.Missed(voice, now)
		end
		endCall(b)
		Brain.ClosetDone(b, now)
	end
end

-- Being there -----------------------------------------------------------------------------------------------------------

local function put(at: Vector3, direction: Vector3)
	stop()
	root.Anchored = false
	root.CFrame = CFrame.lookAlong(at, direction)
	root.AssemblyLinearVelocity = Vector3.zero
	gaze, side, shutting, stranded = direction, 0, nil, 0
end

-- Out of everybody's sight: at one of her errands, far from every living player.
local function appear(b: Brain.Brain, living: { [Player]: BasePart })
	local far: { Brain.Stop } = {}
	local best: Brain.Stop, most = errands[1].stops[1], -1
	for _, errand in errands do
		for _, stopAt in errand.stops do
			local nearest = math.huge
			for _, body in living do
				nearest = math.min(nearest, (body.Position - stopAt.position).Magnitude)
			end
			if nearest >= Mourner.AppearDistance then
				table.insert(far, stopAt)
			end
			if nearest > most then
				best, most = stopAt, nearest
			end
		end
	end
	if #far > 0 then
		best = far[rng:NextInteger(1, #far)]
	end
	present = true
	local m = model :: Model
	m.Parent = workspace
	root:SetNetworkOwner(nil)
	put(best.position + Vector3.new(0, STAND - 3, 0), best.facing)
	b.position, b.errand = root.Position, nil
	note({ what = "appears", at = best.position })
end

local function vanish(b: Brain.Brain, now: number)
	endCall(b)
	for _, player in Players:GetPlayers() do
		Brain.Drop(b, player, now)
	end
	local held = playing ~= nil or b.pending ~= nil
	Brain.Leave(b, now)
	watchScene(b, now)
	if held then
		SiteService.Hold(false) -- also when recognition had not begun yet
	end
	Brain.TakeCues(b)
	stop()
	present = false
	struck = nil
	table.clear(entering);
	(model :: Model).Parent = nil
	working = nil
	workspace:SetAttribute("Mourner", nil)
	for _, player in Players:GetPlayers() do
		player:SetAttribute("Watched", nil)
	end
	note({ what = "vanishes" })
end

local function livingAbove(): { [Player]: BasePart }
	local living = {}
	for _, player in Players:GetPlayers() do
		local _, _, body = CharacterService.GetAlive(player)
		if body and RoundState.CanAct(player) and not Zones.Underground(body.Position) then
			living[player] = body
		end
	end
	return living
end

-- She knows nothing more of somebody dead, gone, or below ground.
local function forget(b: Brain.Brain, living: { [Player]: BasePart }, now: number)
	local known: { [Player]: true } = {}
	for player in b.people do
		known[player] = true
	end
	for player in b.hiding do
		known[player] = true
	end
	if b.warning then
		known[b.warning.player] = true
	end
	if b.target then
		known[b.target] = true
	end
	for player in known do
		if not living[player] then
			Brain.Drop(b, player, now)
		end
	end
end

-- Nobody stands on her. Roblox's own jump of 7.2 goes higher than her shoulders (ours, 2.5, does not; a changed client's
-- may); up there she could not reach them, and they could go on
-- from her onto a roof. Whoever is in the air beside her passes through her, and is solid to her again once clear. This
-- keeps her from being shoved by such a body; that it does not land on her is decided on its own screen (MournerController).
local function shed(body: BasePart)
	local character = body.Parent :: Instance
	local away = flat(body.Position - root.Position).Magnitude
	local floor = RaycastParams.new()
	floor.FilterDescendantsInstances = bodies
	floor.RespectCanCollide = true
	local air = away <= Mourner.ShedRange and not workspace:Raycast(body.Position, Vector3.new(0, -4.5, 0), floor)
	local apart = character:FindFirstChild("PastHer")
	if air and not apart then
		local folder = Instance.new("Folder")
		folder.Name = "PastHer"
		for _, part in character:GetDescendants() do
			if part:IsA("BasePart") then
				local pair = Instance.new("NoCollisionConstraint")
				pair.Part0, pair.Part1, pair.Parent = root, part, folder
			end
		end
		folder.Parent = character
	elseif apart and not air and away > 3 then -- never while they overlap: the engine would throw them apart
		apart:Destroy()
	end
end

-- Four errands in a row out of reach: something holds her. Put at the front step, only if nobody can see either place.
local function rescue(living: { [Player]: BasePart })
	local fallen = root.Position.Y < bottom -- left the world: the engine would delete her for good
	if stranded < Mourner.Stranded and not fallen then
		return
	end
	local home = errands[1].stops[1]
	for _, errand in errands do
		if errand.name == "step" then
			home = errand.stops[1]
		end
	end
	for _, body in living do
		if not fallen and (clear(body.Position, root.Position) or clear(body.Position, home.position)) then
			return
		end
	end
	note({ what = "placed", from = root.Position })
	cost.placed += 1
	put(home.position + Vector3.new(0, STAND - 3, 0), home.facing)
end

local function publish(b: Brain.Brain)
	local m = model :: Model
	local forward = flat(root.CFrame.LookVector).Unit
	local yaw = math.deg(math.atan2(forward:Cross(gaze).Y, forward:Dot(gaze)))
	m:SetAttribute("Gaze", math.round(yaw / 3) * 3)
	m:SetAttribute("Tilt", math.round(tilt / 5) * 5)
	if b.songs ~= sung and b.song then
		sung = b.songs
		local notes = {}
		for i, key in b.song do
			notes[i] = tostring(key or 0)
		end
		m:SetAttribute("Motif", `{workspace:GetServerTimeNow()};{table.concat(notes, ",")}`)
		note({ what = "motif", notes = table.concat(notes, ",") })
	end
	if voice.count ~= spoken then
		spoken = voice.count
		local line = voice.line
		m:SetAttribute("Line", if line then `{workspace:GetServerTimeNow()};{line};{voice.victim or 0}` else nil)
		note({ what = "says", line = line, state = b.state })
	end
	local sign = if b.hums then "Humming" else "Silent"
	if workspace:GetAttribute("Mourner") ~= sign then
		workspace:SetAttribute("Mourner", sign)
		note({ what = sign, state = b.state, errand = b.errand and b.errand.name, chore = b.chore and b.chore.kind })
	end
	for _, player in Players:GetPlayers() do
		local watched = b.state == "Closet" and b.target == player
		player:SetAttribute("Watched", if watched then true else nil)
	end
	if IS_STUDIO then
		m:SetAttribute("State", b.state)
		m:SetAttribute("Target", if b.target then (b.target :: Player).Name else "")
	end
end

local last = 0
local function step(now: number)
	local b = brain
	if not b then
		return
	end
	local dt = math.min(now - last, 0.5)
	last = now
	local living = livingAbove()
	if next(living) ~= nil then
		lastCompany = now
	end
	local wanted = RoundState.Active()
		and not ChapterService.Has("evidence")
		and (next(living) ~= nil or (present and now - lastCompany < GRACE))
	if wanted ~= present then
		if wanted then
			appear(b, living)
		else
			vanish(b, now)
		end
	end
	if not present then
		return
	end

	bodies = { model :: Instance }
	for _, lamp in HouseService.Lamps() do
		table.insert(bodies, lamp.light.Parent :: Instance) -- a lamp does not stand in its own light
	end
	for _, player in Players:GetPlayers() do
		if player.Character then
			table.insert(bodies, player.Character)
		end
	end
	if now >= aroundAt then
		aroundAt = now + 0.5
		survey(living)
	end
	for _, body in living do
		shed(body)
	end
	b.position, b.facing = root.Position, flat(root.CFrame.LookVector).Unit
	b.atSafe = false
	for _, away in { Vector3.xAxis, -Vector3.xAxis, Vector3.zAxis, -Vector3.zAxis } do
		b.atSafe = b.atSafe or MournerService.Safe(root.Position + away * 8)
	end
	forget(b, living, now)
	look(b, now, living)
	notices(b, now)
	local before = b.state
	local strike = Brain.Tick(b, now)
	tendHand(b)
	attend(b, now, dt)
	for _, cue in Brain.TakeCues(b) do
		send(cue.player, cue.kind, cue.entry)
		if cue.kind == "Windup" and b.attack then
			struck = { id = b.attack.id, character = (cue.player :: Player).Character }
			nav = newNav()
		end
	end
	if strike then
		local player = strike.target :: Player
		local result = resolve(strike)
		record(b, player, result, strike.cue, "open", now)
		send(player, "Struck", nil)
		if result == "hit" then
			kill(b, player, now)
		end
		stop()
	end
	watchScene(b, now)
	if b.state ~= before then
		note({ what = "state", from = before, to = b.state, target = b.target and (b.target :: Player).Name })
	end
	if (b.state == "Routine" and b.stayUntil ~= nil) or b.state == "Hunt" then
		stranded = 0 -- she got somewhere
	end
	rescue(living)

	working = if b.attack or root.Anchored then nil else doorway(b, now)
	if not b.attack and not root.Anchored then
		if working then
			humanoid:MoveTo(root.Position)
			nav.checkFrom = nil -- standing on purpose is not "stuck"
		else
			local c = call
			local goal = if c and c.stage == "Walk"
				then HidingService.Point(c.closet, 0, Mourner.Closet.Stand) + Vector3.new(0, 3, 0)
				elseif stands(b, now) then nil
				else b.goal
			if nav.waypoints and not nav.checkFrom then
				nav.checkAt, nav.checkFrom = now + Mourner.StuckWindow, root.Position
			end
			if c and c.stage == "Walk" then
				b.speed, b.arrive = Mourner.Speed.Approach, ARRIVED
			end
			navigate(b, goal, now)
		end
	end
	local near = math.huge
	for _, body in living do
		near = math.min(near, (body.Position - root.Position).Magnitude)
	end
	local scene = b.scene
	Voice.Tick(voice, {
		state = b.state,
		errand = b.errand and b.errand.name,
		standing = b.stayUntil ~= nil,
		looks = b.lookUntil ~= nil,
		scene = scene and scene.name,
		last = scene ~= nil and b.beat == #scene.beats,
		guarded = scene ~= nil and scene.guarded == true,
		songs = b.songs,
		near = near,
	}, now)
	publish(b)
end

-- RoundService, a new expedition: a new evening. Never yields.
function MournerService.Reset(given: number)
	if not model then
		return
	end
	local b = brain
	if b then
		cueSeq = b.warnings.seq
		if present then
			vanish(b, os.clock())
		end
	end
	rng = Random.new(given)
	local new = Brain.new(Mourner, Random.new(given + 1), errands, places, errands[1].stops[1].position, tidies)
	new.warnings.seq = cueSeq
	brain = new
	stranded, sung, waitedAt = 0, 0, -math.huge
	voice, spoken = Voice.new(), 0
	model:SetAttribute("Line", nil)
	table.clear(around)
	table.clear(log)
	print(`[Mourner] seed {given}`)
end

local function snapshot(): any
	local b = brain
	if not b then
		return { Present = false }
	end
	local people = {}
	for player, person in b.people do
		people[(player :: Player).Name] =
			{ Certainty = person.certainty, Rate = person.rate, Distance = person.distance }
	end
	return {
		Present = present,
		State = b.state,
		Errand = b.errand and b.errand.name,
		Stop = b.stop,
		Staying = b.stayUntil ~= nil,
		Target = b.target and (b.target :: Player).Name,
		Closet = b.closet,
		Stage = call and call.stage,
		Visit = call and call.visit and { Phase = call.visit.phase, Side = call.visit.side, Looks = call.visit.looks },
		Hums = b.hums,
		Speed = b.speed,
		Goal = b.goal,
		Position = root.Position,
		Gaze = gaze,
		Waypoints = if nav.waypoints then #nav.waypoints else 0,
		Index = nav.index,
		People = people,
		Sides = sidesOf,
		Around = around[Players:GetPlayers()[1]],
		Door = HouseService.DoorState(),
		Chore = b.chore and b.chore.kind,
		Scene = b.scene and b.scene.name,
		Beat = b.beat,
		Pending = b.pending ~= nil,
		Committed = b.committed,
		Below = b.below ~= nil,
		Rounds = b.rounds,
		Waiting = b.waitUntil ~= nil,
		Guesses = b.guesses,
		Happened = b.happened,
		Says = voice.line,
		Said = voice.at,
		Cost = cost,
		Log = log,
		Now = os.clock(),
	}
end

local function test(command: string?, arg: any): any
	local b = brain
	if not b then
		return snapshot()
	end
	if command == "Place" then -- { floor point, direction }: she stands there, calm, for 3 seconds
		endCall(b)
		put(arg[1] + Vector3.new(0, STAND, 0), arg[2])
		for player in table.clone(b.people) do
			Brain.Drop(b, player, os.clock())
		end
		table.clear(b.watched)
		table.clear(b.spared)
		b.position, b.state, b.errand, b.stayUntil = root.Position, "Routine", nil, nil
		b.goal, b.look, b.restUntil = nil, root.Position + arg[2] * 10, os.clock() + 3
		b.scene = nil
	elseif command == "Errand" then -- its name: she sets out now
		for _, errand in errands do
			if errand.name == arg then
				b.errand, b.stop, b.stayUntil = errand, 1, nil
			end
		end
	elseif command == "Walk" then -- a floor point: she searches there
		b.search, b.state, b.searchUntil, b.lookUntil = { arg }, "Search", os.clock() + 120, nil
	elseif command == "MovePlayer" then -- { player, CFrame }
		local character = arg[1].Character
		if character then
			NoiseService.Reset(arg[1])
			character:PivotTo(arg[2])
		end
	elseif command == "Enter" then -- { player, closet name }: every rule but reach
		return HidingService.Enter(arg[1], HidingService.All()[arg[2]])
	elseif command == "Door" then -- as if this player used its prompt
		HouseService.Use(arg)
	elseif command == "Leave" then
		return HidingService.Leave(arg)
	elseif command == "Want" then -- { player, direction, fast, leaning }: as ClosetMove would set it
		local closet, phase = HidingService.Of(arg[1])
		if closet and phase == "In" then
			local body = (closet.occupant :: HidingService.Occupant).body
			body.direction, body.fast, body.leaning = arg[2], arg[3], arg[4]
		end
		return nil
	elseif command == "Rail" then -- a copy of the body of somebody behind a shut door
		local closet, phase = HidingService.Of(arg)
		return if closet and phase == "In" then (closet.occupant :: HidingService.Occupant).body else nil
	elseif command == "Watched" then -- { player, closet name }: as if she had seen them go in
		Brain.See(b, arg[1], (arg[1].Character :: Model):GetPivot().Position, 0, os.clock())
		b.people[arg[1]].certainty = 1
		Brain.Entered(b, arg[1], arg[2], os.clock())
	elseif command == "Set" then -- { key of Config/Mourner, value }: to compare variants within one session
		(Mourner :: any)[arg[1]] = arg[2]
	elseif command == "Clear" then
		table.clear(log)
	end
	return snapshot()
end

-- The trial: players begin in front of that closet, are never noticed in the open, and whoever steps into any closet has
-- been seen doing it by her, nine studs away. Everything behind the door is the real thing.
local begun: { [Player]: Model } = {}
local visited: { [Player]: number } = {}
local function tryCoats()
	for _, player in Players:GetPlayers() do
		local character = CharacterService.GetAlive(player)
		local start = HidingService.All()[trial :: string]
		if character and start and begun[player] ~= character and RoundState.CanAct(player) then
			begun[player] = character
			local at = HidingService.Point(start, 0, 5) + Vector3.new(0, 3, 0)
			test("MovePlayer", { player, CFrame.lookAlong(at, -start.inside.CFrame.LookVector) })
		end
		local closet, phase = HidingService.Of(player)
		if closet and phase == "In" and present then
			local since = (closet.occupant :: HidingService.Occupant).since
			if visited[player] ~= since then
				visited[player] = since
				local at, floor = HidingService.Point(closet, 0, 9), closet.floor
				test("Place", { Vector3.new(at.X, floor, at.Z), -closet.inside.CFrame.LookVector })
				test("Watched", { player, closet.name })
			end
		end
	end
end

function MournerService.Init()
	local night = HouseService.Night()
	if not night then
		return
	end
	template = (ServerStorage:FindFirstChild("M8Night") :: Instance):FindFirstChild("Mourner") :: Model
	for _, zone in (night:FindFirstChild("Safe") :: Instance):GetChildren() do
		table.insert(safes, zone :: BasePart)
	end
	-- Points are kept 3 studs above the floor, where a root is.
	for _, folder in (night:FindFirstChild("Errands") :: Instance):GetChildren() do
		assert(Mourner.Errands[folder.Name], `MournerService: Config/Mourner Errands has no {folder.Name}`)
		local errand: Brain.Errand = { name = folder.Name, stops = {} }
		for i = 1, #folder:GetChildren() do
			local at = folder:FindFirstChild(tostring(i)) :: BasePart
			errand.stops[i] = { position = at.Position + Vector3.new(0, 2.5, 0), facing = at.CFrame.LookVector }
		end
		table.insert(errands, errand)
	end
	table.sort(errands, function(x, y)
		return x.name < y.name
	end)
	local names = (night:FindFirstChild("Places") :: Instance):GetChildren()
	table.sort(names, function(x, y)
		return x.Name < y.Name
	end)
	local dining = Vector3.zero
	for _, place in names do
		table.insert(places, (place :: BasePart).Position + Vector3.new(0, 2.5, 0))
		if place.Name == "Dining" then
			dining = places[#places]
		end
		bottom = math.min(bottom, (place :: BasePart).Position.Y - 10)
	end

	-- Chores: where she stands, at a root's height, and what she turns to.
	local things: any = night:FindFirstChild("Things")
	assert(things, "MournerService: rerun places/recovery/M8_C1A_Patch.luau")
	local level = dining.Y
	local function beside(at: Vector3, x: number, z: number): Vector3
		return Vector3.new(at.X + x, level, at.Z + z)
	end
	local far = Mourner.Notices
	local seat, switch = things.Chair.Seat.Position, things.DiningSwitch.Position
	tidies = {
		{ kind = "chair", room = dining, position = beside(seat, far.ChairStand, 0), look = seat },
		{ kind = "lamp", room = dining, position = beside(switch, 0, -far.SwitchStand), look = switch },
	}
	local within: { Vector3 } = {} -- the rooms of the ground floor: after an event she does not go out again
	for _, place in places do
		local roof = workspace:Raycast(place, Vector3.new(0, 16, 0))
		if HouseService.DoorSide(place) < 0 and roof and math.abs(place.Y - level) < 1 then
			table.insert(within, place)
		end
	end
	local door = HouseService.DoorAt()
	doorChore = { kind = "door", position = beside(door, -far.DoorStand, 0), look = door, places = within }
	for _, errand in errands do
		if errand.name == "cabinet" then
			local at = errand.stops[1].position
			photographChore = { kind = "photograph", position = at, look = PhotographService.Place(), places = within }
		end
	end

	local m = template:Clone()
	humanoid = m:FindFirstChildOfClass("Humanoid") :: Humanoid
	root = m.PrimaryPart :: BasePart
	humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, false)
	humanoid:SetStateEnabled(Enum.HumanoidStateType.Climbing, false)
	model = m
	HouseService.Body = function(): Vector3?
		return if present then root.Position else nil
	end

	local room = OverlapParams.new()
	room.FilterType = Enum.RaycastFilterType.Include
	room.FilterDescendantsInstances = { workspace:WaitForChild("M8Blockout"), workspace:WaitForChild("Facility") }
	room.RespectCanCollide = true
	for name, closet in HidingService.All() do
		local sides: { Coats.Side } = {}
		for _, where in { "Left", "Middle", "Right" } :: { Coats.Side } do
			local at = stoop(closet, Coats.Eye(where, closet.width, Mourner.Coats), 0) * CFrame.new(0, 0.6, 0)
			if #workspace:GetPartBoundsInBox(at, Vector3.new(2, 7.4, 1.4), room) == 0 then
				table.insert(sides, where)
			end
		end
		sidesOf[name] = if #sides > 0 then sides else { "Middle" :: Coats.Side }
	end

	cueRemote = Remote.Send("MournerCue")
	Remote.Listen("CueShown", Mourner.AnswerRate, {
		function(value: any): boolean
			return type(value) == "number" and value == value and value % 1 == 0 and value > 0 and value < 2 ^ 31
		end,
	}, function(player: Player, id: number): string?
		local b = brain
		return if b then Brain.Answer(b, player, id, os.clock()) else "unknown"
	end)
	Players.PlayerRemoving:Connect(function(player: Player)
		local b = brain
		if b then
			Brain.Drop(b, player, os.clock())
		end
		entering[player], around[player] = nil, nil
	end)
	if IS_STUDIO then
		local hook = Instance.new("BindableFunction")
		hook.Name = "MournerTest"
		hook.OnInvoke = test
		hook.Parent = ServerStorage
		local name = ServerStorage:GetAttribute("CoatsTest")
		trial = if type(name) == "string" and HidingService.All()[name] then name else nil
	end
end

function MournerService.Start()
	if not model then
		return
	end
	RunService.Heartbeat:Connect(move)
	last = os.clock()
	while true do
		task.wait(Mourner.TickInterval)
		local began = os.clock()
		local ok, err = pcall(step, began)
		if ok and trial then
			tryCoats()
		end
		local spent = os.clock() - began
		cost.steps += 1
		cost.total += spent
		cost.most = math.max(cost.most, spent)
		if not ok then
			cost.failed += 1
			warn(`[Mourner] tick failed: {err}`)
		end
	end
end

return MournerService
