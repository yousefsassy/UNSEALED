--!strict
-- Somebody on a wardrobe's rail (pure; time is explicit): how a body moves between the coats, and how much of it lies in
-- her view. The server moves and judges the real one (HidingService, src/server/Coats); the player's own screen runs the
-- same steps ahead of it and draws the same view (HidingController), so both must use this file.
-- u runs along the rail, 0 in the middle, positive to the right of whoever stands inside looking out.
-- Spec: tests/Coats.spec. Values: Config/Mourner Closet and Coats.
local Rail = {}

export type Body = {
	width: number, -- inside of the wardrobe
	u: number,
	velocity: number,
	lean: number, -- 0: behind the coats, 1: face at the slats
	direction: number, -- wanted: -1, 0, 1
	fast: boolean,
	leaning: boolean,
	swingUntil: number,
	swingAt: number, -- where the coats were last pushed hard
}

function Rail.Body(width: number): Body
	return {
		width = width,
		u = 0,
		velocity = 0,
		lean = 0,
		direction = 0,
		fast = false,
		leaning = false,
		swingUntil = 0,
		swingAt = 0,
	}
end

-- How far the body can go to either side.
function Rail.Travel(width: number, coats: any): number
	return width / 2 - coats.Body - 0.05
end

function Rail.Move(body: Body, closet: any, coats: any, now: number, dt: number)
	local travel = Rail.Travel(body.width, coats)
	local wanted = body.direction * (if body.fast then closet.Fast else closet.Slow)
	body.velocity += (wanted - body.velocity) * (1 - math.exp(-closet.Ease * dt)) -- a body has weight
	local before = body.u
	body.u = math.clamp(before + body.velocity * dt, -travel, travel)
	if math.abs(body.u) >= travel then
		body.velocity = 0 -- a shoulder against the side
	end
	if body.u ~= before and math.abs(body.velocity) > coats.SwingSpeed then
		body.swingUntil, body.swingAt = now + coats.Swing, body.u
	end
	local step = dt / closet.LeanTime
	body.lean = if body.leaning then math.min(1, body.lean + step) else math.max(0, body.lean - step)
end

-- How far behind the door the body stands.
function Rail.Depth(body: Body, coats: any): number
	return coats.Rail + (coats.LeanRail - coats.Rail) * body.lean
end

-- What the pushed controls mean in here. strafe and forward: as the player sees it, -1 to 1; yaw: how far the view is
-- turned from the door, in radians, positive to the left. Right is right however far they turn to watch her; forward is
-- to the slats, or along the rail for somebody who looks along it. Only facing the back wall swaps the sides.
function Rail.Wish(yaw: number, strafe: number, forward: number, coats: any): (number, boolean)
	local dead = coats.DeadZone
	local turn = math.abs((yaw + math.pi) % (2 * math.pi) - math.pi)
	if math.abs(strafe) > dead and math.abs(strafe) >= math.abs(forward) * 0.9 then
		local right = if strafe > 0 then 1 else -1
		return if turn > math.rad(coats.BackAngle) then -right else right, false
	elseif math.abs(forward) <= dead then
		return 0, false
	elseif turn <= math.rad(coats.AlongAngle) then
		return 0, forward > 0
	elseif turn <= math.rad(coats.BackAngle) then
		local left = math.sin(yaw) > 0
		return if left == (forward > 0) then -1 else 1, false
	end
	return 0, false
end

-- What she sees at a depth behind the door, through the gap in its middle, with her eye at `eye` along it.
function Rail.Zone(eye: number, depth: number, width: number, coats: any): (number, number)
	local gap = coats.Gap * width
	local reach = (coats.EyeBack + depth) / coats.EyeBack
	return eye + (-gap - eye) * reach, eye + (gap - eye) * reach
end

-- The share of a body at u, at the depth of the rail, that lies in that view. A face at the slats adds what she sees there.
function Rail.Share(eye: number, u: number, lean: number, width: number, coats: any): number
	local most = 0
	for _, depth in if lean > 0.5 then { coats.Rail, coats.LeanRail } else { coats.Rail } do
		local from, to = Rail.Zone(eye, depth, width, coats)
		most = math.max(most, math.min(u + coats.Body, to) - math.max(u - coats.Body, from))
	end
	return math.clamp(most / (2 * coats.Body), 0, 1)
end

return Rail
