--!strict
-- Whether a blow lands: reach, arc and cover. Moved out of ListenerService unchanged (M8-C1a.1). Who may be struck, and
-- what a hit does, stays with each owner.
local Players = game:GetService("Players")

export type Reach = { StrikeHorizontal: number, StrikeVertical: number, FrontArcDot: number }

local Strike = {}

local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude
params.RespectCanCollide = true

-- True when nothing collidable lies between a and b. Characters and `body` never block.
function Strike.ClearLine(a: Vector3, b: Vector3, body: Instance?): boolean
	local ignore: { Instance } = {}
	if body then
		table.insert(ignore, body)
	end
	for _, player in Players:GetPlayers() do
		if player.Character then
			table.insert(ignore, player.Character)
		end
	end
	params.FilterDescendantsInstances = ignore
	return workspace:Raycast(a, b - a, params) == nil
end

-- Pure. nil when `to` is within reach and in front, otherwise the miss reason.
function Strike.Miss(from: Vector3, to: Vector3, facing: Vector3, reach: Reach): string?
	local offset = to - from
	local across = Vector3.new(offset.X, 0, offset.Z)
	if across.Magnitude > reach.StrikeHorizontal or math.abs(offset.Y) > reach.StrikeVertical then
		return "range"
	end
	if across.Magnitude > 1e-3 and facing:Dot(across.Unit) < reach.FrontArcDot then
		return "arc"
	end
	return nil
end

return Strike
