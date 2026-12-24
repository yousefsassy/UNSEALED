--!strict
-- Walking a computed path, for any server-owned body with a Humanoid. Moved out of ListenerService unchanged (M8-C1a.1);
-- when to move, give up or stop stays with each owner. Holds no state. Compute yields; nothing else does.
local PathfindingService = game:GetService("PathfindingService")

export type Options = {
	AgentRadius: number,
	AgentHeight: number,
	PathCosts: { [string]: number },
	AlternativeGoals: number, -- points tried around a goal that cannot be pathed to
	AlternativeRadius: number,
}

local Walker = {}

local function flat(v: Vector3): Vector3
	return Vector3.new(v.X, 0, v.Z)
end

-- Yields. Tries the goal, then up to AlternativeGoals points around it. forbidden: places the path may never touch.
function Walker.Compute(
	from: Vector3,
	goal: Vector3,
	options: Options,
	forbidden: (Vector3) -> boolean
): { PathWaypoint }?
	local candidates = { goal }
	for i = 1, options.AlternativeGoals do
		local angle = (i / options.AlternativeGoals) * 2 * math.pi
		table.insert(candidates, goal + Vector3.new(math.cos(angle), 0, math.sin(angle)) * options.AlternativeRadius)
	end
	for _, candidate in candidates do
		if forbidden(candidate) then
			continue
		end
		local path = PathfindingService:CreatePath({
			AgentRadius = options.AgentRadius,
			AgentHeight = options.AgentHeight,
			AgentCanJump = false,
			AgentCanClimb = false,
			Costs = options.PathCosts,
		})
		local ok = pcall(function()
			path:ComputeAsync(from, candidate)
		end)
		if ok and path.Status == Enum.PathStatus.Success then
			local waypoints = path:GetWaypoints()
			local allowed = #waypoints > 0
			for _, waypoint in waypoints do
				if forbidden(waypoint.Position) then
					allowed = false
					break
				end
			end
			if allowed then
				return waypoints
			end
		end
	end
	return nil
end

-- One step along the path; call it every frame. Returns the waypoint now walked to. The Humanoid halts about a stud
-- short of a MoveTo point, so `reach` must be above that.
function Walker.Follow(
	waypoints: { PathWaypoint },
	index: number,
	humanoid: Humanoid,
	root: BasePart,
	reach: number
): number
	while index < #waypoints and flat(waypoints[index].Position - root.Position).Magnitude < reach do
		index += 1
	end
	humanoid:MoveTo(waypoints[index].Position)
	return index
end

function Walker.AtEnd(waypoints: { PathWaypoint }?, index: number, root: BasePart?): boolean
	return waypoints ~= nil
		and root ~= nil
		and index >= #waypoints
		and flat(waypoints[index].Position - root.Position).Magnitude < 2
end

return Walker
