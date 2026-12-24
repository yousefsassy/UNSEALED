--!strict
-- Chapter 1 progression (pure data). Rules: src/server/Chapter.luau. The one writer of the live state: ChapterService.
-- Doors, checkpoints and the softlock spec (tests/Chapter.spec.luau) all derive from this file.
return {
	-- Every fact of an expedition; permanent once set. Needs: facts that must be set first, whoever asks. Nothing here may
	-- depend on having read a clue: a B2 stand-in may ask for clues, the duet itself never refuses (owner, #083).
	-- Label: how the screen names it, both as "requires" and once it is done.
	-- Optional: never needed by any fact or door that the way out depends on (checked by the spec).
	Facts = {
		-- Surface
		keepersKey = { Label = "KEEPER'S KEY", Needs = {} },
		map = { Label = "STATION MAP", Needs = {} },
		stationPower = { Label = "STATION POWER", Needs = {} }, -- the generator house: hut and headworks
		hisCall = { Label = "HIS CALL", Needs = { "stationPower" } },
		hammers = { Label = "PIANO HAMMERS", Needs = {} },
		duet = { Label = "THE DUET", Needs = { "hisCall", "hammers" } },
		card = { Label = "RELEASE CARD", Needs = { "duet" } },
		sealReleased = { Label = "SEAL RELEASE", Needs = { "stationPower", "keepersKey", "card", "map" } },
		clueTicket = { Label = "REPAIR TICKET", Needs = {}, Optional = true },
		clueInscription = { Label = "MIRROR INSCRIPTION", Needs = {}, Optional = true },
		cluePhotograph = { Label = "PHOTOGRAPH", Needs = {}, Optional = true },
		clueSongbook = { Label = "SONGBOOK", Needs = {}, Optional = true },
		musicBox = { Label = "MUSIC BOX", Needs = { "duet" }, Optional = true },
		culvertBolt = { Label = "CULVERT BOLT", Needs = {}, Optional = true },
		laneBolt = { Label = "LANE BOLT", Needs = {}, Optional = true },
		-- Underground
		descended = { Label = "DESCENT", Needs = { "sealReleased" } }, -- the lift arrived below with someone alive
		facilityPower = { Label = "FACILITY POWER", Needs = { "descended" } }, -- the main breaker; not the same power as stationPower
		landingBolt = { Label = "PASSAGE BOLT", Needs = { "descended" }, Optional = true },
		clearanceA = { Label = "CLEARANCE A", Needs = { "facilityPower" } },
		clearanceB = { Label = "CLEARANCE B", Needs = { "facilityPower", "map" } }, -- the map's bearing picks the horn
		evidence = { Label = "THE EVIDENCE", Needs = { "facilityPower", "clearanceA", "clearanceB" } }, -- starts the final act
		-- The way out
		surfaced = { Label = "RETURN TO THE SURFACE", Needs = { "evidence" } }, -- every living player and the case are up
		broadcastStarted = { Label = "BROADCAST STARTED", Needs = { "surfaced" } }, -- so nobody gets ahead of the lift
		broadcastDone = { Label = "BROADCAST FINISHED", Needs = { "broadcastStarted" } },
		escaped = { Label = "ESCAPE", Needs = { "broadcastDone" } },
	} :: { [string]: { Label: string, Needs: { string }, Optional: boolean? } },

	-- The escape state is fixed once, when the evidence is taken. C3a replaces Default with a seeded choice.
	-- Studio only: ServerStorage attribute EscapeState picks another.
	Escape = { States = { "Blackout", "Lockdown", "Venting" }, Default = "Blackout" },

	-- The terminal: at most Max circuits at a time. "lights" starts on: the corridor lamps are already lit before power,
	-- so the accepted look changes only when the players choose.
	Circuits = { Names = { "records", "gallery", "lights" }, Max = 2, AtStart = { "lights" } },
	CircuitLabels = {
		records = "RECORDS ARCHIVE DOOR",
		gallery = "LISTENING GALLERY DOOR",
		lights = "CORRIDOR LIGHTS",
	} :: { [string]: string },
	-- Facility.Rooms.MainCorridor.Lights on the "lights" circuit; they fail in Blackout. The red lamp and the glow from the
	-- checkpoint are emergency light and stay.
	CircuitLamps = { "Tube1", "Tube3", "JunctionCageLamp" },

	-- docs/M8_B1_PLAN_078B.md section 8. One rule per chapter column:
	--   shut | open
	--   inside    shut; always opens from the inside
	--   bolt      shut until Bolt is set from its side
	--   circuit   open while Circuit is on, otherwise inside
	--   lift      shut unless the released lift stands behind it (TransportService knows where the car is)
	--   same      the broadcast changes nothing: the escape column stays
	-- The place's parts say "shut" for a bolt in Exploration and for the seal in Underground; the plan's notes say bolts
	-- work from the first visit and the seal shuts behind the lift, which is what bolt and lift mean here.
	Doors = {
		OuterGate = { "shut", "shut", "shut", "shut", "shut", "shut", "open" },
		WorkroomMain = { "shut", "open", "open", "open", "open", "open", "open" },
		WorkroomInner = { "shut", "inside", "inside", "open", "open", "open", "open" },
		Culvert = { "bolt", "bolt", "bolt", "open", "open", "open", "open" },
		Lane = { "bolt", "bolt", "bolt", "open", "open", "open", "open" },
		Seal = { "lift", "lift", "lift", "lift", "lift", "shut", "same" },
		RecordsEntry = { "shut", "shut", "circuit", "open", "open", "open", "open" },
		RecordsSecond = { "shut", "shut", "inside", "open", "open", "open", "open" },
		GalleryMain = { "shut", "shut", "circuit", "open", "open", "open", "open" },
		LandingPassage = { "bolt", "bolt", "bolt", "open", "open", "open", "open" },
		CheckpointShutter = { "open", "open", "open", "open", "shut", "open", "same" },
		DamperLower = { "shut", "shut", "shut", "open", "open", "open", "open" },
		DamperUpper = { "shut", "shut", "shut", "open", "open", "open", "open" },
		StairLower = { "shut", "shut", "shut", "shut", "shut", "open", "same" },
		StairUpper = { "shut", "shut", "shut", "shut", "shut", "open", "same" },
	} :: { [string]: { string } },
	DoorColumns = { "Exploration", "Recognition", "Underground", "Blackout", "Lockdown", "Venting", "Broadcast" },
	Bolts = { Culvert = "culvertBolt", Lane = "laneBolt", LandingPassage = "landingBolt" } :: { [string]: string },
	DoorCircuits = { RecordsEntry = "records", GalleryMain = "gallery" } :: { [string]: string },

	-- Above this height a position is above ground, except in the maintenance stair (Workspace.M8Chapter.Stairwell).
	SurfaceY = -60,

	-- In order; the secured checkpoint only moves forward. Pad: where a return appears (Workspace.M8Chapter.Checkpoints).
	-- With: secured in the same step as this fact (the lift's arrival), so a return can never appear on the level the team
	-- just left. Needs: the fact without which it cannot be secured. Venting surfaces at the stair house instead.
	Checkpoints = {
		{ Id = "road", Level = "Surface", Pad = "Road" },
		{ Id = "gatehouse", Level = "Surface", Pad = "Gatehouse" },
		{ Id = "landing", Level = "Underground", Pad = "Landing", With = "descended" },
		{ Id = "archive", Level = "Underground", Pad = "Archive", Needs = "facilityPower" },
		{ Id = "surfacing", Level = "Surface", Pad = "Headworks", VentingPad = "StairHouse", With = "surfaced" },
	} :: { { Id: string, Level: string, Pad: string, VentingPad: string?, With: string?, Needs: string? } },
}
