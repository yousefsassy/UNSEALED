-- M8-B2: does the real place behave like the door table? Studio MCP execute_luau on the SERVER during Play (Expedition
-- phase). Paste SETUP, then `return _G.check(columns)` with one to four columns per call (about 12 s each).
-- For every column it drives the real services to that state (Studio hooks), waits for the navigation mesh, and compares:
--   doors   the way between the two sides of each door: short when the rule says open, none or a long detour otherwise
--   places  every pair of places: connected in the navigation mesh exactly when the paper map (Chapter.spec) says so
-- One-way ("inside") doors count as shut here, because they are solid; the walking checks prove their one direction.
local PS = game:GetService("PathfindingService")
local SS = game:GetService("ServerStorage")
local V = Vector3.new
local SIDES = { -- floor points on both sides of each door
	OuterGate = { V(0, -36, 183), V(0, -36, 199) }, WorkroomMain = { V(-87, -36, 121.5), V(-99, -36, 122) },
	WorkroomInner = { V(-105.5, -36, 105), V(-105.5, -36, 117) }, Culvert = { V(60, -36, 100), V(60, -41, 113) },
	Lane = { V(11, -36, 15), V(24, -36, 15) }, RecordsEntry = { V(9, -100, -84), V(21, -100, -84) },
	RecordsSecond = { V(2, -100, -48), V(14, -100, -48) }, GalleryMain = { V(-57, -100, -132), V(-69, -100, -132) },
	LandingPassage = { V(-41, -100, -42), V(-53, -100, -42) }, CheckpointShutter = { V(0, -100, -104), V(0, -100, -116) },
	StairLower = { V(-97, -100, -60), V(-97, -100, -50) }, StairUpper = { V(-88, -28, -44), V(-97, -28, -44) },
}
local AT = {
	road = V(0, -36, 226), gatehouse = V(-10, -36, 150), yard = V(0, -36, 120), generator = V(70, -36, 86),
	headworks = V(0, -36, 30), house = V(-70, -36, 103), workroom = V(-106, -36, 127), hut = V(-58, -36, 38),
	terrace = V(-60, -28, -50), landing = V(0, -100, -8), corridor = V(0, -100, -42), power = V(-50, -100, -85),
	archive = V(45, -100, -55), antechamber = V(0, -100, -130), tunnel = V(-57, -100, -118), gallery = V(-108, -100, -98),
	workstation = V(-60, -100, -48), lobby = V(-107, -100, -61), stair = V(-97, -100, -48),
}
local EDGES = { -- the spec's PLACES, without the one-way arrival
	{ "gatehouse", "yard" }, { "yard", "road", "OuterGate" }, { "gatehouse", "generator", "Culvert" }, { "yard", "generator" },
	{ "generator", "headworks", "Lane" }, { "yard", "house" }, { "house", "workroom", "WorkroomMain" },
	{ "house", "workroom", "WorkroomInner" }, { "yard", "hut" }, { "yard", "headworks" }, { "headworks", "terrace" },
	{ "terrace", "hut" }, { "landing", "corridor" }, { "landing", "workstation", "LandingPassage" }, { "corridor", "power" },
	{ "corridor", "archive", "RecordsEntry" }, { "corridor", "archive", "RecordsSecond" },
	{ "corridor", "antechamber", "CheckpointShutter" }, { "power", "tunnel" }, { "antechamber", "tunnel" },
	{ "tunnel", "gallery", "GalleryMain" }, { "gallery", "workstation" }, { "gallery", "lobby" },
	{ "lobby", "stair", "StairLower" }, { "stair", "terrace", "StairUpper" },
}
local DUET = { "stationPower", "hisCall", "hammers", "duet" }
local DOWN = { "card", "keepersKey", "map", "sealReleased", "descended" }
local END = { "facilityPower", "clearanceA", "clearanceB", "evidence" }
local BOLTS = { "culvertBolt", "laneBolt", "landingBolt" }
_G.columns = { -- facts in order, circuits to set, escape state
	Exploration = { {} }, Recognition = { DUET }, Underground = { DUET, DOWN },
	Powered = { DUET, DOWN, { "facilityPower" } }, Circuits = { DUET, DOWN, { "facilityPower" }, on = { "records", "gallery" } },
	Records = { DUET, DOWN, { "facilityPower" }, on = { "records" } }, Bolts = { DUET, DOWN, BOLTS },
	Blackout = { DUET, DOWN, END }, Lockdown = { DUET, DOWN, END }, Venting = { DUET, DOWN, END },
	BlackoutB = { DUET, DOWN, END, { "broadcastStarted", "broadcastDone" } },
	LockdownB = { DUET, DOWN, END, { "broadcastStarted", "broadcastDone" } },
	VentingB = { DUET, DOWN, END, { "broadcastStarted", "broadcastDone" } },
}
_G.fresh = function(escape) -- a new expedition, running
	SS:SetAttribute("RoundAdmitTime", 0.5)
	SS:SetAttribute("EscapeState", escape)
	SS.RoundTest:Invoke("Reset")
	local t = os.clock()
	repeat task.wait(0.1) until workspace:GetAttribute("Phase") == "Expedition" or os.clock() - t > 20
	return workspace:GetAttribute("Phase")
end
_G.drive = function(column)
	local set = _G.columns[column]
	_G.fresh(string.match(column, "^(%u%l+)"))
	local T = SS.ChapterTest
	for _, list in ipairs(set) do
		for _, fact in ipairs(list) do
			local r = T:Invoke("Complete", fact)
			assert(r.Refusal == nil, `{column}: {fact} {r.Refusal}`)
		end
	end
	if set.on then
		T:Invoke("Circuit", "lights", false)
		for _, name in set.on do assert(T:Invoke("Circuit", name, true).Refusal == nil, name) end
	end
	task.wait(2.5) -- navigation mesh
	return T:Invoke()
end
local function route(a, b)
	local P = PS:CreatePath({ AgentRadius = 1.5, AgentHeight = 5, AgentCanJump = false })
	local ok = pcall(P.ComputeAsync, P, a + V(0, 2, 0), b + V(0, 2, 0))
	if not ok or P.Status ~= Enum.PathStatus.Success then return nil end
	local w, d = P:GetWaypoints(), 0
	for i = 2, #w do d += (w[i].Position - w[i - 1].Position).Magnitude end
	return d
end
_G.check = function(list)
	local out = {}
	for _, column in list do
		local state = _G.drive(column)
		local bad, doors, pairsN = {}, 0, 0
		for name, rule in state.Doors do -- the parts themselves
			local part = workspace.M8Blockout.Doors[name]
			local open = rule == "open"
			if part.CanCollide == open or part.CanQuery == open or (part.Transparency == 1) ~= open then
				table.insert(bad, `part {name} is not {rule}`)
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
		for name in AT do group[name] = name end
		local function find(x) while group[x] ~= x do x = group[x] end return x end
		for _, e in EDGES do
			if not e[3] or state.Doors[e[3]] == "open" then group[find(e[1])] = find(e[2]) end
		end
		local names = {}
		for name in AT do table.insert(names, name) end
		table.sort(names)
		for i, a in names do
			for j = i + 1, #names do
				local b = names[j]
				if a == "road" then a, b = b, a end -- never from the road: the snowbank is a way in on purpose
				if a == "road" then continue end
				pairsN += 1
				local real, paper = route(AT[a], AT[b]) ~= nil, find(a) == find(b)
				if real ~= paper then table.insert(bad, `{a} > {b}: place {real}, paper {paper}`) end
				a = names[i]
			end
		end
		table.insert(out, `{column}: {doors} doors, {pairsN} pairs, {#bad} differences {table.concat(bad, "; ")}`)
	end
	return table.concat(out, "\n")
end
return "ready"
