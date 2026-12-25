-- C1a.6: every place above ground where a player can stand and the Mourner can never strike them. Studio MCP execute_luau,
-- Edit mode, on a throwaway copy (it sets the TEST doors to Exploration). Paste docs/m8_b1/route_check.luau SETUP first,
-- then this, then one call of _G.safe(...). About a minute in all.
--   _G.her(radius, height)       where a body of that size can walk, from the yard: a flood over the floor, 1-stud grid
--   _G.safe(H, reach, across)    H: how high a ledge players get onto in one go. Measured, jump key held against a wall:
--                                10.5 with JumpHeight 7.2, under 6.8 with 3, under 6 with 2.5; each player stood upon adds
--                                4.1. reach: StrikeVertical; across: StrikeHorizontal. Returns the clusters she cannot
--                                touch, by the part they stand on
-- Simulated: bodies are boxes on a grid. Known false readings of the climbing search: see route_check.luau.
local V = Vector3.new
local SAFE = { { -22, 22, 136, 164 }, { 22, 64, 106, 154 } } -- gatehouse, culvert: meant to be safe

_G.her = function(radius, height)
	local ray = RaycastParams.new()
	ray.FilterType = Enum.RaycastFilterType.Include
	ray.FilterDescendantsInstances = { workspace.M8Blockout }
	ray.RespectCanCollide = true
	local over = OverlapParams.new()
	over.FilterType = Enum.RaycastFilterType.Include
	over.FilterDescendantsInstances = { workspace.M8Blockout }
	over.RespectCanCollide = true
	local nodes, columns = {}, {}
	local function floorAt(x, z, y) -- the floor there within a step of y
		local hit = workspace:Raycast(V(x, y + 3, z), V(0, -6, 0), ray)
		return if hit and hit.Normal.Y > 0.6 then hit.Position.Y else nil
	end
	local probe = Instance.new("Part") -- the bounds query takes a ramp's whole box for solid: there the exact shapes decide
	probe.Anchored, probe.CanCollide, probe.CanQuery, probe.Transparency = true, false, false, 1
	local size = height - 2.4
	-- two boxes make an octagon inside her circle; anything wider misses 6-wide passages between the grid's lines
	local wide = V(radius * 1.38, size, radius * 1.38)
	probe.Size, probe.Parent = wide, workspace
	local function clear(at)
		local hits = workspace:GetPartBoundsInBox(at, wide, over)
		if #hits == 0 then
			return true
		end
		for _, part in hits do
			if part:IsA("Part") and part.Shape == Enum.PartType.Block then
				return false
			end
		end
		probe.CFrame = at
		return #workspace:GetPartsInPart(probe, over) == 0
	end
	local function fits(x, y, z) -- above what a foot steps over; two boxes stand for a round body
		local at = CFrame.new(x, y + 2.3 + size / 2, z)
		return clear(at) and clear(at * CFrame.Angles(0, math.pi / 4, 0))
	end
	local queue = { V(0.5, -36, 120.5) }
	local known = { ["0,120,-9"] = true }
	local head, last = 1, os.clock()
	while head <= #queue do
		local at = queue[head]
		head += 1
		table.insert(nodes, at)
		local key = math.floor(at.X) * 1000 + math.floor(at.Z)
		columns[key] = columns[key] or {}
		table.insert(columns[key], at)
		for _, way in { V(1, 0, 0), V(-1, 0, 0), V(0, 0, 1), V(0, 0, -1) } do
			local x, z = at.X + way.X, at.Z + way.Z
			local y = floorAt(x, z, at.Y)
			if y and math.abs(y - at.Y) <= 1.3 then
				local id = `{math.floor(x)},{math.floor(z)},{math.floor(y / 4)}`
				if not known[id] then
					known[id] = true
					if fits(x, y, z) then
						table.insert(queue, V(x, y, z))
					end
				end
			end
		end
		if os.clock() - last > 0.2 then
			task.wait()
			last = os.clock()
		end
	end
	probe:Destroy()
	_G.M, _G.Mcols = nodes, columns
	return #nodes
end

_G.safe = function(H, reach, across, starts)
	_G.kept = _G.kept or {}
	local kept = _G.kept[H] or { _G.climb(H, starts or _G.gy, 45) } -- it does not depend on her reach
	_G.kept[H] = kept
	local reached, count, state = kept[1], kept[2], kept[3]
	local ray = RaycastParams.new()
	ray.FilterType = Enum.RaycastFilterType.Include
	ray.FilterDescendantsInstances = { workspace.M8Blockout }
	ray.RespectCanCollide = true
	local offsets = {}
	for dx = -across, across do
		for dz = -across, across do
			if dx * dx + dz * dz <= across * across then
				table.insert(offsets, { dx * 1000 + dz, dx * dx + dz * dz })
			end
		end
	end
	table.sort(offsets, function(a, b)
		return a[2] < b[2]
	end)
	local groups, last = {}, os.clock()
	for i in reached do
		local n = _G.N[i]
		local x, y, z = n[1], n[2], n[3]
		if y < -60 or z > 190 then
			continue
		end
		local meant = false
		for _, zone in SAFE do
			meant = meant or (x > zone[1] and x < zone[2] and z > zone[3] and z < zone[4] and y < -24)
		end
		if meant then
			continue
		end
		local body, hit = V(x, y + 3, z), false
		local base = math.floor(x) * 1000 + math.floor(z)
		for _, offset in offsets do
			for _, at in _G.Mcols[base + offset[1]] or {} do
				local her = at + V(0, 4.5, 0)
				if math.abs(her.Y - body.Y) <= reach and not workspace:Raycast(her, body - her, ray) then
					hit = true
					break
				end
			end
			if hit then
				break
			end
		end
		local key = `{n[4]}|{math.round(y + 36)}`
		local g = groups[key] or { safe = 0, all = 0, x0 = 999, x1 = -999, z0 = 999, z1 = -999 }
		groups[key] = g
		g.all += 1
		if not hit then
			g.safe += 1
			g.x0, g.x1, g.z0, g.z1 = math.min(g.x0, x), math.max(g.x1, x), math.min(g.z0, z), math.max(g.z1, z)
		end
		if os.clock() - last > 0.2 then
			task.wait()
			last = os.clock()
		end
	end
	local rows, total = {}, 0
	for key, g in groups do
		if g.safe > 0 then
			total += g.safe
			table.insert(rows, { g.safe, string.format("%s: %d of %d  x %.0f..%.0f z %.0f..%.0f", key, g.safe, g.all, g.x0, g.x1, g.z0, g.z1) })
		end
	end
	table.sort(rows, function(a, b)
		return a[1] > b[1]
	end)
	local out = {}
	for i, row in rows do
		if i <= 40 then
			table.insert(out, row[2])
		end
	end
	return `H {H} reach {reach} across {across}: climbing {count} nodes {state}; {total} safe spots in {#rows} groups\n`
		.. table.concat(out, "\n")
end
return "ready"
