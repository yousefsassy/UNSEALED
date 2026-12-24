--!strict
-- Between the Coats: a player on a wardrobe's rail, and her looking in (pure; time is explicit). Spec: tests/Coats.spec.
-- Values: Config/Mourner Coats and Closet. Contract: docs/m8_c1a/ACCEPTANCE_NOTES_088B.md section 3.
-- Plan view of the inside: u runs along the rail (0: middle, positive: to the right of whoever stands inside looking
-- out), depth away from the door. She stands outside at one side, opens a gap in the middle of the door and parts the
-- coats behind it, so from the left she sees the right half of the inside, and the other way round.
-- Physical concealment decides: the body overlaps what she can see, or it does not. Swinging coats and a face at the slats
-- only give her a reason to look at a place. She never uses a position she did not see.
local Coats = {}

export type Side = "Left" | "Middle" | "Right"
export type Body = {
	width: number, -- inside of the wardrobe
	u: number,
	lean: number, -- 0: behind the coats, 1: face at the slats
	direction: number, -- wanted: -1, 0, 1
	fast: boolean,
	leaning: boolean,
	swingUntil: number,
}
export type Phase = "Step" | "Announced" | "Look" | "Final" | "Done"
export type Visit = {
	config: any,
	rng: Random,
	sides: { Side },
	phase: Phase,
	side: Side,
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

function Coats.Body(width: number): Body
	return { width = width, u = 0, lean = 0, direction = 0, fast = false, leaning = false, swingUntil = 0 }
end

-- How far the body can go to either side.
function Coats.Travel(width: number, coats: any): number
	return width / 2 - coats.Body - 0.05
end

function Coats.Move(body: Body, closet: any, coats: any, now: number, dt: number)
	local travel = Coats.Travel(body.width, coats)
	local before = body.u
	local speed = if body.fast then closet.Fast else closet.Slow
	body.u = math.clamp(before + body.direction * speed * dt, -travel, travel)
	if body.fast and body.u ~= before then
		body.swingUntil = now + coats.Swing
	end
	local step = dt / closet.LeanTime
	body.lean = if body.leaning then math.min(1, body.lean + step) else math.max(0, body.lean - step)
end

-- What she can see at the body's depth through the gap, from one side.
function Coats.Zone(side: Side, width: number, coats: any): (number, number)
	local eye = SIGN[side] * coats.EyeSide * width
	local gap = coats.Gap * width
	local reach = (coats.EyeBack + coats.Rail) / coats.EyeBack
	return eye + (-gap - eye) * reach, eye + (gap - eye) * reach
end

local function share(side: Side, u: number, width: number, coats: any): number
	local from, to = Coats.Zone(side, width, coats)
	local overlap = math.min(u + coats.Body, to) - math.max(u - coats.Body, from)
	return math.clamp(overlap / (2 * coats.Body), 0, 1)
end

-- Found a second time: she opens the doors wide and nothing on the rail hides anybody. Only leaving helps.
function Coats.Wide(visit: Visit): boolean
	return visit.phase == "Final" and visit.found > 1
end

-- The share of the body in her view right now. A face at the slats is in view whenever she stands there.
function Coats.Visible(visit: Visit, body: Body): number
	if visit.phase == "Done" then
		return 0
	elseif body.lean > 0.5 or Coats.Wide(visit) then
		return 1
	elseif visit.phase == "Look" or visit.phase == "Final" then
		return share(visit.side, body.u, body.width, visit.config)
	end
	return 0
end

-- The side from which a place on the rail is seen best, of those she can stand at.
local function sideFor(visit: Visit, u: number, width: number): Side
	local best, most = visit.sides[1], -1
	for _, side in visit.sides do
		local seen = share(side, u, width, visit.config)
		if seen > most then
			best, most = side, seen
		end
	end
	return best
end

local function go(visit: Visit, side: Side, now: number)
	visit.side, visit.phase = side, "Step"
	visit.stepUntil = now + (if visit.alarmed then visit.config.Step / 2 else visit.config.Step)
	if not visit.alarmed then
		visit.seen = 0
	end
	visit.alarmed = false
end

local function nextSide(visit: Visit, width: number): Side
	local evidence = visit.evidence
	visit.evidence = nil
	if evidence then
		return sideFor(visit, evidence, width)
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
		phase = "Step",
		side = "Middle",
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
	go(visit, nextSide(visit, width), now)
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

local function finished(visit: Visit, width: number, now: number): string
	visit.looked[visit.side] = true
	visit.looks += 1
	if visit.alarmed then
		visit.most = math.min(visit.most + 1, visit.config.Most + 2)
	end
	if visit.looks >= visit.most or (visit.looks >= visit.least and not visit.evidence) then
		visit.phase = "Done"
		return "leave"
	end
	go(visit, nextSide(visit, width), now)
	return "step"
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
	if phase == "Final" then
		if not ready then
			return nil
		elseif Coats.Visible(visit, body) >= config.Clear then
			visit.phase = "Done"
			return "caught"
		end
		visit.evidence = body.u -- she saw it slip away
		visit.most = math.min(visit.most + 1, config.Most + 2)
		return finished(visit, body.width, now)
	end

	if Coats.Visible(visit, body) >= config.Clear then
		visit.seen += dt
		visit.evidence = body.u
		if visit.seen >= config.Discover then
			visit.phase = "Final"
			visit.found += 1
			return "final"
		end
	elseif now >= body.swingUntil then -- while the coats swing she stays as sure as she was
		visit.seen = math.max(0, visit.seen - dt)
	end

	if phase == "Step" then
		if now >= visit.stepUntil then
			visit.phase = "Announced"
			return "announce"
		end
	elseif phase == "Announced" then
		if ready then
			visit.phase = "Look"
			visit.lookUntil = now + visit.rng:NextNumber(config.Look[1], config.Look[2])
			return "look"
		end
	else
		if now < body.swingUntil then -- the coats move while she looks: she will look behind them next, and at once
			visit.evidence, visit.alarmed = body.u, true
		end
		if now >= visit.lookUntil then
			return finished(visit, body.width, now)
		end
	end
	return nil
end

return Coats
