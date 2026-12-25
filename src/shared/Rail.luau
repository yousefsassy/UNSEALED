--!strict
-- Somebody on a wardrobe's rail (pure; time is explicit): how a body moves between the coats. The server moves the real
-- one (HidingService) and the player's own screen runs the same steps ahead of it (HidingController), so both must use
-- this file. u runs along the rail, 0 in the middle, positive to the right of whoever stands inside looking out.
-- Spec: tests/Coats.spec. Values: Config/Mourner Closet and Coats.
local Rail = {}

export type Body = {
	width: number, -- inside of the wardrobe
	u: number,
	lean: number, -- 0: behind the coats, 1: face at the slats
	direction: number, -- wanted: -1, 0, 1
	fast: boolean,
	leaning: boolean,
	swingUntil: number,
}

function Rail.Body(width: number): Body
	return { width = width, u = 0, lean = 0, direction = 0, fast = false, leaning = false, swingUntil = 0 }
end

-- How far the body can go to either side.
function Rail.Travel(width: number, coats: any): number
	return width / 2 - coats.Body - 0.05
end

function Rail.Move(body: Body, closet: any, coats: any, now: number, dt: number)
	local travel = Rail.Travel(body.width, coats)
	local before = body.u
	local speed = if body.fast then closet.Fast else closet.Slow
	body.u = math.clamp(before + body.direction * speed * dt, -travel, travel)
	if body.fast and body.u ~= before then
		body.swingUntil = now + coats.Swing
	end
	local step = dt / closet.LeanTime
	body.lean = if body.leaning then math.min(1, body.lean + step) else math.max(0, body.lean - step)
end

-- How far behind the door the body stands.
function Rail.Depth(body: Body, coats: any): number
	return coats.Rail + (coats.LeanRail - coats.Rail) * body.lean
end

return Rail
