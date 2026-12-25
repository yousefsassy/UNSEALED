--!strict
-- The Mourner's decisions (pure: no Instances, no clock of its own, no position she did not see). Spec:
-- tests/MournerBrain.spec. Values: Config/Mourner. MournerService feeds it what she sees and calls Tick; it reads back
-- goal, speed, look, hums, cues and strikes. She shares nothing with ListenerBrain: he hears, she sees.
--
-- She is waiting for her husband, not searching for players: Routine walks her errands. One activity at a time:
--   Routine -> Alerted (stops, silent, turns to a player or a light) -> Approach -> Search -> Return -> Routine
--   Routine | Return -> Tend (the door left open, the photograph missing) -> Search the first time, else Return
--   Search -> Tend (a room without anybody: chair, lamp; once each) -> Search
--   Alerted | Approach | Search -> Hunt (certain of a body) -> Search | Closet (she saw them hide) | Watch (safe place)
--   Scene: beats in a fixed order, given by the service (src/server/Scenes). Never begins during a hunt or at a closet.
-- A stronger activity drops the weaker one; nothing is queued.
--
-- Recognition is the one guarded scene, and the one exception to both (#094): it may begin during a hunt, a search or at
-- a closet, and it waits for one thing only, a blow already committed. Committed is a blow from its last cue on: Windup in
-- the open, Final in a closet. That blow keeps its ordinary result. Nothing ends the scene but its own time limits.
--
-- Rules that must hold:
--   * Only a body she sees fills certainty, and only certainty starts a hunt. A light makes her curious, never more.
--   * Pursuit goes to the last seen position. Hiding is known only as "I saw this person go in there" (Entered).
--   * Whoever she hunts comes before a closet: somebody else hiding in her sight takes her off nobody, or going in and out
--     would buy the hunted one a new warning every time. That closet is next, once she has lost the one she is after.
--   * Before any strike on a player: a Warning cue to that player that is due (src/server/Warnings), then a Windup cue that
--     is due. A new target always gets a new Warning. The Warning ends with the activity it belongs to.
--   * Once she winds up, the target is fixed.
--   * Somebody she sees and cannot get to (Unreachable in a hunt) is one long look with one warning, never a string of them:
--     she stands below, then leaves them alone up there until they come away from it.
--   * Going round in circles she knows only by where she saw one person, until she is calm again (circled). She may then stay
--     where she last saw them and look back the way she came, once in a hunt, and be wrong.
--   * Humming means only that she is hunting nobody now.
local Warnings = require(script.Parent.Warnings)

export type State =
	"Routine"
	| "Alerted"
	| "Approach"
	| "Search"
	| "Hunt"
	| "Closet"
	| "Watch"
	| "Return"
	| "Tend"
	| "Scene"
export type Stop = { position: Vector3, facing: Vector3 }
export type Errand = { name: string, stops: { Stop } }
-- Something she sets right by hand. room: the search place it belongs to; otherwise places: the ones she searches after it.
export type Chore = { kind: string, position: Vector3, look: Vector3, room: Vector3?, places: { Vector3 }? }
-- heading: the way they were going when she last saw them move.
export type Person = {
	certainty: number,
	rate: number,
	position: Vector3,
	heading: Vector3,
	seenAt: number,
	distance: number,
}
export type Attack = { id: number, target: any, facing: Vector3, cue: Warnings.Entry }
export type Cue = { kind: string, player: any, entry: Warnings.Entry? }
-- One beat. Walk: to `at`. Wait: for `time`. Hand: turns to `look`, does `hand`, stands there for `time`. Each has an end:
-- limit is the most a Walk or a Hand may take.
export type Beat = {
	kind: "Walk" | "Wait" | "Hand",
	at: Vector3?,
	speed: number?,
	time: number?,
	limit: number?,
	hand: string?,
	look: Vector3?, -- where she looks; her body turns there too, unless `face`
	glance: Vector3?, -- the same from where she stands now: studs to her right, up from her root, ahead. Her body stays
	face: Vector3?,
	turn: number?, -- degrees per second
	slide: Vector3?, -- a step towards it without turning round
	hum: { number | false }?, -- she begins this
	again: number?, -- and once more after so many seconds, for as long as the beat lasts
	heeds: boolean?, -- a light she sees now brings her
}
-- guarded: see above. curious: ordinary eyes, whoever she notices ends it; otherwise only somebody she is certain of.
export type Scene = { name: string, beats: { Beat }, most: number, guarded: boolean?, curious: boolean? }

local Brain = {}

local function flat(v: Vector3): Vector3
	return Vector3.new(v.X, 0, v.Z)
end

function Brain.new(
	config: any,
	rng: Random,
	errands: { Errand },
	places: { Vector3 },
	position: Vector3,
	tidies: { Chore }?
)
	return {
		config = config,
		rng = rng,
		errands = errands,
		places = places,
		position = position,
		facing = Vector3.new(0, 0, -1),
		warnings = Warnings.new(config.Cues, config.Allowance),
		state = "Return" :: State,
		since = 0,
		last = nil :: number?, -- time of the previous tick
		-- What the body should do.
		goal = nil :: Vector3?,
		arrive = config.ArriveDistance,
		speed = 0,
		look = nil :: Vector3?, -- a place to turn to; nil: ahead
		hums = true,
		cues = {} :: { Cue },
		-- What she knows.
		people = {} :: { [any]: Person },
		hiding = {} :: { [any]: string }, -- player -> closet she saw them enter
		later = nil :: any?, -- the one of them who hid while she was after somebody else
		watched = {} :: { [any]: number }, -- how often, in this hunt
		lights = {} :: { { position: Vector3, at: number } },
		-- What she is doing.
		errand = nil :: Errand?,
		stop = 0,
		stayUntil = nil :: number?,
		quietUntil = 0,
		visited = {} :: { [string]: number },
		attention = nil :: any?, -- the player she turned to
		interest = nil :: Vector3?, -- where that was, or a light
		lightClose = false,
		warning = nil :: Warnings.Entry?, -- to `attention` or `target`
		target = nil :: any?,
		seenFor = 0, -- seconds of sight while hunting, for her speed
		below = nil :: Vector3?, -- where the target was when no way led to them
		belowFor = 0,
		spared = {} :: { [any]: Vector3 }, -- left alone there
		chased = nil :: any?, -- whom she was after since she was last calm
		trail = {} :: { Vector3 }, -- where she saw them since
		rounds = 0, -- over the same places, since she last waited
		waitUntil = nil :: number?, -- for them to come round
		waitLook = nil :: Vector3?,
		atSafe = false, -- set by the service: beside a place she does not enter. There she never waits for anybody
		waited = false, -- once in a hunt
		guesses = { right = 0, wrong = 0 }, -- did they
		switchedAt = -math.huge,
		attack = nil :: Attack?,
		attacks = 0,
		restUntil = 0,
		closet = nil :: string?,
		search = {} :: { Vector3 },
		searchUntil = 0,
		lookUntil = nil :: number?,
		tidies = tidies or {},
		happened = {} :: { [string]: boolean }, -- events of this run, by kind of chore
		chore = nil :: Chore?,
		event = false, -- the chore is one
		work = nil :: string?, -- what her hand should do now; the service clears it once done
		worked = false,
		paused = nil :: number?, -- the stay at the cabinet in which she already fell silent
		-- Scenes.
		scene = nil :: Scene?,
		beat = 0,
		beatAt = nil :: number?, -- since when; nil: it is about to begin
		face = nil :: Vector3?, -- what her body turns to, when it is not where she looks
		turn = nil :: number?,
		slide = nil :: Vector3?,
		song = nil :: { number | false }?, -- the last thing she began to hum
		songs = 0, -- how many so far
		songAt = 0,
		pending = nil :: Scene?, -- recognition, behind a committed blow
		committed = false, -- set by the service: her last cue at a closet is out
		blindUntil = 0,
	}
end

export type Brain = typeof(Brain.new(nil, Random.new(), {}, {}, Vector3.zero))

local function closeWarning(b: Brain)
	local warning = b.warning
	if warning then
		Warnings.Close(b.warnings, warning)
		table.insert(b.cues, { kind = "Clear", player = warning.player })
		b.warning = nil
	end
end

-- She turns to `player`: they are told, and only their own answer starts the clock.
local function warn(b: Brain, player: any, now: number)
	if b.warning and b.warning.player == player then
		return
	end
	closeWarning(b)
	b.warning = Warnings.Send(b.warnings, "Warning", player, now)
	table.insert(b.cues, { kind = "Warning", player = player, entry = b.warning })
end

local function endAttack(b: Brain)
	if b.attack then
		Warnings.Close(b.warnings, b.attack.cue)
		b.attack = nil
	end
end

-- Somebody else, or nobody any more: what she learned of the last one's way counts no more.
local function chase(b: Brain, player: any?)
	b.below, b.waitUntil, b.waited = nil, nil, false
	if player ~= b.chased then
		b.chased, b.rounds, b.belowFor = player, 0, 0
		table.clear(b.trail)
	end
end

local function enter(b: Brain, state: State, now: number)
	b.state, b.since = state, now
	b.goal, b.speed, b.look, b.lookUntil = nil, 0, nil, nil
	b.arrive = b.config.ArriveDistance
	b.hums = state == "Routine" or state == "Return"
	if state ~= "Closet" then
		b.closet = nil
	end
	b.chore, b.work, b.worked, b.event = nil, nil, false, false
	b.scene, b.beatAt, b.face, b.turn, b.slide = nil, nil, nil, nil, nil
	if state ~= "Hunt" and state ~= "Closet" then
		endAttack(b)
		b.target = nil
	end
end

-- Back to her evening. Everything about a finished hunt is forgotten.
local function calm(b: Brain, now: number)
	closeWarning(b)
	b.attention, b.interest = nil, nil
	table.clear(b.hiding)
	table.clear(b.watched)
	chase(b, nil)
	enter(b, "Return", now)
end

local function startSearch(b: Brain, centre: Vector3, count: number, now: number, among: { Vector3 }?)
	closeWarning(b)
	b.attention = nil
	enter(b, "Search", now)
	b.interest = centre
	b.searchUntil = now + b.config.SearchTime
	local near: { { position: Vector3, order: number } } = {}
	for _, place in among or b.places do
		local away = flat(place - centre).Magnitude
		if away <= b.config.SearchReach and math.abs(place.Y - centre.Y) < 8 then
			table.insert(near, { position = place, order = away * b.rng:NextNumber(0.6, 1.4) })
		end
	end
	table.sort(near, function(x, y)
		return x.order < y.order
	end)
	b.search = { centre }
	for i = 1, math.min(count, #near) do
		table.insert(b.search, near[i].position)
	end
end

local function startHunt(b: Brain, player: any, now: number)
	local person = b.people[player]
	enter(b, "Hunt", now)
	chase(b, player)
	b.target, b.attention, b.later = player, nil, nil
	b.switchedAt = now
	b.interest = person.position
	b.watched[player] = b.watched[player] or 0
	warn(b, player, now)
end

local function startCloset(b: Brain, player: any, closet: string, now: number)
	enter(b, "Closet", now)
	b.target, b.closet, b.attention = player, closet, nil
	b.speed = b.config.Speed.Approach
	b.watched[player] = (b.watched[player] or 0) + 1
	warn(b, player, now)
end

-- The one she was after is lost.
local function lose(b: Brain, centre: Vector3, now: number)
	local closet = b.later and b.hiding[b.later]
	if closet then
		startCloset(b, b.later, closet, now)
	else
		startSearch(b, centre, b.config.SearchPlaces, now)
	end
end

-- Scenes ----------------------------------------------------------------------------------------------------------------

local function play(b: Brain, scene: Scene, now: number)
	closeWarning(b)
	b.attention, b.interest, b.later = nil, nil, nil
	chase(b, nil)
	if scene.guarded then -- she forgets everybody
		table.clear(b.people)
		table.clear(b.hiding)
		table.clear(b.watched)
		table.clear(b.spared)
		b.seenFor = 0
	end
	enter(b, "Scene", now)
	b.scene, b.beat = scene, 1
end

-- A scene anybody may break. False: she has something stronger to do. Nothing waits for its turn.
function Brain.Begin(b: Brain, scene: Scene, now: number): boolean
	if b.attack or b.pending or b.state == "Hunt" or b.state == "Closet" or b.state == "Scene" then
		return false
	end
	play(b, scene, now)
	return true
end

-- Whatever she is doing. It begins with the next Tick, or with the one after a committed blow has been judged.
function Brain.Recognise(b: Brain, scene: Scene)
	b.pending = scene
end

-- She leaves the world in the middle of anything.
function Brain.Leave(b: Brain, now: number)
	b.pending, b.committed = nil, false
	calm(b, now)
end

local function over(b: Brain, now: number)
	if (b.scene :: Scene).guarded then
		b.blindUntil = now + b.config.Scenes.Blind
	end
	calm(b, now)
end

-- Recognition is due and no blow is out: it begins with the next Tick.
local function recognising(b: Brain): boolean
	return b.pending ~= nil and not b.attack and not b.committed
end

-- She sees and collects nothing during recognition, in the tick before it and for a moment after it.
local function blind(b: Brain, now: number): boolean
	return recognising(b) or (b.scene ~= nil and b.scene.guarded == true) or now < b.blindUntil
end

-- Senses, called by the service before Tick ------------------------------------------------------------------------------

-- She sees this body now; rate: certainty per second (Sight).
function Brain.See(b: Brain, player: any, position: Vector3, rate: number, now: number)
	if blind(b, now) then
		return
	end
	local spared = b.spared[player]
	if spared then
		if (position - spared).Magnitude <= b.config.SparedWithin then
			return
		end
		b.spared[player] = nil
	end
	local person = b.people[player]
	if not person then
		person = { certainty = 0, rate = 0, position = position, heading = Vector3.zero, seenAt = now, distance = 0 }
		b.people[player] = person
	end
	local moved = flat(position - person.position)
	if moved.Magnitude > 0.5 then
		person.heading = moved.Unit
	end
	person.rate, person.position, person.seenAt = rate, position, now
	person.distance = (position - b.position).Magnitude
end

-- She sees a light burning at a place where she would not expect one.
function Brain.Light(b: Brain, position: Vector3, now: number)
	local again, known = false, false
	for index = #b.lights, 1, -1 do
		local light = b.lights[index]
		if now - light.at > b.config.LightMemory then
			table.remove(b.lights, index)
		elseif (light.position - position).Magnitude <= b.config.SamePlace then
			known = true
			again = now - light.at > b.config.LightLook + 2 -- not the visit it is part of
			if again then
				light.at = now
			end
		end
	end
	local beat = b.scene and b.scene.beats[b.beat]
	local heeds = beat ~= nil and beat.heeds == true
	if (known and not again) or not (b.state == "Routine" or b.state == "Return" or heeds) or blind(b, now) then
		return
	end
	if not known then
		table.insert(b.lights, { position = position, at = now })
	end
	b.attention, b.interest, b.lightClose = nil, position, again or heeds
	enter(b, "Alerted", now)
	b.look = position
end

-- Somebody at the piano answered wrongly: she comes and looks who it is, by her ordinary rules. A hunt goes on.
function Brain.Hear(b: Brain, from: Vector3, stand: Vector3, now: number)
	if b.attack or b.pending or b.state == "Hunt" or b.state == "Closet" or blind(b, now) then
		return
	end
	closeWarning(b)
	b.attention, b.interest, b.lightClose = nil, stand, true
	enter(b, "Alerted", now)
	b.look = from
end

local function tend(b: Brain, chore: Chore, event: boolean, now: number)
	enter(b, "Tend", now)
	b.chore, b.event = chore, event
	b.hums = not event and chore.room == nil
	b.arrive = 2.4 -- a path counts as walked 2 studs short of its end (Walker)
end

-- She sees that something is not as she left it: the door left open, or no photograph on the cabinet.
function Brain.Notice(b: Brain, chore: Chore, now: number)
	if b.state ~= "Routine" and b.state ~= "Return" or now < b.restUntil or recognising(b) then
		return
	elseif not b.happened[chore.kind] then
		b.happened[chore.kind] = true
		tend(b, chore, true, now)
	elseif chore.kind == "door" then
		tend(b, chore, false, now)
	elseif b.stayUntil and b.errand and b.errand.name == "cabinet" and b.paused ~= b.stayUntil then
		b.paused, b.quietUntil = b.stayUntil, now + b.config.Notices.Pause
	end
end

-- She watched this player go into a closet, from the opening of the door until it shut.
function Brain.Entered(b: Brain, player: any, closet: string, now: number)
	if blind(b, now) then
		return
	end
	b.hiding[player] = closet
	local person = b.people[player]
	if b.target == player or b.attention == player or (person and person.certainty >= b.config.Notice) then
		if b.state == "Hunt" and b.target ~= player then
			b.later = player
		else
			startCloset(b, player, closet, now)
		end
	end
end

-- Coats moved or a face showed at a closet she can see. It tells her somebody is in there.
function Brain.Disturbed(b: Brain, player: any, closet: string, now: number)
	if b.state == "Closet" or (b.state == "Hunt" and b.target ~= player) or b.state == "Watch" or blind(b, now) then
		return
	end
	b.hiding[player] = closet
	startCloset(b, player, closet, now)
end

-- The player left the closet. seen: in her view while the door was open.
function Brain.Left(b: Brain, player: any, seen: boolean, now: number)
	if seen then
		b.hiding[player] = nil
		if b.state == "Closet" and b.target == player and b.people[player] then
			-- The same hunt and the same warning go on.
			b.people[player].certainty = 1
			b.people[player].seenAt = now
			b.closet = nil
			b.state, b.since = "Hunt", now
			b.interest = b.people[player].position
		end
	end
end

-- The closet confrontation or the empty closet is over; she knows nothing more about it.
function Brain.ClosetDone(b: Brain, now: number)
	local player = b.target
	if player ~= nil then
		b.hiding[player] = nil
		if b.people[player] then
			b.people[player].certainty = 0
		end
	end
	startSearch(b, b.position, 1, now)
end

-- Somebody else is in there, unseen: she stops before it, leaves it shut and searches the room.
function Brain.ClosetWrong(b: Brain, now: number)
	Brain.ClosetDone(b, now)
end

-- A hunted player reached a place she does not enter.
function Brain.Safe(b: Brain, player: any, position: Vector3, now: number)
	if b.target ~= player then
		return
	end
	local person = b.people[player]
	closeWarning(b)
	enter(b, "Watch", now)
	b.interest, b.look = position, position
	if person then
		person.certainty = 0
	end
end

-- Dead, gone, or no longer above ground: she keeps nothing about them.
function Brain.Drop(b: Brain, player: any, now: number)
	b.people[player], b.hiding[player], b.watched[player], b.spared[player] = nil, nil, nil, nil
	if b.warning and b.warning.player == player then
		closeWarning(b)
	end
	Warnings.Forget(b.warnings, player)
	if b.attack and b.attack.target == player then
		b.attack = nil
	end
	if b.target == player or b.attention == player then
		calm(b, now)
	end
end

function Brain.Killed(b: Brain, player: any, now: number)
	Brain.Drop(b, player, now)
	calm(b, now)
	b.hums = false
	b.restUntil = now + b.config.AfterKill
end

function Brain.Answer(b: Brain, player: any, id: number, now: number): string?
	return Warnings.Answer(b.warnings, player, id, now)
end

-- The service cannot get her to b.goal.
function Brain.Unreachable(b: Brain, now: number)
	if b.state == "Routine" or b.state == "Return" then
		if b.errand then
			b.visited[b.errand.name] = now
		end
		b.errand = nil
	elseif b.state == "Search" then
		table.remove(b.search, 1)
	elseif b.scene and b.scene.guarded then
		b.beat, b.beatAt = b.beat + 1, nil -- the rest of it still happens
	elseif b.state == "Closet" then
		Brain.ClosetDone(b, now)
	elseif b.state == "Hunt" then
		local person = b.people[b.target]
		if person and now - person.seenAt <= b.config.LoseAfter then
			b.below = person.position
		else
			lose(b, b.position, now)
		end
	else
		calm(b, now)
	end
end

-- Decisions --------------------------------------------------------------------------------------------------------------

local function arrived(b: Brain): boolean
	local goal = b.goal
	if not goal or flat(goal - b.position).Magnitude > b.arrive then
		return false
	end
	-- A light seen from outside may burn on another floor: she looks up at it.
	return b.arrive >= b.config.LightDistance or math.abs(goal.Y - b.position.Y) < 8
end

local function chooseErrand(b: Brain, now: number): Errand
	local total, weights = 0, {}
	for i, errand in b.errands do
		local waited = math.min(now - (b.visited[errand.name] or now - 120), 120)
		local fresh = if b.errand and b.errand.name == errand.name and #b.errands > 1 then 0 else 1
		weights[i] = b.config.Errands[errand.name].Weight * (10 + math.max(waited, 0)) * fresh
		total += weights[i]
	end
	local pick = b.rng:NextNumber(0, total)
	for i, errand in b.errands do
		pick -= weights[i]
		if pick <= 0 and weights[i] > 0 then
			return errand
		end
	end
	return b.errands[1]
end

local function routine(b: Brain, now: number)
	if now < b.restUntil then
		b.goal, b.speed = nil, 0
		return
	end
	b.hums = now >= b.quietUntil
	local errand = b.errand
	if not errand or b.stop > #errand.stops then
		errand = chooseErrand(b, now)
		b.errand, b.stop, b.stayUntil = errand, 1, nil
	end
	local plan = b.config.Errands[(errand :: Errand).name]
	local stop = (errand :: Errand).stops[b.stop]
	b.goal, b.speed, b.look = stop.position, b.config.Speed.Walk, nil
	if not b.stayUntil then
		if not arrived(b) then
			return
		end
		b.state = "Routine"
		b.stayUntil = now + b.rng:NextNumber(plan.Stay[1], plan.Stay[2])
		if plan.Silent and b.config.SilentErrands then -- she listens for him
			b.quietUntil = now + b.rng:NextNumber(b.config.SilentTime[1], b.config.SilentTime[2])
		end
	end
	b.goal, b.speed = nil, 0
	b.look = stop.position + stop.facing * 10
	if now >= b.stayUntil :: number then
		b.visited[(errand :: Errand).name] = now
		b.stop += 1
		b.stayUntil = nil
	end
end

-- Out of sight she slows down little by little, through a short search too: a corner must not save anybody by itself.
local function fade(b: Brain, dt: number)
	b.seenFor = if b.config.FadeSpeed then math.max(0, b.seenFor - 2 * dt) else 0
end

local function speedInHunt(b: Brain): number
	local speed = b.config.Speed
	return speed.Hunt + (speed.HuntMost - speed.Hunt) * math.clamp(b.seenFor / speed.HuntRise, 0, 1)
end

-- She sees them where she saw them before, and the way since then goes round something: it encloses an area, upright too
-- (up one staircase and down the other). Dodging to and fro does not.
local function circled(b: Brain, here: Vector3): boolean
	local trail = b.trail
	if #trail > 0 and (here - trail[#trail]).Magnitude < 3 then
		return false
	end
	local area, after = Vector3.zero, Vector3.zero
	for i = #trail, 1, -1 do
		local point = trail[i] - here
		area += after:Cross(point) / 2
		after = point
		if point.Magnitude < 4 and area.Magnitude > b.config.CircleArea then
			table.clear(trail)
			return true
		end
	end
	table.insert(trail, here)
	return false
end

-- Whether a blow from here could reach them at all. She never reaches for somebody she cannot get.
local function near(b: Brain, position: Vector3): boolean
	local offset = position - b.position
	return flat(offset).Magnitude <= b.config.AttackTrigger and math.abs(offset.Y) <= b.config.StrikeVertical
end

local function hunt(b: Brain, now: number, dt: number)
	local config = b.config
	local person = b.people[b.target]
	if not person then
		calm(b, now)
		return
	end
	local unseen = now - person.seenAt
	b.interest = person.position -- the last place she saw them, in the middle of a blow too
	if unseen <= 0 then
		b.seenFor += dt
	elseif unseen > config.LoseAfter then
		fade(b, dt)
	end
	b.speed = speedInHunt(b)
	b.goal = b.interest
	-- Out of sight she looks the way they were going, or somebody who runs round her would leave her staring at a spot.
	b.look = person.position + (if unseen > 0 then person.heading * config.LookAhead else Vector3.zero)

	-- Somebody else, seen, certain and clearly closer, or anywhere when she cannot get to this one. Their own warning
	-- starts from nothing.
	if now - b.switchedAt >= config.SwitchLock then
		local best, distance = nil, if b.below then math.huge else person.distance * config.SwitchCloser
		for other, seen in b.people do
			if other ~= b.target and seen.certainty >= 1 and now - seen.seenAt <= 0 and seen.distance < distance then
				best, distance = other, seen.distance
			end
		end
		if best ~= nil then
			b.target, b.switchedAt = best, now
			chase(b, best)
			b.interest = b.people[best].position
			b.watched[best] = b.watched[best] or 0
			warn(b, best, now)
			return
		end
	end

	if b.below then
		if (person.position - b.below).Magnitude > config.RepathDistance then
			b.below = nil -- perhaps there is a way now
		else
			b.goal, b.speed = nil, 0
			b.belowFor += if unseen <= 0 and not near(b, person.position) then dt else 0
			if b.belowFor >= config.BelowTime then
				b.spared[b.target], person.certainty = person.position, 0
				calm(b, now)
				return
			end
		end
	elseif unseen <= 0 and circled(b, person.position) then
		b.rounds += 1
	end
	local due = config.Circles > 0 and b.rounds >= config.Circles and not b.waited and not b.atSafe
	-- Round a tank or a shed she never gets to that place without a glimpse of them: there she stops on the way. Somebody
	-- who slips out of her view at arm's length runs round her, not round a thing: she turns after them.
	if due and unseen >= config.CircleLost and (arrived(b) or not near(b, person.position)) then
		b.waited, b.waitUntil, b.rounds = true, now + config.CircleWait, 0
		table.clear(b.trail)
		b.waitLook = b.position - b.facing * 10 -- they will come the way she did
	end
	if b.waitUntil then
		if unseen <= 0 then
			b.waitUntil = nil
			b.guesses.right += 1
		elseif now >= b.waitUntil then
			b.waitUntil = nil
			b.guesses.wrong += 1
			lose(b, b.interest :: Vector3, now)
			return
		else
			b.goal, b.speed, b.look = nil, 0, b.waitLook
			return
		end
	end

	if unseen > config.LoseAfter and (b.below or arrived(b)) or unseen > config.HuntMemory then
		lose(b, b.interest :: Vector3, now)
		return
	end
	local warning = b.warning
	if unseen <= 0 and near(b, person.position) and now >= b.restUntil and warning and now >= warning.due then
		b.attacks += 1
		local offset = flat(person.position - b.position)
		b.attack = {
			id = b.attacks,
			target = b.target,
			facing = if offset.Magnitude > 1e-3 then offset.Unit else b.facing,
			cue = Warnings.Send(b.warnings, "Windup", b.target, now),
		}
		table.insert(b.cues, { kind = "Windup", player = b.target, entry = (b.attack :: Attack).cue })
	end
end

-- She turns to whoever she has noticed most.
local function notice(b: Brain, now: number): boolean
	local best, most = nil, b.config.Notice
	for player, person in b.people do
		if person.certainty >= most and now - person.seenAt <= 0 then
			best, most = player, person.certainty
		end
	end
	if best == nil then
		return false
	end
	if most >= 1 then
		startHunt(b, best, now)
		return true
	end
	if b.attention ~= best then
		enter(b, "Alerted", now)
		b.attention = best
		warn(b, best, now)
	end
	b.interest, b.look = b.people[best].position, b.people[best].position
	return b.state == "Alerted"
end

-- The next thing to set right in the room she has just searched.
local function untidy(b: Brain, room: Vector3): Chore?
	for _, chore in b.tidies do
		if chore.room == room and not b.happened[chore.kind] then
			return chore
		end
	end
	return nil
end

local function tending(b: Brain, now: number)
	local chore, notices = b.chore :: Chore, b.config.Notices
	if not b.lookUntil then
		b.goal, b.speed = chore.position, if b.event then b.config.Speed.Approach else b.config.Speed.Walk
		if not arrived(b) then
			return
		end
		b.lookUntil = now + notices.Turn + (if b.event then notices.Silent else notices.Hand)
		b.since = now
	end
	b.goal, b.speed, b.look = nil, 0, chore.look
	if not b.worked and now - b.since >= notices.Turn then
		b.work, b.worked = chore.kind, true
	end
	if now < b.lookUntil :: number then
		return
	elseif chore.room then
		b.happened[chore.kind] = true
		local more = untidy(b, chore.room)
		if more then
			tend(b, more, false, now)
		else
			enter(b, "Search", now)
		end
	elseif b.event then
		startSearch(b, chore.position, b.config.SearchPlaces, now, chore.places)
	else
		calm(b, now)
	end
end

local function search(b: Brain, now: number)
	local place = b.search[1]
	if not place or now >= b.searchUntil then
		calm(b, now)
		return
	end
	b.goal, b.speed, b.look = place, b.config.Speed.Search, nil
	if not b.lookUntil then
		if not arrived(b) then
			return
		end
		b.lookUntil = now + b.config.SearchLook
	end
	b.goal, b.speed = nil, 0
	-- She turns through the room once.
	local turned = 1 - (b.lookUntil - now) / b.config.SearchLook
	local angle = math.atan2(b.facing.X, b.facing.Z) + (if turned < 0.5 then 1.2 else -1.2)
	b.look = b.position + Vector3.new(math.sin(angle), 0, math.cos(angle)) * 10
	if now >= b.lookUntil :: number then
		table.remove(b.search, 1)
		b.lookUntil = nil
		local chore = untidy(b, place) -- nobody here, or she would have turned to them
		if chore then
			tend(b, chore, false, now)
		end
	end
end

local function act(b: Brain, now: number)
	local scene = b.scene :: Scene
	local beat = scene.beats[b.beat]
	if not beat or now - b.since >= scene.most then
		over(b, now)
		return
	end
	if not b.beatAt then
		b.beatAt, b.worked, b.chore = now, false, nil
		b.goal, b.speed, b.arrive = beat.at, beat.speed or 0, 2.4 -- as in `tend`
		b.look, b.face, b.turn, b.slide = beat.look, beat.face, beat.turn, beat.slide
		local glance = beat.glance
		if glance then
			local ahead = flat(b.facing).Unit
			local right = ahead:Cross(Vector3.yAxis)
			b.look = b.position + right * glance.X + Vector3.yAxis * glance.Y + ahead * glance.Z
			b.face = b.position + ahead * 10
		end
	end
	local since = b.beatAt :: number
	if beat.hum and (since == now or (beat.again and now - b.songAt >= beat.again)) then
		b.song, b.songs, b.songAt = beat.hum, b.songs + 1, now
	end
	local passed, time = now - since, beat.time or 0
	local done = passed >= time
	if beat.kind == "Walk" then
		done = arrived(b)
		if not done and passed >= beat.limit :: number then
			if not scene.guarded then
				over(b, now) -- she gives it up
				return
			end
			done = true
		end
	elseif beat.kind == "Hand" then
		local turn = b.config.Notices.Turn
		if not b.worked and passed >= turn then
			b.chore = { kind = beat.hand :: string, position = b.position, look = beat.look :: Vector3 }
			b.work, b.worked = beat.hand, true
		end
		done = b.worked and passed >= turn + time and (b.work == nil or passed >= beat.limit :: number)
	end
	if done then
		b.goal, b.speed, b.slide, b.work = nil, 0, nil, nil
		b.beat, b.beatAt = b.beat + 1, nil
	end
end

-- Every tick. Returns a finished attack for the service to judge, or nil.
function Brain.Tick(b: Brain, now: number): Attack?
	local dt = now - (b.last or now)
	b.last = now
	if recognising(b) then
		local scene = b.pending :: Scene
		b.pending = nil
		play(b, scene, now)
	end
	for player, person in b.people do
		if now - person.seenAt <= 0 then
			person.certainty = math.min(1, person.certainty + person.rate * dt)
		else
			person.certainty -= dt / b.config.Sight.Fade
			if person.certainty <= 0 and player ~= b.target then
				b.people[player] = nil
			end
		end
	end

	if b.state ~= "Hunt" and b.state ~= "Closet" then
		fade(b, dt)
	end

	local attack = b.attack
	if attack then
		if now < attack.cue.due then
			return nil -- committed: neither target nor activity changes
		end
		Warnings.Close(b.warnings, attack.cue)
		b.attack = nil
		b.restUntil = now + b.config.AttackCooldown
		return attack
	end

	local state = b.state
	if state == "Scene" and (b.scene :: Scene).guarded then
		act(b, now)
	elseif state == "Scene" and not (b.scene :: Scene).curious then
		for player, person in b.people do
			if person.certainty >= 1 and now - person.seenAt <= 0 then
				startHunt(b, player, now)
				return nil
			end
		end
		act(b, now)
	elseif state == "Hunt" then
		hunt(b, now, dt)
	elseif state == "Closet" then
		-- The service walks her there and runs the visit. A body she sees outside is stronger than a closet.
		for player, person in b.people do
			if player ~= b.target and person.certainty >= 1 and now - person.seenAt <= 0 then
				startHunt(b, player, now)
				break
			end
		end
	elseif not notice(b, now) then
		if state == "Watch" then
			if now - b.since >= b.config.SafeWatch then
				calm(b, now)
			end
		elseif state == "Alerted" then
			local person = if b.attention then b.people[b.attention] else nil
			if b.attention and (not person or person.certainty < b.config.LoseInterest) then
				calm(b, now) -- nothing there after all
			elseif now - b.since >= b.config.AlertTime then
				local interest, close = b.interest, b.attention ~= nil or b.lightClose
				enter(b, "Approach", now)
				b.goal, b.speed, b.look = interest, b.config.Speed.Approach, interest
				b.arrive = if close then b.config.ArriveDistance else b.config.LightDistance
			end
		elseif state == "Approach" then
			if b.lookUntil then
				if now >= b.lookUntil then
					calm(b, now)
				end
			elseif arrived(b) then
				b.goal, b.speed = nil, 0
				b.lookUntil = now + (if b.attention then b.config.LookTime else b.config.LightLook)
			end
		elseif state == "Search" then
			search(b, now)
		elseif state == "Tend" then
			tending(b, now)
		elseif state == "Scene" then
			act(b, now)
		else
			routine(b, now)
		end
	elseif state == "Alerted" and b.attention and now - b.since >= b.config.AlertTime then
		-- Still in view and not yet certain: she comes closer while she looks.
		b.goal, b.speed = b.interest, b.config.Speed.Approach
	end
	return nil
end

function Brain.TakeCues(b: Brain): { Cue }
	local cues = b.cues
	b.cues = {}
	return cues
end

return Brain
