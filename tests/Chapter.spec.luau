--!strict
-- Contract: src/server/Chapter.luau and Config/Chapter. The second half searches every state a team can reach on a small
-- map of the chapter and proves that the way out can still be reached from each one, deaths and returns included. The map
-- is on paper: tests/README.md and docs/m8_b1/route_check.luau cover the real place.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Config = require(ReplicatedStorage.Shared.Config.Chapter)
local Objective = require(ReplicatedStorage.Shared.Objective)
local Chapter = require(ServerScriptService.Server.Chapter)

type State = Chapter.State

-- The map: both ways unless oneWay. inside: the side a door with that rule opens from.
type Edge = { from: string, to: string, door: string?, inside: string?, oneWay: boolean? }
local PLACES: { Edge } = {
	{ from = "road", to = "gatehouse", oneWay = true }, -- the arrival over the snowbank
	{ from = "gatehouse", to = "yard" },
	{ from = "yard", to = "road", door = "OuterGate" },
	{ from = "gatehouse", to = "generator", door = "Culvert" },
	{ from = "yard", to = "generator" },
	{ from = "generator", to = "headworks", door = "Lane" },
	{ from = "yard", to = "house" },
	{ from = "house", to = "workroom", door = "WorkroomMain" },
	{ from = "house", to = "workroom", door = "WorkroomInner", inside = "workroom" },
	{ from = "yard", to = "hut" },
	{ from = "yard", to = "headworks" },
	{ from = "headworks", to = "terrace" },
	{ from = "terrace", to = "hut" },
	{ from = "landing", to = "corridor" },
	{ from = "landing", to = "workstation", door = "LandingPassage" },
	{ from = "corridor", to = "power" },
	{ from = "corridor", to = "archive", door = "RecordsEntry", inside = "archive" },
	{ from = "corridor", to = "archive", door = "RecordsSecond", inside = "archive" },
	{ from = "corridor", to = "antechamber", door = "CheckpointShutter" },
	{ from = "power", to = "tunnel" },
	{ from = "antechamber", to = "tunnel" },
	{ from = "tunnel", to = "gallery", door = "GalleryMain", inside = "gallery" },
	{ from = "gallery", to = "workstation" },
	{ from = "gallery", to = "lobby" },
	{ from = "lobby", to = "stair", door = "StairLower" },
	{ from = "stair", to = "terrace", door = "StairUpper" },
}
-- Where a fact is set. The lift, the broadcast and the gate are moves of their own below.
local AT: { [string]: string } = {
	keepersKey = "gatehouse",
	map = "gatehouse",
	stationPower = "generator",
	hisCall = "hut",
	hammers = "house",
	duet = "house",
	card = "workroom",
	sealReleased = "headworks",
	culvertBolt = "generator",
	laneBolt = "headworks",
	facilityPower = "power",
	landingBolt = "workstation",
	clearanceA = "archive",
	clearanceB = "gallery",
}
local PAD_AT: { [string]: string } = {
	Road = "road",
	Gatehouse = "gatehouse",
	Landing = "landing",
	Archive = "archive",
	Headworks = "headworks",
	StairHouse = "terrace",
}
local UNDERGROUND: { [string]: boolean } = {}
for _, name in
	{
		"landing",
		"corridor",
		"power",
		"archive",
		"antechamber",
		"tunnel",
		"gallery",
		"workstation",
		"lobby",
	}
do
	UNDERGROUND[name] = true
end

local PLACE: { [any]: boolean } = {}
local SURFACE: { [any]: boolean } = {} -- above ground and out of the maintenance stair
for _, edge in PLACES do
	for _, place in { edge.from, edge.to } do
		PLACE[place] = true
		SURFACE[place] = not UNDERGROUND[place] and place ~= "stair"
	end
end

local function copy(state: State): State
	return {
		facts = table.clone(state.facts),
		circuits = table.clone(state.circuits),
		escape = state.escape,
		checkpoint = state.checkpoint,
	}
end

-- One world: the chapter state, where each player is ("dead" while waiting for a return) and where the case is
-- ("vault", a place, "machine", or the number of the player who holds it).
type World = { state: State, at: { string }, case: any }

local BOLT_FACTS: { [string]: boolean } = {}
for _, fact in Config.Bolts do
	BOLT_FACTS[fact] = true
end

-- Two states with the same key behave the same. From the evidence on every bolted and powered door is open (its own test
-- below), so bolts and circuits no longer tell states apart.
local function chapterKey(state: State): string
	local parts = {}
	for fact in state.facts do
		if not (state.escape and BOLT_FACTS[fact]) then
			table.insert(parts, fact)
		end
	end
	table.sort(parts)
	if not state.escape then
		for _, name in Config.Circuits.Names do
			table.insert(parts, if state.circuits[name] then "1" else "0")
		end
	end
	table.insert(parts, state.escape or "-")
	table.insert(parts, state.checkpoint)
	return table.concat(parts, ",")
end

-- Doors and possible steps depend on the chapter only, so they are worked out once per chapter state.
local function newSearch(escape: string)
	local cache: { [string]: any } = {}
	local search = {}

	function search.key(world: World): string
		return `{chapterKey(world.state)}|{table.concat(world.at, ",")}|{world.case}`
	end

	local function chapter(state: State): any
		local id = chapterKey(state)
		local known = cache[id]
		if known then
			return known
		end
		local moves: { [string]: { string } } = {}
		local function add(from: string, to: string)
			moves[from] = moves[from] or {}
			table.insert(moves[from], to)
		end
		for _, edge in PLACES do
			local rule = if edge.door then Chapter.Door(state, edge.door) else "open"
			local from, to, inside = edge.from, edge.to, edge.inside
			if rule == "open" or (rule == "inside" and inside == from) then
				add(from, to)
			end
			if not edge.oneWay and (rule == "open" or (rule == "inside" and inside == to)) then
				add(to, from)
			end
		end
		local steps: { [string]: { State } } = {}
		for fact, place in AT do
			local after = copy(state)
			if Chapter.Complete(after, fact) == nil then
				steps[place] = steps[place] or {}
				table.insert(steps[place], after)
			end
		end
		for _, name in Config.Circuits.Names do
			for _, on in { true, false } do
				local after = copy(state)
				if Chapter.SetCircuit(after, name, on) == nil then
					steps.antechamber = steps.antechamber or {}
					table.insert(steps.antechamber, after)
				end
			end
		end
		known = { moves = moves, steps = steps }
		cache[id] = known
		return known
	end

	-- Every world one action away. goal: the team left through the gate.
	function search.next(world: World): ({ World }, boolean)
		local list: { World } = {}
		local state, at, case = world.state, world.at, world.case
		local rules = chapter(state)
		local function put(newState: State, newAt: { string }, newCase: any)
			table.insert(list, { state = newState, at = newAt, case = newCase })
		end
		local function moved(i: number, place: string): { string }
			local new = table.clone(at)
			new[i] = place
			return new
		end
		local function together(place: string): boolean
			local alive = 0
			for _, p in at do
				if p == place then
					alive += 1
				elseif p ~= "dead" then
					return false
				end
			end
			return alive > 0
		end
		local function all(place: string): { string } -- the living move, the dead keep waiting
			local new = {}
			for i, p in at do
				new[i] = if p == "dead" then "dead" else place
			end
			return new
		end
		local function secured(id: string)
			local after = copy(state)
			if Chapter.Secure(after, id) == nil then
				put(after, at, case)
			end
		end
		local waiting = false
		for i, place in at do
			if place == "dead" then
				waiting = true
				continue
			end
			for _, to in rules.moves[place] or {} do
				put(state, moved(i, to), case)
			end
			for _, after in rules.steps[place] or {} do
				put(after, at, case)
			end
			if case == place then
				put(state, at, i)
			end
			if place == "antechamber" and case == "vault" then
				local after = copy(state)
				if Chapter.Complete(after, "evidence", escape) == nil then
					put(after, at, i)
				end
			end
			if case == i then
				put(state, at, place) -- set down, handed over (taken by another) or lost
				if place == "hut" then
					local after = copy(state)
					if Chapter.Complete(after, "broadcastStarted") == nil then
						put(after, at, "machine")
					end
				end
			end
			-- Death: a carried case stays there, or goes to the checkpoint.
			local pad = PAD_AT[Chapter.ReturnPad(state) :: string]
			put(state, moved(i, "dead"), if case == i then place else case)
			if case == i then
				put(state, moved(i, "dead"), pad)
			end
		end
		if PLACE[case] then -- untouched for too long, or everyone dead: the checkpoint
			put(state, at, PAD_AT[Chapter.ReturnPad(state) :: string])
		end
		if case == "machine" then -- runs to its deadline with nobody near
			local after = copy(state)
			Chapter.Complete(after, "broadcastDone")
			put(after, at, "hut")
		end
		if waiting then -- one return brings back everyone who waits
			local pad = PAD_AT[Chapter.ReturnPad(state) :: string]
			local new = {}
			for i, p in at do
				new[i] = if p == "dead" then pad else p
			end
			put(state, new, case)
		end
		if together("gatehouse") then
			secured("gatehouse")
		end
		if together("archive") then
			secured("archive")
		end
		-- The lift goes down once, and up only with the case and never in Venting.
		if together("headworks") and not state.facts.descended then
			local after = copy(state)
			if Chapter.Complete(after, "descended") == nil then
				put(after, all("landing"), case)
			end
		end
		local held = type(case) == "number"
		if held and together("landing") and state.escape and state.escape ~= "Venting" then
			local after = copy(state)
			if Chapter.Complete(after, "surfaced") == nil then
				put(after, all("headworks"), case)
			end
		end
		-- Venting: by the stair. Everyone living and the case are above ground, wherever that is, held or not.
		local above = SURFACE[if held then at[case] else case] == true
		local living = 0
		for _, place in at do
			living += if place == "dead" then 0 else 1
			above = above and (place == "dead" or SURFACE[place] == true)
		end
		if above and living > 0 and state.escape == "Venting" then
			local after = copy(state)
			if Chapter.Complete(after, "surfaced") == nil then
				put(after, at, case)
			end
		end
		return list, held and state.facts.broadcastDone == true and together("road")
	end

	return search
end

-- Explores everything reachable from `first` and returns how many worlds there are, how many cannot reach the goal, and
-- one example of those. check runs on every world.
local function explore(escape: string, first: World, check: ((World) -> ())?): (number, number, string?)
	local search = newSearch(escape)
	local index: { [string]: number } = { [search.key(first)] = 1 }
	local worlds, before, goals = { first }, { {} :: { number } }, {}
	local i = 1
	while i <= #worlds do
		if check then
			check(worlds[i])
		end
		local list, goal = search.next(worlds[i])
		if goal then
			table.insert(goals, i)
		end
		for _, world in list do
			local key = search.key(world)
			local known = index[key]
			if not known then
				table.insert(worlds, world)
				known = #worlds
				index[key] = known
				before[known] = {}
			end
			table.insert(before[known], i)
		end
		i += 1
	end
	local ok: { [number]: boolean } = {}
	local queue = goals
	for _, goal in goals do
		ok[goal] = true
	end
	local q = 1
	while q <= #queue do
		for _, from in before[queue[q]] do
			if not ok[from] then
				ok[from] = true
				table.insert(queue, from)
			end
		end
		q += 1
	end
	local stuck, example = 0, nil
	for n, world in worlds do
		if not ok[n] then
			stuck += 1
			example = example or search.key(world)
		end
	end
	return #worlds, stuck, example
end

-- The objective line of one living player in this world: there is always one, and it never names a step that the chapter
-- would refuse now.
local function guided(world: World, expect: any)
	local state, at, case = world.state, world.at[1], world.case
	local leads = Objective.Leads({
		facts = state.facts,
		escape = state.escape,
		outside = at == "road",
		underground = UNDERGROUND[at] == true,
		case = if case == "vault"
			then "InVault"
			elseif case == "machine" then "InMachine"
			else if type(case) == "number" then "Held" else "Dropped",
	})
	expect.truthy(#leads > 0)
	for _, lead in leads do
		if lead.Fact and lead.Fact ~= "descended" then
			expect.equal(Chapter.Refusal(state, lead.Fact), nil)
		end
	end
end

local function with(facts: { string }, escape: string?): State
	local state = Chapter.New()
	for _, fact in facts do
		local refusal = Chapter.Complete(state, fact, escape)
		assert(refusal == nil, `{fact}: {refusal}`)
	end
	return state
end

local TO_DUET = { "stationPower", "hisCall", "hammers", "duet" }
local TO_SEAL = { "stationPower", "hisCall", "hammers", "duet", "card", "keepersKey", "map", "sealReleased" }
local function join(a: { string }, b: { string }): { string }
	return table.move(b, 1, #b, #a + 1, table.clone(a))
end
local TO_POWER = join(TO_SEAL, { "descended", "facilityPower" })
local TO_EVIDENCE = join(TO_POWER, { "clearanceA", "clearanceB", "evidence" })

return function(t: any)
	local expect = t.expect

	t.test("a fact is refused until everything it needs is set, then set exactly once", function()
		local state = Chapter.New()
		expect.equal(Chapter.Complete(state, "hisCall"), "needs stationPower")
		expect.equal(Chapter.Complete(state, "stationPower"), nil)
		expect.equal(Chapter.Complete(state, "hisCall"), nil)
		expect.equal(Chapter.Complete(state, "hisCall"), "done")
		expect.equal(Chapter.Complete(state, "nonsense"), "unknown")
		expect.falsy(state.facts.nonsense)
	end)

	t.test("no fact can be set from a new expedition without its needs", function()
		for fact, rule in Config.Facts do
			local refusal = Chapter.Refusal(Chapter.New(), fact)
			expect.equal(refusal == nil, #rule.Needs == 0)
		end
	end)

	t.test("the duet needs only physical work: no clue is ever required for anything", function()
		for fact, rule in Config.Facts do
			for _, need in rule.Needs do
				local source = Config.Facts[need]
				expect.truthy(source) -- every need exists
				if not rule.Optional then
					expect.falsy(source.Optional)
				end
			end
			expect.equal(string.sub(fact, 1, 4) == "clue" and not rule.Optional, false)
		end
		expect.equal(#Config.Facts.duet.Needs, 2)
	end)

	t.test("whatever is needed below from above is covered by the seal's own requirements", function()
		local covered: { [string]: boolean } = {}
		local function cover(fact: string)
			covered[fact] = true
			for _, need in Config.Facts[fact].Needs do
				cover(need)
			end
		end
		cover("sealReleased")
		for fact, place in AT do
			if UNDERGROUND[place] then
				for _, need in Config.Facts[fact].Needs do
					expect.truthy(covered[need] or UNDERGROUND[AT[need] or ""] or need == "descended")
				end
			end
		end
		expect.truthy(covered.map)
	end)

	t.test("the evidence fixes one valid escape state for good", function()
		local state = with(join(TO_POWER, { "clearanceA", "clearanceB" }))
		expect.equal(Chapter.Complete(state, "evidence"), "escape")
		expect.equal(Chapter.Complete(state, "evidence", "Flood"), "escape")
		expect.falsy(state.facts.evidence)
		expect.equal(Chapter.Complete(state, "evidence", "Lockdown"), nil)
		expect.equal(state.escape, "Lockdown")
		expect.equal(Chapter.Complete(state, "evidence", "Venting"), "done")
		expect.equal(state.escape, "Lockdown")
	end)

	t.test("circuits: only with facility power, two at most, set rather than toggled", function()
		local state = with(join(TO_SEAL, { "descended" }))
		expect.equal(Chapter.SetCircuit(state, "records", true), "needs facilityPower")
		Chapter.Complete(state, "facilityPower")
		expect.truthy(state.circuits.lights)
		expect.equal(Chapter.SetCircuit(state, "records", true), nil)
		expect.equal(Chapter.SetCircuit(state, "records", true), "done") -- a second player asking changes nothing
		expect.equal(Chapter.SetCircuit(state, "gallery", true), "overload")
		expect.equal(Chapter.SetCircuit(state, "lights", false), nil)
		expect.equal(Chapter.SetCircuit(state, "gallery", true), nil)
		expect.equal(Chapter.SetCircuit(state, "vault", true), "unknown")
		expect.equal(Chapter.Door(state, "RecordsEntry"), "open")
		expect.equal(Chapter.Door(state, "GalleryMain"), "open")
	end)

	t.test("a circuit switched off shuts the door from outside only, and a clearance stays", function()
		local state = with(join(TO_POWER, { "clearanceA" }))
		Chapter.SetCircuit(state, "records", true)
		Chapter.SetCircuit(state, "records", false)
		expect.equal(Chapter.Door(state, "RecordsEntry"), "inside")
		expect.equal(Chapter.Door(state, "RecordsSecond"), "inside")
		expect.truthy(state.facts.clearanceA)
	end)

	t.test("the final act opens every powered door and shortcut, whatever the players had done", function()
		for _, escape in Config.Escape.States do
			local state = with(TO_EVIDENCE, escape)
			expect.equal(Chapter.SetCircuit(state, "lights", false), "override")
			for _, door in { "RecordsEntry", "RecordsSecond", "GalleryMain", "LandingPassage", "Culvert", "Lane" } do
				expect.equal(Chapter.Door(state, door), "open")
			end
			expect.equal(Chapter.Door(state, "CheckpointShutter"), if escape == "Lockdown" then "shut" else "open")
			expect.equal(Chapter.Door(state, "StairLower"), if escape == "Venting" then "open" else "shut")
			expect.equal(Chapter.Door(state, "Seal"), if escape == "Venting" then "shut" else "lift")
			expect.equal(Chapter.Door(state, "OuterGate"), "shut")
			expect.equal(Chapter.Complete(state, "broadcastStarted"), "needs surfaced") -- nobody gets ahead of the lift
			Chapter.Complete(state, "surfaced")
			Chapter.Complete(state, "broadcastStarted")
			expect.equal(Chapter.Door(state, "OuterGate"), "shut") -- started is not finished
			Chapter.Complete(state, "broadcastDone")
			expect.equal(Chapter.Door(state, "OuterGate"), "open")
			expect.equal(Chapter.Door(state, "CheckpointShutter"), if escape == "Lockdown" then "shut" else "open")
			expect.equal(Chapter.Door(state, "StairUpper"), if escape == "Venting" then "open" else "shut")
		end
	end)

	t.test("every door has a known rule in every column", function()
		local rules = { shut = true, open = true, inside = true, bolt = true, circuit = true, lift = true, same = true }
		for door, row in Config.Doors do
			expect.equal(#row, #Config.DoorColumns)
			for i, rule in row do
				expect.truthy(rules[rule])
				expect.equal(rule == "same" and i ~= #row, false)
				expect.equal(rule == "bolt" and Config.Facts[Config.Bolts[door] or ""] == nil, false)
				expect.equal(rule == "circuit" and Config.DoorCircuits[door] == nil, false)
			end
		end
	end)

	t.test("the evidence, and so the vault, needs facility power and both clearances, in any order", function()
		local needs = { "facilityPower", "clearanceA", "clearanceB" }
		expect.equal(#Config.Facts.evidence.Needs, #needs)
		for _, missing in { "clearanceA", "clearanceB" } do
			local facts = join(TO_POWER, { if missing == "clearanceA" then "clearanceB" else "clearanceA" })
			expect.equal(Chapter.Refusal(with(facts), "evidence"), `needs {missing}`)
		end
		expect.equal(Chapter.Refusal(with(TO_SEAL), "evidence"), "needs facilityPower")
		expect.equal(Chapter.Refusal(with(join(TO_POWER, { "clearanceB", "clearanceA" })), "evidence"), nil)
	end)

	t.test("the corridor lights follow their circuit and fail in Blackout alone", function()
		expect.truthy(Chapter.Lit(Chapter.New()))
		local state = with(TO_POWER)
		Chapter.SetCircuit(state, "lights", false)
		expect.falsy(Chapter.Lit(state))
		expect.falsy(Chapter.Lit(with(TO_EVIDENCE, "Blackout")))
		expect.truthy(Chapter.Lit(with(TO_EVIDENCE, "Lockdown")))
		expect.truthy(Chapter.Lit(with(TO_EVIDENCE, "Venting")))
	end)

	t.test("every fact and circuit has a name for the screen", function()
		for _, rule in Config.Facts do
			expect.truthy(#rule.Label > 0)
		end
		for _, name in Config.Circuits.Names do
			expect.truthy(Config.CircuitLabels[name])
		end
	end)

	-- Runs only where the graybox is loaded.
	t.test("the door table matches the parts in the place", function()
		local blockout = workspace:FindFirstChild("M8Blockout")
		if not blockout then
			return
		end
		for door, row in Config.Doors do
			local part = (blockout :: any).Doors:FindFirstChild(door)
			expect.truthy(part)
			for i, column in Config.DoorColumns do
				local rule = row[i]
				local shown = part:GetAttribute(column)
				if rule == "same" then
					expect.equal(shown, nil)
				elseif rule == "shut" or rule == "open" then
					expect.equal(shown, rule)
				elseif rule == "bolt" then
					expect.truthy(shown == "rule" or shown == "shut") -- the plan's "bolted"
				elseif rule == "lift" then
					expect.truthy(shown) -- shut, a rule, or open for the lift
				else
					expect.equal(shown == "rule" or (shown == "shut" and column == "Exploration"), true)
				end
			end
		end
	end)

	t.test("checkpoints only move forward, and a level change secures its own at once", function()
		local state = with(TO_DUET)
		expect.equal(state.checkpoint, "road")
		expect.equal(Chapter.Secure(state, "archive"), "needs facilityPower")
		expect.equal(Chapter.Secure(state, "landing"), "needs descended")
		expect.equal(Chapter.Secure(state, "gatehouse"), nil)
		expect.equal(Chapter.Secure(state, "road"), "done")
		state = with(TO_POWER)
		expect.equal(state.checkpoint, "landing") -- with descended, no second call
		expect.equal(Chapter.Secure(state, "gatehouse"), "done")
		expect.equal(Chapter.Secure(state, "archive"), nil)
		state = with(join(TO_EVIDENCE, { "surfaced" }), "Blackout")
		expect.equal(state.checkpoint, "surfacing")
		expect.equal(Chapter.Secure(state, "archive"), "done")
	end)

	t.test("a return falls back on its own level only, and otherwise waits", function()
		local state = with(TO_POWER)
		expect.equal(Chapter.ReturnPad(state), "Landing")
		expect.equal(Chapter.ReturnPad(state, { Landing = true }), nil) -- never the gatehouse above the seal
		Chapter.Secure(state, "archive")
		expect.equal(Chapter.ReturnPad(state, { Archive = true }), "Landing")
		expect.equal(Chapter.ReturnPad(state, { Archive = true, Landing = true }), nil)
		expect.equal(Chapter.ReturnPad(with(join(TO_EVIDENCE, { "surfaced" }), "Venting")), "StairHouse")
		expect.equal(Chapter.ReturnPad(with(join(TO_EVIDENCE, { "surfaced" }), "Lockdown")), "Headworks")
	end)

	-- Alone: every order of every step, every circuit choice, death anywhere, in each escape state.
	for _, escape in Config.Escape.States do
		t.test(`alone, {escape}: the way out stays open from every reachable state`, function()
			local count, stuck, example = explore(
				escape,
				{ state = Chapter.New(), at = { "road" }, case = "vault" },
				function(world)
					-- Never a living player above and a checkpoint below, or the other way round, before the evidence.
					if not world.state.facts.evidence and world.at[1] ~= "dead" then
						local pad = PAD_AT[Chapter.ReturnPad(world.state) :: string]
						expect.equal(UNDERGROUND[pad] == true, UNDERGROUND[world.at[1]] == true)
					end
					if world.at[1] ~= "dead" then
						guided(world, expect)
					end
				end
			)
			print(`[Chapter spec] alone, {escape}: {count} states, {stuck} without a way out {example or ""}`)
			expect.truthy(count > 500)
			expect.equal(stuck, 0)
		end)
	end

	-- Two players from the landing on, split in every way: one switches circuits while the other is inside, one dies, the
	-- case is dropped or carried by either. (Above ground nothing separates them: the lift takes both or nobody.)
	for _, escape in Config.Escape.States do
		t.test(`two players, {escape}: no split, death or circuit traps either`, function()
			local first =
				{ state = with(join(TO_SEAL, { "descended" })), at = { "landing", "landing" }, case = "vault" }
			local count, stuck, example = explore(escape, first)
			print(`[Chapter spec] two players, {escape}: {count} states, {stuck} without a way out {example or ""}`)
			expect.truthy(count > 5000)
			expect.equal(stuck, 0)
		end)
	end

	t.test("the search itself finds a softlock when there is one", function()
		-- The same world with the map left above and no longer reachable: clearance B can never be had.
		local state = with(join(TO_SEAL, { "descended" }))
		state.facts.map = nil :: any
		local _, stuck = explore("Blackout", { state = state, at = { "landing" }, case = "vault" })
		expect.truthy(stuck > 0)
	end)
end
