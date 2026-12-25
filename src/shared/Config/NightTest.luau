--!strict
-- "Another way out": the disposable objective of the horror test (M8-C1a.8, docs/m8_c1a/HORROR_TEST.md). Pure data, words
-- provisional, no story: it only gives people a reason to move about the house and grounds. Rules: src/server/NightTest.
-- After the gate remove this, NightTest, NightTestService, tests/NightTest.spec and the lines marked "horror test".
type Place = { Name: string, From: Vector3, Way: Vector3, Good: string, Bad: string }
type Way = { Name: string, Places: { Place } }

return {
	-- Off. Studio only: ServerStorage attribute NightTest (boolean) overrides it. Needs the Mourner.
	Enabled = false,

	-- What differs from run to run, in this order and over again. Nobody is told. Notices: the objective line, developer
	-- notices and signs are on. Errands: she also falls silent on ordinary errands (A5), so silence is not always about you.
	-- Studio only: ServerStorage attribute NightRun (1 to 4) starts elsewhere in the list.
	Runs = {
		{ Notices = true, Errands = true },
		{ Notices = false, Errands = true },
		{ Notices = false, Errands = false },
		{ Notices = true, Errands = false },
	},

	Goal = "FIND ANOTHER WAY OUT",
	Hint = "LOOK AT THINGS AROUND THE HOUSE, THEN REPORT AT THE BOARD IN THE GATEHOUSE",
	Sheet = {
		"THE GATE WILL NOT OPEN TONIGHT. ONE OTHER WAY OUT CAN STILL BE USED: THE GARDEN, THE CELLAR OR THE UPPER FLOOR.",
		"FIND OUT WHICH. EACH WAY HAS THREE THINGS TO LOOK AT; ONE GOOD LOOK SETTLES THAT WAY. WHAT ANYBODY SEES IS WRITTEN DOWN IN THE JOURNAL FOR ALL.",
		"THEN REPORT ONE WAY AT THE BOARD IN THE GATEHOUSE. THE TEST ENDS WITH THE REPORT.",
	},
	Right = "REPORTED. THAT WAY IS OPEN. THE TEST ENDS HERE",
	Wrong = "REPORTED. THAT WAY IS BLOCKED. THE TEST ENDS HERE",
	EndTime = 12, -- seconds on screen before the next run

	-- Seconds to make a thing out: with a light on it or beside it, and in the dark. Nothing needs a battery.
	Look = { Lit = 2, Dark = 6, Near = 12 },
	Report = 2,
	Reach = 8,
	Slack = 2,
	Rate = { Burst = 3, PerSecond = 1.5 },

	-- From, Way: the plate hangs where that line meets the wall. Seeded: one way is good, the other two are blocked.
	Ways = {
		{
			Name = "THE GARDEN",
			Places = {
				{
					Name = "BACK DOOR",
					From = Vector3.new(-112, -31.5, 99.5),
					Way = Vector3.new(-1, 0, 0),
					Good = "THE BOLT MOVES. IT OPENS",
					Bad = "BOLT RUSTED THROUGH. IT DOES NOT MOVE",
				},
				{
					Name = "GARDEN WALL",
					From = Vector3.new(-124, -31.5, 118),
					Way = Vector3.new(-1, 0, 0),
					Good = "THE SNOW LIES HIGH ENOUGH TO CLIMB OVER",
					Bad = "BARE ICE TO THE TOP. NO WAY OVER",
				},
				{
					Name = "TOOL BOARD",
					From = Vector3.new(8, -31.5, 99),
					Way = Vector3.new(1, 0, 0),
					Good = "A NOTE: GARDEN PATH CLEARED",
					Bad = "A NOTE: GARDEN PATH LOST TO THE SLIDE",
				},
			},
		},
		{
			Name = "THE CELLAR",
			Places = {
				{
					Name = "CELLAR DOOR",
					From = Vector3.new(-90, -43.5, 90),
					Way = Vector3.new(0, 0, -1),
					Good = "THE BAR LIFTS OUT. COLD AIR BEHIND IT",
					Bad = "BRICKED UP BEHIND THE WOOD",
				},
				{
					Name = "CELLAR HATCH",
					From = Vector3.new(-48, -31.5, 92),
					Way = Vector3.new(-1, 0, 0),
					Good = "THE LOCK HANGS OPEN",
					Bad = "CRUSHED UNDER FALLEN STONE",
				},
				{
					Name = "KEY TAGS",
					From = Vector3.new(-62, -31.5, 44),
					Way = Vector3.new(-1, 0, 0),
					Good = "THE CELLAR KEY IS SIGNED OUT, IN USE",
					Bad = "CELLAR, CLOSED FOR GOOD",
				},
			},
		},
		{
			Name = "THE UPPER FLOOR",
			Places = {
				{
					Name = "BACK WINDOW",
					From = Vector3.new(-62, -19.5, 126),
					Way = Vector3.new(0, 0, 1),
					Good = "THE FRAME LIFTS. THE GROUND IS CLOSE",
					Bad = "IRON BARS OUTSIDE",
				},
				{
					Name = "PORCH ROOF FROM ABOVE",
					From = Vector3.new(-62, -19.5, 110),
					Way = Vector3.new(1, 0, 0),
					Good = "IT HOLDS. A LADDER LEADS DOWN",
					Bad = "BROKEN THROUGH IN THE MIDDLE",
				},
				{
					Name = "PORCH ROOF FROM THE YARD",
					From = Vector3.new(-48, -31.5, 115),
					Way = Vector3.new(-1, 0, 0),
					Good = "SOUND, WITH A LADDER",
					Bad = "HALF OF IT IS GONE",
				},
			},
		},
	} :: { Way },

	-- The board in the gatehouse, one plate for each way, and the sheet beside it.
	Board = { From = Vector3.new(-12, -31, 146), Way = Vector3.new(-1, 0, 0), Apart = 4.5 },
	SheetAt = { From = Vector3.new(-12, -30.5, 157), Way = Vector3.new(-1, 0, 0) },

	-- How dark it is outdoors, for the test only. The place is lit for building; which of these, if any, is the owner's
	-- choice: ServerStorage attribute NightDark, 1 or 2. Studio only; without it nothing changes. Her sight does not depend
	-- on it: she goes by lamps and flashlights.
	Dark = {
		{ Ambient = Color3.fromRGB(38, 42, 50), Exposure = 0.2 },
		{ Ambient = Color3.fromRGB(18, 20, 25), Exposure = 0.1 },
	},

	-- The log (output lines "[Night] {json}", read by docs/m8_c1a/night_log.py).
	Log = { Poll = 0.2, Track = 1, Lines = 10 },
}
