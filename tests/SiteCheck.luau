--!nocheck
-- M8-B2: does the real place behave like the door table? Not a spec (Run.luau skips it). Studio MCP, execute_luau on the
-- Server during Play, one to four columns per call (about 12 s each):
--   return require(game.ServerStorage.Tests.SiteCheck).check({ "Exploration", "Recognition" })
-- For every column it drives the real services to that state (Studio hooks), waits for the navigation mesh, and compares:
--   doors   the way between the two sides of each door: short when the rule says open, none or a long detour otherwise
--   places  every pair of places: connected in the navigation mesh exactly when the paper map (Chapter.spec) says so
--   return require(game.ServerStorage.Tests.SiteCheck).floors()              -- where the evidence can lie: every floor
--   return require(game.ServerStorage.Tests.SiteCheck).recover(player)       -- and one real drop and pickup on each
-- One-way ("inside") doors count as shut here, because they are solid; the walking checks prove their one direction.
local PS = game:GetService("PathfindingService")
local SS = game:GetService("ServerStorage")
local V = Vector3.new
local SIDES = { -- floor points on both sides of each door
	OuterGate = { V(0, -36, 183), V(0, -36, 199) },
	WorkroomMain = { V(-87, -36, 121.5), V(-99, -36, 122) },
	WorkroomInner = { V(-105.5, -36, 105), V(-105.5, -36, 117) },
	Culvert = { V(60, -36, 100), V(60, -41, 113) },
	Lane = { V(11, -36, 15), V(24, -36, 15) },
	RecordsEntry = { V(9, -100, -84), V(21, -100, -84) },
	RecordsSecond = { V(2, -100, -48), V(14, -100, -48) },
	GalleryMain = { V(-57, -100, -132), V(-69, -100, -132) },
	LandingPassage = { V(-41, -100, -42), V(-53, -100, -42) },
	CheckpointShutter = { V(0, -100, -104), V(0, -100, -116) },
	StairLower = { V(-97, -100, -60), V(-97, -100, -50) },
	StairUpper = { V(-88, -28, -44), V(-97, -28, -44) },
}
local AT = {
	road = V(0, -36, 226),
	gatehouse = V(-10, -36, 150),
	yard = V(0, -36, 120),
	generator = V(70, -36, 86),
	headworks = V(0, -36, 30),
	house = V(-70, -36, 103),
	workroom = V(-106, -36, 127),
	hut = V(-58, -36, 38),
	terrace = V(-60, -28, -50),
	landing = V(0, -100, -8),
	corridor = V(0, -100, -42),
	power = V(-50, -100, -85),
	archive = V(45, -100, -55),
	antechamber = V(0, -100, -130),
	tunnel = V(-57, -100, -118),
	gallery = V(-108, -100, -98),
	workstation = V(-60, -100, -48),
	lobby = V(-107, -100, -61),
	stair = V(-97, -100, -48),
}
local EDGES = { -- the spec's PLACES, without the one-way arrival
	{ "gatehouse", "yard" },
	{ "yard", "road", "OuterGate" },
	{ "gatehouse", "generator", "Culvert" },
	{ "yard", "generator" },
	{ "generator", "headworks", "Lane" },
	{ "yard", "house" },
	{ "house", "workroom", "WorkroomMain" },
	{ "house", "workroom", "WorkroomInner" },
	{ "yard", "hut" },
	{ "yard", "headworks" },
	{ "headworks", "terrace" },
	{ "terrace", "hut" },
	{ "landing", "corridor" },
	{ "landing", "workstation", "LandingPassage" },
	{ "corridor", "power" },
	{ "corridor", "archive", "RecordsEntry" },
	{ "corridor", "archive", "RecordsSecond" },
	{ "corridor", "antechamber", "CheckpointShutter" },
	{ "power", "tunnel" },
	{ "antechamber", "tunnel" },
	{ "tunnel", "gallery", "GalleryMain" },
	{ "gallery", "workstation" },
	{ "gallery", "lobby" },
	{ "lobby", "stair", "StairLower" },
	{ "stair", "terrace", "StairUpper" },
}
local DUET = { "stationPower", "hisCall", "hammers", "duet" }
local DOWN = { "card", "keepersKey", "map", "sealReleased", "descended" }
local END = { "facilityPower", "clearanceA", "clearanceB", "evidence" }
local BOLTS = { "culvertBolt", "laneBolt", "landingBolt" }
local M = {}
local ON = { Circuits = { "records", "gallery" }, Records = { "records" } }
M.columns = { -- facts in order; ON: circuits to set
	Exploration = { {} },
	Recognition = { DUET },
	Underground = { DUET, DOWN },
	Powered = { DUET, DOWN, { "facilityPower" } },
	Circuits = { DUET, DOWN, { "facilityPower" } },
	Records = { DUET, DOWN, { "facilityPower" } },
	Bolts = { DUET, DOWN, BOLTS },
	Blackout = { DUET, DOWN, END },
	Lockdown = { DUET, DOWN, END },
	Venting = { DUET, DOWN, END },
	BlackoutB = { DUET, DOWN, END, { "surfaced", "broadcastStarted", "broadcastDone" } },
	LockdownB = { DUET, DOWN, END, { "surfaced", "broadcastStarted", "broadcastDone" } },
	VentingB = { DUET, DOWN, END, { "surfaced", "broadcastStarted", "broadcastDone" } },
}
M.fresh = function(escape) -- a new expedition, running
	SS:SetAttribute("RoundAdmitTime", 0.5)
	SS:SetAttribute("EscapeState", escape)
	SS.RoundTest:Invoke("Reset")
	local t = os.clock()
	repeat
		task.wait(0.1)
	until workspace:GetAttribute("Phase") == "Expedition" or os.clock() - t > 20
	return workspace:GetAttribute("Phase")
end
M.drive = function(column)
	local set = M.columns[column]
	M.fresh(string.match(column, "^(%u%l+)"))
	local T = SS.ChapterTest
	for _, list in ipairs(set) do
		for _, fact in ipairs(list) do
			local r = T:Invoke("Complete", fact)
			assert(r.Refusal == nil, `{column}: {fact} {r.Refusal}`)
		end
	end
	if ON[column] then
		T:Invoke("Circuit", "lights", false)
		for _, name in ON[column] do
			assert(T:Invoke("Circuit", name, true).Refusal == nil, name)
		end
	end
	task.wait(2.5) -- navigation mesh
	return T:Invoke()
end
local function route(a, b)
	local P = PS:CreatePath({ AgentRadius = 1.5, AgentHeight = 5, AgentCanJump = false })
	local ok = pcall(P.ComputeAsync, P, a + V(0, 2, 0), b + V(0, 2, 0))
	if not ok or P.Status ~= Enum.PathStatus.Success then
		return nil
	end
	local w, d = P:GetWaypoints(), 0
	for i = 2, #w do
		d += (w[i].Position - w[i - 1].Position).Magnitude
	end
	return d
end
M.check = function(list)
	local out = {}
	for _, column in list do
		local state = M.drive(column)
		local bad, doors, pairsN = {}, 0, 0
		for name, rule in state.Doors do -- the parts themselves
			local part = workspace.M8Blockout.Doors[name]
			-- The hooks set facts without a ride, so the lift always stands at the top here.
			local open = rule == "open" or (rule == "lift" and table.find(state.Facts, "sealReleased") ~= nil)
			if part.CanCollide == open or part.CanQuery == open or (part.Transparency == 1) ~= open then
				table.insert(bad, `part {name} is not {rule}`)
			end
		end
		-- The corridor lamps: light and glass both follow the circuit; nothing glows without lighting anything.
		local corridor, lit = workspace.Facility.Rooms.MainCorridor, SS.ChapterTest:Invoke().Lit
		for _, name in require(game.ReplicatedStorage.Shared.Config.Chapter).CircuitLamps do
			local lens = corridor.Lights[name].Lens
			local glows = false
			for _, part in corridor:GetDescendants() do
				glows = glows
					or part:IsA("BasePart")
						and part.Transparency < 1
						and part.Material == Enum.Material.Neon
						and (part.Position - lens.Position).Magnitude < 2
			end
			if lens:FindFirstChildWhichIsA("Light").Enabled ~= lit or glows ~= lit then
				table.insert(bad, `lamp {name} is not {if lit then "lit" else "dark"}`)
			end
		end
		for name, side in SIDES do
			doors += 1
			local d = route(side[1], side[2])
			if (d ~= nil and d < 30) ~= (state.Doors[name] == "open") then
				table.insert(bad, `door {name} rule {state.Doors[name]} route {d and math.round(d) or "none"}`)
			end
		end
		local group = {}
		for name in AT do
			group[name] = name
		end
		local function find(x)
			while group[x] ~= x do
				x = group[x]
			end
			return x
		end
		for _, e in EDGES do
			if not e[3] or state.Doors[e[3]] == "open" then
				group[find(e[1])] = find(e[2])
			end
		end
		local names = {}
		for name in AT do
			table.insert(names, name)
		end
		table.sort(names)
		for i, a in names do
			for j = i + 1, #names do
				local b = names[j]
				if a == "road" then
					a, b = b, a
				end -- never from the road: the snowbank is a way in on purpose
				if a == "road" then
					continue
				end
				pairsN += 1
				local real, paper = route(AT[a], AT[b]) ~= nil, find(a) == find(b)
				if real ~= paper then
					table.insert(bad, `{a} > {b}: place {real}, paper {paper}`)
				end
				a = names[i]
			end
		end
		table.insert(out, `{column}: {doors} doors, {pairsN} pairs, {#bad} differences {table.concat(bad, "; ")}`)
	end
	return table.concat(out, "\n")
end
-- Every place a body can stand, on a grid, against DropSpot. A place without a spot of its own is fine while a good one is
-- near (the case then goes to the carrier's last good ground); far from any is a finding.
local GRID, NEAR = 3, 10
M.spots = {} -- floor name -> a good spot in the middle of it
M.floors = function()
	local DropSpot = require(game.ServerScriptService.Server.DropSpot)
	local rooms, graybox = workspace.Facility.Rooms, { workspace.M8Blockout, workspace.M8Chapter.Lift }
	local world = { rooms, graybox[1], graybox[2] }
	local box = OverlapParams.new()
	box.FilterType, box.RespectCanCollide = Enum.RaycastFilterType.Include, true
	box.FilterDescendantsInstances = world
	local floors, good, bad = {}, {}, {}
	for x = -135, 100, GRID do
		task.wait()
		for z = -230, 236, GRID do
			local from = V(x, 10, z)
			while from.Y > -115 do
				local ray = RaycastParams.new()
				ray.FilterType, ray.RespectCanCollide = Enum.RaycastFilterType.Include, true
				ray.FilterDescendantsInstances = world
				local hit = workspace:Raycast(from, V(0, -115 - from.Y, 0), ray)
				if not hit then
					break
				end
				from = hit.Position - V(0, 0.5, 0)
				local body = CFrame.new(hit.Position + V(0, 3, 0))
				if hit.Normal.Y > 0.6 and #workspace:GetPartBoundsInBox(body, V(2, 5, 2), box) == 0 then
					local at = hit.Instance
					while at.Parent ~= rooms and at.Parent ~= graybox[1] and at.Parent ~= workspace.M8Chapter do
						at = at.Parent
					end
					local name = `{at.Name} {math.round(hit.Position.Y / 4) * 4}`
					floors[name] = floors[name] or { good = {}, bad = 0, far = {}, why = {} }
					if DropSpot(rooms, hit.Position + V(0, 3, 0), graybox) then
						table.insert(floors[name].good, hit.Position)
						table.insert(good, hit.Position)
					else
						floors[name].bad += 1
						table.insert(bad, { name = name, at = hit.Position, part = hit.Instance.Name })
					end
				end
			end
		end
	end
	local walkable = {} -- part name -> how many of its places without a spot can be walked to, and how far the case would go
	for n, b in bad do
		if n % 50 == 0 then
			task.wait()
		end
		local anchor, distance = nil, math.huge
		for _, a in AT do
			if math.abs(a.Y - b.at.Y) < 20 and (a - b.at).Magnitude < distance then
				anchor, distance = a, (a - b.at).Magnitude
			end
		end
		if anchor and route(anchor, b.at) then
			local best = math.huge
			for _, g in good do
				if math.abs(g.Y - b.at.Y) < 5 then
					best = math.min(best, (g - b.at).Magnitude)
				end
			end
			local key = `{b.name}/{b.part}`
			local w = walkable[key] or { n = 0, far = 0 }
			walkable[key] = w
			w.n += 1
			if best > w.far then
				w.far, w.at = best, b.at
			end
			if best > NEAR then
				table.insert(floors[b.name].far, `{b.part} {b.at}`)
			end
		end
	end
	local out, findings = {}, 0
	table.clear(M.spots)
	for name, f in floors do
		if #f.good > 0 then
			local middle = V(0, 0, 0)
			for _, g in f.good do
				middle += g / #f.good
			end
			table.sort(f.good, function(a, b)
				return (a - middle).Magnitude < (b - middle).Magnitude
			end)
			M.spots[name] = f.good[1]
		end
		findings += #f.far
		table.insert(
			out,
			`{name}: {#f.good} spots, {f.bad} without{if #f.far > 0
				then ` FAR: {table.concat(f.far, "; ", 1, math.min(3, #f.far))}`
				else ""}`
		)
	end
	table.sort(out)
	for key, w in walkable do
		table.insert(
			out,
			`walkable without a spot: {key} x{w.n}, nearest spot up to {math.round(w.far)} studs ({w.at})`
		)
	end
	return `{#good} spots, {#bad} places without one, {findings} of them walkable and more than {NEAR} studs from a spot\n`
		.. table.concat(out, "\n")
end
-- One real body, the real case: set down and picked up again on every floor of M.spots, with all server checks.
M.recover = function(player)
	local R = require(script.Parent.ChapterRun)
	if next(M.spots) == nil then
		M.floors()
	end
	M.drive("Records")
	R.Facts({ "clearanceA", "clearanceB" })
	R.Place(player, V(0, -100, -190.5))
	SS.VaultTest:Invoke("Trigger", { player })
	R.Until(function()
		return SS.VaultTest:Invoke().State == "Open"
	end, 30)
	R.Place(player, V(-5, -100, -206))
	local bad, n = {}, 0
	local first = R.Case("Take", player)
	if first ~= "accepted" then
		return `first take: {first}`
	end
	for name, at in M.spots do
		if at.Y < -60 and at.Y > -99 and not string.find(name, "Stair") and not string.find(name, "HornHall") then
			continue -- the top of a facility ceiling
		end
		n += 1
		for _ = 1, 3 do -- a server move of a walking player is sometimes thrown back
			R.Place(player, at)
			if (R.Root(player).Position - at).Magnitude < 5 then
				break
			end
		end
		local down = R.Case("Request", player, "SetDown")
		local where = SS.EvidenceTest:Invoke().Position
		local up = R.Case("Take", player)
		if down ~= "accepted" or up ~= "accepted" or (where - at).Magnitude > 6 then
			table.insert(bad, `{name}: down {down}, {math.round((where - at).Magnitude)} studs off, up {up}`)
			if SS.EvidenceTest:Invoke().Holder ~= player.UserId then
				R.Place(player, where)
				R.Case("Take", player)
			end
		end
	end
	return `{n} floors, {#bad} failed\n{table.concat(bad, "\n")}`
end
return M
