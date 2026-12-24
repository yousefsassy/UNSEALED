--!strict
-- How quickly she becomes certain of a body she can see (pure). Spec: tests/Sight.spec. Values: Config/Mourner Sight.
-- Light alone never adds certainty: a lit flashlight only makes the person behind it visible from farther away.
export type View = {
	distance: number,
	dot: number, -- cosine between where she looks and the body
	share: number, -- of the body in clear sight, 0 to 1
	stance: string, -- Crouch | Walk | Sprint
	lens: boolean, -- their lit flashlight points at her
	lit: boolean, -- they stand in lamp light
	indoors: boolean,
}

local Sight = {}

function Sight.Range(view: View, sight: any): number
	local range = sight.Range[view.stance] or sight.Range.Walk
	if view.lit then
		range *= sight.LitFactor
	end
	return if view.lens then math.max(range, sight.Range.Light) else range
end

-- Certainty per second; 0: not seen.
function Sight.Rate(view: View, sight: any): number
	if view.share <= 0 then
		return 0
	end
	local close = view.distance <= sight.Close
	if not close and view.dot < math.cos(math.rad(sight.Cone / 2)) then
		return 0
	end
	local range = Sight.Range(view, sight)
	if view.distance > range then
		return 0
	end
	local part = view.distance / range
	local fill = sight.Fill
	local seconds = if part < 0.5
		then fill.Near + (fill.Half - fill.Near) * part * 2
		else fill.Half + (fill.Edge - fill.Half) * (part - 0.5) * 2
	return view.share / (seconds * (if view.indoors then sight.IndoorFill else sight.OutdoorFill))
end

return Sight
