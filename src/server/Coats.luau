--!strict
-- Between the Coats: a player on a wardrobe's rail, and her looking in (pure; time is explicit). Spec: tests/Coats.spec.
-- Values: Config/Mourner Coats. The body on the rail: Shared/Rail. Contract: docs/m8_c1a/ACCEPTANCE_NOTES_088B.md section 3.
-- Plan view of the inside: u runs along the rail (0: middle, positive: to the right of whoever stands inside looking
-- out), depth away from the door. She stands outside at one side, opens a gap in the middle of the door and parts the
-- coats behind it, so from the left she sees the right half of the inside, and the other way round (Rail.Zone).
-- Physical concealment decides: the body overlaps what she can see, or it does not. Swinging coats and a face at the slats
-- only give her a reason to look at a place. She never uses a position she did not see.
-- Everything she is about to do shows on her first (#089): her head turns to `attention` before she walks there; while she
-- looks in she moves her eye only for a reason (moving coats, a piece of somebody), slower than a slow step along the rail.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Rail = require(ReplicatedStorage.Shared.Rail)

local Coats = {}

export type Side = "Left" | "Middle" | "Right"
type Body = Rail.Body
export type Phase = "Step" | "Announced" | "Look" | "Final" | "Done"
export type Visit = {
	config: any,
	rng: Random,
	sides: { Side },
	width: number,
	phase: Phase,
	side: Side,
	eye: number, -- of hers, along the door
	attention: number, -- the place on the rail her head is turned to
	hurried: boolean, -- moving coats have cut this step short; once
	stepUntil: number,
	lookUntil: number,
	looks: number,
	least: number,
	most: number,
	looked: { [string]: boolean },
	evidence: number?, -- where on the rail she last saw something
	seen: number, -- seconds of clear view
	found: number, -- times she was sure; the first one leaves a chance to slip out of her view
	alarmed: boolean, -- the coats moved while she looked in
	distracted: boolean,
}

local SIGN = { Left = -1, Middle = 0, Right = 1 }

-- Where her eye is when she looks in from a side.
function Coats.Eye(side: Side, width: number, coats: any): number
	return SIGN[side] * coats.EyeSide * width
end

-- The middle of what she sees from there.
local function centre(eye: number, coats: any): number
	return -eye * coats.Rail / coats.EyeBack
end

-- Found a second time: she opens the doors wide and nothing on the rail hides anybody. Only leaving helps.
function Coats.Wide(visit: Visit): boolean
	return visit.phase == "Final" and visit.found > 1
end

-- The share of the body in her view right now. Through the slats she sees a face right in front of her own, door shut or not.
function Coats.Visible(visit: Visit, body: Body): number
	if visit.phase == "Done" then
		return 0
	elseif Coats.Wide(visit) or (body.lean > 0.5 and math.abs(body.u - visit.eye) <= visit.config.FaceNear) then
		return 1
	elseif visit.phase == "Look" or visit.phase == "Final" then
		return Rail.Share(visit.eye, body.u, body.lean, visit.width, visit.config)
	end
	return 0
end

-- The side from which a place on the rail is seen best, of those she can stand at.
local function sideFor(visit: Visit, u: number): Side
	local best, most = visit.sides[1], -1
	for _, side in visit.sides do
		local seen = Rail.Share(Coats.Eye(side, visit.width, visit.config), u, 0, visit.width, visit.config)
		if seen > most then
			best, most = side, seen
		end
	end
	return best
end

local function turnTo(visit: Visit, side: Side)
	visit.side = side
	visit.attention = centre(Coats.Eye(side, visit.width, visit.config), visit.config)
end

local function go(visit: Visit, side: Side, now: number)
	turnTo(visit, side)
	visit.phase, visit.hurried = "Step", false
	local pause = visit.rng:NextNumber(visit.config.Step[1], visit.config.Step[2])
	visit.stepUntil = now + (if visit.alarmed then pause / 2 else pause)
	if not visit.alarmed then
		visit.seen = 0
	end
	visit.alarmed = false
end

local function nextSide(visit: Visit): Side
	local evidence = visit.evidence
	visit.evidence = nil
	if evidence then
		return sideFor(visit, evidence)
	end
	local left: { Side } = {}
	for _, side in visit.sides do
		if not visit.looked[side] then
			table.insert(left, side)
		end
	end
	local pool = if #left > 0 then left else visit.sides
	return pool[visit.rng:NextInteger(1, #pool)]
end

-- sides: where there is room for her. evidence: a place on the rail she saw something at, if any. more: looks beyond the
-- usual, for somebody she has already watched hide during this hunt.
function Coats.Visit(
	config: any,
	rng: Random,
	sides: { Side },
	width: number,
	evidence: number?,
	more: number,
	now: number
): Visit
	local visit: Visit = {
		config = config,
		rng = rng,
		sides = sides,
		width = width,
		phase = "Step",
		side = "Middle",
		eye = 0,
		attention = 0,
		hurried = false,
		stepUntil = 0,
		lookUntil = 0,
		looks = 0,
		least = config.Least + more,
		most = config.Most + more,
		looked = {},
		evidence = evidence,
		seen = 0,
		found = 0,
		alarmed = false,
		distracted = false,
	}
	go(visit, nextSide(visit), now)
	return visit
end

-- A friend's light: she raises her head and one look is lost. Once.
function Coats.Distract(visit: Visit): boolean
	if visit.distracted or visit.phase == "Final" or visit.phase == "Done" then
		return false
	end
	visit.distracted = true
	visit.looks += 1
	return true
end

local function finished(visit: Visit, now: number): string
	visit.looked[visit.side] = true
	visit.looks += 1
	if visit.alarmed then
		visit.most = math.min(visit.most + 1, visit.config.Most + 2)
	end
	if visit.looks >= visit.most or (visit.looks >= visit.least and not visit.evidence) then
		visit.phase = "Done"
		return "leave"
	end
	go(visit, nextSide(visit), now)
	return "step"
end

local function moveEye(visit: Visit, goal: number, speed: number, dt: number)
	visit.eye += math.clamp(goal - visit.eye, -speed * dt, speed * dt)
end

-- She has a reason to see `u` better: her head turns to it at once, her eye follows as far as she has room to stand.
local function follow(visit: Visit, u: number, dt: number)
	local coats = visit.config
	local least, most = math.huge, -math.huge
	for _, side in visit.sides do
		local at = Coats.Eye(side, visit.width, coats)
		least, most = math.min(least, at), math.max(most, at)
	end
	visit.attention = u
	moveEye(visit, math.clamp(-u * coats.EyeBack / coats.Rail, least, most), coats.EyeSlide, dt)
end

-- One tick. ready: the cue sent for the current phase (Announced, Final) is due. Returns what just began:
--   step      she moves to visit.side           announce  about to open there: send a Look cue
--   look      she looks in now                  final     she has found the body: send a Final cue
--   caught    still in view when it ran out     leave     nothing left to examine
function Coats.Tick(visit: Visit, body: Body, now: number, dt: number, ready: boolean): string?
	local config = visit.config
	local phase = visit.phase
	if phase == "Done" then
		return nil
	end
	if phase == "Final" then -- she has frozen: her eye stays where it is
		if not ready then
			return nil
		elseif Coats.Visible(visit, body) >= config.Clear then
			visit.phase = "Done"
			return "caught"
		end
		visit.evidence = body.u -- she saw it slip away
		visit.most = math.min(visit.most + 1, config.Most + 2)
		return finished(visit, now)
	end

	local swinging = now < body.swingUntil
	local visible = Coats.Visible(visit, body)
	if visible >= config.Clear then
		visit.seen += dt
		visit.evidence = body.u
		if visit.seen >= config.Discover then
			visit.phase, visit.attention = "Final", body.u
			visit.found += 1
			return "final"
		end
	elseif not swinging then -- while the coats swing she stays as sure as she was
		visit.seen = math.max(0, visit.seen - dt)
	end

	if phase == "Step" then
		if swinging then -- she hears nothing, but the slats show her that the coats move
			turnTo(visit, sideFor(visit, body.swingAt))
			visit.attention = body.swingAt
			if not visit.hurried then
				visit.hurried, visit.stepUntil = true, now + config.Step[1]
			end
		end
		moveEye(visit, Coats.Eye(visit.side, visit.width, config), config.EyeWalk, dt)
		if now >= visit.stepUntil then
			visit.phase = "Announced"
			return "announce"
		end
	elseif phase == "Announced" then
		moveEye(visit, Coats.Eye(visit.side, visit.width, config), config.EyeWalk, dt)
		if ready then
			visit.phase = "Look"
			visit.lookUntil = now + visit.rng:NextNumber(config.Look[1], config.Look[2])
			return "look"
		end
	else
		if swinging then -- the coats move while she looks: she will look behind them next, and at once
			visit.evidence, visit.alarmed = body.swingAt, true
			follow(visit, body.swingAt, dt)
		elseif visible >= config.Glimpse then
			follow(visit, body.u, dt)
		else
			visit.attention = centre(visit.eye, config)
		end
		if now >= visit.lookUntil then
			return finished(visit, now)
		end
	end
	return nil
end

return Coats
