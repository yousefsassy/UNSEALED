--!strict
-- What the Mourner says (pure data, #098). Moments and rules: docs/m8_c1a/HER_VOICE_098.md; when she may speak:
-- src/server/MournerVoice; how it sounds and reads: MournerController. Uploaded privately: assets/README.md.
--   Rank: a higher one breaks off a lower one, nothing else does. 1 she herself, 2 and 3 the demon, 4 a catch.
--   How often, one of: Once (a night), Every (seconds at least between two), PerHunt (until she is calm again).
--   Near: said only when somebody living can hear it, so that no line of the night is spent on an empty yard.
--   Words: what the caption shows, from that second on.
export type Line = {
	Id: number,
	From: number,
	To: number,
	Volume: number,
	Rank: number,
	Reach: { Min: number, Max: number },
	Words: { { At: number, Text: string } },
	Once: boolean?,
	Every: number?,
	PerHunt: boolean?,
	Near: boolean?,
}

local HERSELF, DEMON, CATCH = { Min = 8, Max = 70 }, { Min = 10, Max = 110 }, { Min = 12, Max = 140 }
local AGAIN = 300

local Lines: { [string]: Line } = {
	Crazy = {
		Id = 70456070269466,
		From = 0,
		To = 5.9,
		Volume = 0.55,
		Rank = 1,
		Reach = HERSELF,
		Once = true,
		Near = true,
		Words = { { At = 0, Text = "THEY SAY I'M CRAZY. THEY KNOW NOTHING." } },
	},
	Where = {
		Id = 81324697059384,
		From = 0,
		To = 8.5,
		Volume = 0.55,
		Rank = 1,
		Reach = HERSELF,
		Once = true,
		Near = true,
		Words = { { At = 0, Text = "TELL ME WHERE IS HE." } },
	},
	Help = {
		Id = 108414472663750,
		From = 0,
		To = 6.5,
		Volume = 0.35,
		Rank = 1,
		Reach = { Min = 3, Max = 16 }, -- for the one in the closet
		Once = true,
		Words = { { At = 0, Text = "HELP. HELP. HELP." } },
	},
	Worse = {
		Id = 135848715475977,
		From = 0,
		To = 5,
		Volume = 0.55,
		Rank = 1,
		Reach = HERSELF,
		Once = true,
		Near = true,
		Words = { { At = 0, Text = "IT'S GETTING WORSE." } },
	},
	Nerves = {
		Id = 134807351204971,
		From = 0,
		To = 5.6,
		Volume = 0.7,
		Rank = 2,
		Reach = DEMON, -- whoever ran from the piano to the kitchen still hears it
		Every = AGAIN,
		Near = true,
		Words = { { At = 0.4, Text = "DON'T GO ON MY NERVES." } },
	},
	ComeOut = {
		Id = 113279112988938,
		From = 0,
		To = 5.9,
		Volume = 0.8,
		Rank = 2,
		Reach = DEMON,
		Every = AGAIN,
		Near = true,
		Words = { { At = 0.6, Text = "COME OUT, COME OUT, WHEREVER YOU ARE." } },
	},
	Wrong = {
		Id = 103945092440705,
		From = 0,
		To = 4.6,
		Volume = 0.8,
		Rank = 2,
		Reach = DEMON,
		PerHunt = true,
		Words = { { At = 0.6, Text = "WRONG DECISION." } },
	},
	GetOut = {
		Id = 117655670790581,
		From = 0,
		To = 3.6,
		Volume = 0.9,
		Rank = 3,
		Reach = DEMON,
		Every = AGAIN,
		Words = { { At = 0, Text = "GET OUT OF HERE!" } },
	},
	Laugh = {
		Id = 93943293809600,
		From = 0,
		To = 5.2,
		Volume = 0.8,
		Rank = 3,
		Reach = DEMON,
		PerHunt = true,
		Words = { { At = 0, Text = "[SHE LAUGHS]" } },
	},
	CatchFirst = {
		Id = 79569496834416,
		From = 0,
		To = 10.1,
		Volume = 0.95,
		Rank = 4,
		Reach = CATCH,
		Once = true,
		Words = {
			{ At = 0, Text = "[SHE SCREAMS]" },
			{ At = 1.8, Text = "DINNER IS READY!" },
			{ At = 3.7, Text = "[SHE LAUGHS]" },
			{ At = 5.4, Text = "[THE OTHER VOICE IS GONE]" },
			{ At = 7.2, Text = "WHY ARE YOU DOING THIS TO ME?" },
		},
	},
	CatchLater = {
		Id = 130852948763069,
		From = 0,
		To = 6.1,
		Volume = 0.95,
		Rank = 4,
		Reach = CATCH,
		Words = { { At = 0, Text = "[SHE SCREAMS]" }, { At = 2.1, Text = "DINNER IS READY!" } },
	},
}

return Lines
