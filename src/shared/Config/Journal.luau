--!strict
-- The objective line and the shared journal (pure data). Rules: src/shared/Objective.luau. Screen: JournalController.
-- All wording is provisional. It uses only what docs/M8_DESIGN.md already holds; much of that is still a PROPOSAL there.
-- Goal: what to do next. Hint: shown after a long stall; it may say where to look, never the answer.
return {
	-- Seconds without a new fact before the hints appear, for the whole team.
	StallTime = 240,

	-- In story order; the first open one is the headline. Open: the fact is not set and its needs are (Config/Chapter).
	-- After: also hidden until this fact, only so that the screen does not give away what the players should find out.
	Leads = {
		{
			Fact = "keepersKey",
			Goal = "SEARCH THE GATEHOUSE LOCKERS",
			Hint = "A KEY, A MAP AND A LIGHT WERE KEPT THERE",
		},
		{ Fact = "map", Goal = "SEARCH THE GATEHOUSE LOCKERS", Hint = "A KEY, A MAP AND A LIGHT WERE KEPT THERE" },
		{
			Fact = "stationPower",
			Goal = "RESTORE THE STATION'S POWER",
			Hint = "THE GENERATOR HOUSE IS EAST OF THE YARD, THE PLANT CONTROLS UP IN ITS CABIN",
		},
		{
			Fact = "hisCall",
			Goal = "FIND HIS LAST CALL IN THE SIGNALS HUT",
			Hint = "THE HUT IS NORTH-WEST OF THE YARD. THE LOG IS BLACKED OUT, THE MACHINE IS NOT",
		},
		{
			Fact = "clueTicket",
			Goal = "SEARCH THE RESIDENCE",
			Hint = "THE PIANO WAS UNDER REPAIR. SOMEBODY LEFT A TICKET BELOW THE HOUSE",
		},
		{
			Fact = "hammers",
			After = "clueTicket",
			Goal = "FIND THE PIANO'S MISSING HAMMERS",
			Hint = "THE REPAIR TICKET SAYS WHERE THEY WENT",
		},
		{ Fact = "duet", Goal = "PLAY HIS CALL AND HER ANSWER ON THE PIANO", Hint = "THE PIANO IS IN THE PARLOUR" },
		{ Fact = "card", Goal = "SEARCH HIS WORKROOM", Hint = "ITS DOOR STANDS OPEN, WEST OF THE PARLOUR" },
		{
			Fact = "sealReleased",
			Goal = "RELEASE THE SEAL AT THE LIFT HEADWORKS",
			Hint = "THE HEADWORKS ARE NORTH OF THE YARD. THE CARD HAS THE ORDER OF THE LEVERS",
		},
		{
			Fact = "descended",
			Goal = "RIDE THE LIFT DOWN. IT WILL NOT COME BACK UP WITHOUT THE EVIDENCE",
			Hint = "EVERYONE MUST STAND IN THE CAR WHEN THE LEVER IS PULLED",
		},
		{
			Fact = "facilityPower",
			Goal = "RESTORE THE FACILITY'S POWER",
			Hint = "THE POWER ROOM IS WEST OF THE MAIN CORRIDOR. THE WIRING COMES BEFORE THE BREAKER",
		},
		{
			Fact = "clearanceA",
			Goal = "FIND A CLEARANCE IN THE RECORDS ARCHIVE",
			Hint = "THE SECURITY TERMINAL IN THE ANTECHAMBER CONTROLS THE ARCHIVE'S DOOR",
		},
		{
			Fact = "clearanceB",
			Goal = "FIND A CLEARANCE IN THE LISTENING GALLERY",
			Hint = "THE SECURITY TERMINAL CONTROLS THE GALLERY'S DOOR. THE STATION MAP HAS A BEARING ON IT",
		},
		{
			Fact = "evidence",
			Goal = "OPEN THE VAULT AND TAKE THE EVIDENCE",
			Hint = "THE VAULT LIES BEYOND THE ANTECHAMBER",
		},
	} :: { { Fact: string, After: string?, Goal: string, Hint: string } },

	-- What is not a fact to go and set.
	Arrival = { Goal = "FIND A WAY INTO THE STATION", Hint = "THE SNOW HAS DRIFTED HIGH BESIDE THE GATE" },
	-- B2 only (Objective.Melody): the stand-in piano also asks for the ticket and two of her notes.
	Notes = {
		Goal = "COMPLETE HER ANSWER TO HIS CALL",
		Hint = "SHE KEPT IT IN MORE THAN ONE PLACE: IN THE RESIDENCE AND OUT AT THE SOUND MIRRORS",
	},
	Recover = {
		Dropped = { Goal = "RECOVER THE EVIDENCE", Hint = "IT LIES WHERE IT WAS LAST CARRIED" },
		Safe = { Goal = "RECOVER THE EVIDENCE", Hint = "IT IS SAFE AT THE LAST CHECKPOINT" },
		Beside = {
			Goal = "TAKE THE EVIDENCE BACK FROM THE TRANSMITTER",
			Hint = "IT LIES BESIDE THE MACHINE IN THE SIGNALS HUT",
		},
	},
	WayUp = {
		Blackout = {
			Goal = "BRING THE EVIDENCE UP BY THE LIFT",
			Hint = "EVERYONE MUST STAND IN THE CAR WHEN THE LEVER IS PULLED",
		},
		Lockdown = {
			Goal = "BRING THE EVIDENCE UP BY THE LIFT",
			Hint = "THE CHECKPOINT SHUTTER IS DOWN. THE SERVICE TUNNEL GOES AROUND IT",
		},
		Venting = {
			Goal = "THE LIFT IS DEAD. CLIMB THE MAINTENANCE STAIR WITH THE EVIDENCE",
			Hint = "THE STAIR IS BEHIND THE LISTENING GALLERY",
		},
	} :: { [string]: { Goal: string, Hint: string } },
	-- Venting, for whoever is already out of the ground.
	WaitAbove = {
		Goal = "WAIT ABOVE FOR THE OTHERS AND THE EVIDENCE",
		Hint = "EVERYONE LIVING AND THE EVIDENCE MUST BE OUT OF THE STAIR",
	},
	Send = {
		Goal = "BRING THE EVIDENCE TO THE TRANSMITTER IN THE SIGNALS HUT",
		Hint = "WHOEVER CARRIES THE EVIDENCE CAN START THE BROADCAST",
	},
	Sending = { Goal = "THE MESSAGE IS GOING OUT", Hint = "THE EVIDENCE COMES BACK OUT OF THE MACHINE AFTERWARDS" },
	Leave = {
		Goal = "LEAVE BY THE OUTER GATE WITH THE EVIDENCE",
		Hint = "THE GATE IS SOUTH OF THE GATEHOUSE. EVERYONE MUST STAND ON THE ROAD",
	},

	-- One entry per fact, in story order. Titles are the facts' labels (Config/Chapter).
	Entries = {
		{ "keepersKey", "From a staff locker in the gatehouse. The seal asks for it." },
		{ "map", "The whole station on one sheet, with a bearing marked for the listening horns." },
		{ "stationPower", "The generator runs. The signals hut and the lift headworks have power." },
		{
			"hisCall",
			"Blacked out in the official log, but the punched tape still holds it: four notes, sent to the residence.",
		},
		{ "clueTicket", "Two keys of the piano are dead. Their hammers were taken down to the cellar." },
		{ "hammers", "The two hammers the piano was missing." },
		{ "clueInscription", "Part of her answer, cut into the great sound mirror." },
		{ "cluePhotograph", "Part of her answer, on the back of a photograph in his cabinet." },
		{ "clueSongbook", "Part of her answer, in her songbook." },
		{ "duet", "His call and her answer. She heard it, and opened his workroom." },
		{ "card", "His release card, with the order of the seal levers." },
		{ "musicBox", "It plays the same tune." },
		{ "culvertBolt", "The culvert is open between the gatehouse and the generator house." },
		{ "laneBolt", "The lane is open between the generator house and the headworks." },
		{ "sealReleased", "It opens for the lift and shuts behind it." },
		{ "descended", "The lift waits at the landing. It will not go up without the evidence." },
		{ "landingBolt", "The passage is open between the landing and the listening gallery." },
		{ "facilityPower", "The main breaker is in. The security terminal is awake." },
		{ "clearanceA", "From the case file: his objections, each one refused." },
		{ "clearanceB", "From the listening horns: her voice, still on his line." },
		{ "evidence", "His recording and the case file, from the vault." },
		{ "surfaced", "Above ground again, with the evidence." },
		{ "broadcastStarted", "The transmitter took the evidence and began to send." },
		{ "broadcastDone", "The message is out, and the outer gate stands open." },
	} :: { { string } },
}
