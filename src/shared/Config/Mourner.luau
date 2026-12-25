--!strict
-- The Mourner's tuning (pure data; seconds, studs, studs/s). Starting values for M8-C1a, not balance.
-- Rules: src/server/MournerBrain, Sight, Warnings, Coats. Body and senses: Services/MournerService. She lives above ground.
return {
	-- Off: she, the doors, the closets and the night light do not exist and Workspace is the B2 place. Read when the server
	-- starts. Studio only: ServerStorage attribute MournerEnabled (boolean) overrides it.
	Enabled = false,

	TickInterval = 0.1,
	AppearDistance = 60, -- she comes back into the evening at an errand at least this far from everybody, or the farthest
	Stranded = 4, -- errands in a row she could not reach: put at the front step, if nobody sees it

	-- The front door (Services/HouseService). She stops this far before it and opens it by hand.
	Door = {
		Time = 0.6,
		Clear = 3, -- nobody this close to the line, or it does not shut
		Stop = 4,
		Behind = 4, -- past it by this much: she turns and shuts it, on an ordinary errand
		Patience = 3, -- seconds she waits for somebody in the way, then she leaves it open
		Slack = 3,
		Rate = { Burst = 3, PerSecond = 1.5 },
	},

	ShedRange = 8, -- somebody in the air this near passes through her instead of landing on her

	-- Body. The agent size is the widest and tallest she may be drawn in the graybox (ROADMAP open item 17).
	Eye = 8, -- eye height above the floor
	AgentRadius = 2.5,
	AgentHeight = 9,
	PathCosts = {} :: { [string]: number },
	AlternativeGoals = 6,
	AlternativeRadius = 4,
	WaypointReach = 1.5,
	RepathInterval = 0.5,
	RepathDistance = 3,
	StuckWindow = 1.5,
	StuckProgress = 1,
	PathRetries = 3,
	ArriveDistance = 3,
	BodyTurn = 200, -- degrees per second
	HeadTurn = 260,
	HeadLimit = 75, -- degrees the head turns away from the body

	Speed = { Walk = 7, Approach = 9, Search = 8, Hunt = 17, HuntMost = 23, HuntRise = 10 },

	-- Seeing a body. Range by what the player does; light in their hand beats everything. Fill: seconds of clear sight until
	-- she is certain, at arm's length, at half the range and at its edge.
	Sight = {
		Range = { Crouch = 12, Walk = 30, Sprint = 45, Light = 70 },
		LitFactor = 1.6, -- a body standing in lamp light
		Cone = 110, -- degrees, whole
		Close = 5, -- noticed from any side
		Fill = { Near = 0.5, Half = 2, Edge = 4 },
		IndoorFill = 1, -- multiplies the fill time; tuned apart from outdoors
		OutdoorFill = 1,
		Fade = 3, -- seconds from certain to nothing once out of sight
		-- A lit flashlight: the lens shows to anyone it points at, the lit spot to anyone who can see that place.
		LensDot = 0.5,
		SpotRange = 45,
		LampShare = 0.5, -- of a lamp's range: a body this close, with a clear line to it, stands in its light
		LampLeast = 0.3, -- dimmer lamps light nobody
	},

	-- Attention.
	Notice = 0.35, -- of certainty: she stops, falls silent and turns to that player, who is warned
	LoseInterest = 0.1,
	AlertTime = 3, -- standing and looking before she comes closer
	LookTime = 4, -- at a place she walked to
	LightLook = 5,
	LightDistance = 18, -- how close she comes to a light the first time
	LightMemory = 60, -- the same place again within this: she goes all the way in
	SamePlace = 12,

	-- Hunting.
	LoseAfter = 2, -- unseen this long: her speed fades and she may lose you
	FadeSpeed = true, -- experiment (C1a.6): false resets the speed at the first corner
	HuntMemory = 6, -- unseen this long: she stops hunting and searches
	LookAhead = 12, -- studs past the last place she saw them, the way they were going: there she looks
	SwitchLock = 2,
	SwitchCloser = 0.6, -- another player counts only when this much closer than the target
	SearchTime = 25,
	SearchPlaces = 3,
	SearchReach = 30,
	SearchLook = 3,
	SafeWatch = 8, -- she sees somebody in a safe place
	-- Somebody she sees and has no way to (on a perch, in a gap): she stands as near as she gets and looks, this long in
	-- all, then leaves them alone until they come away from there. What a perch does to them is an open decision (C1a.6).
	BelowTime = 8,
	SparedWithin = 3, -- small: whoever steps down beside it is no longer up there
	BelowRings = { 3, 6, 9, 12 }, -- studs around them, where she looks for a place to stand
	BelowTries = 8, -- paths, a tenth of a second each
	BelowStep = 1.5, -- beyond the end of that path, as far as her body fits
	-- Experiment (C1a.6). After one person has run this many rounds before her eyes, when she next loses sight of them, she
	-- stays where she last saw them and looks back. Once a hunt, never beside a safe room. 0: never.
	Circles = 2,
	CircleArea = 40, -- square studs their way must enclose; the smallest things to run round take about 100
	CircleLost = 0.5, -- seconds out of sight after that many rounds
	CircleWait = 12,
	AfterKill = 4,

	-- Striking. Instantly lethal; every death has had its full warning (src/server/Warnings).
	AttackTrigger = 7,
	StrikeHorizontal = 6,
	StrikeVertical = 7, -- 5 until #091: reaches somebody on a machine or a cabinet
	FrontArcDot = 0.5,
	MovingWindup = true, -- experiment (C1a.6): false stands still, as he does
	WindupTurn = 45, -- degrees per second while winding up
	WindupStop = 3.5, -- closer than this she no longer comes on
	AttackCooldown = 1.5,

	-- Cues to one player. Lead: how long it must be up after that player's client answered. Wait: how long an answer is
	-- waited for. Least: never sooner than this after sending. Allowance: extra seconds one player can gain in an
	-- expedition by answering later than Wait.
	Cues = {
		Warning = { Lead = 3, Wait = 1, Least = 3 },
		Windup = { Lead = 0.8, Wait = 1, Least = 1.2 },
		Look = { Lead = 0.8, Wait = 1, Least = 1 },
		Final = { Lead = 1.2, Wait = 1, Least = 1.2 },
	} :: { [string]: { Lead: number, Wait: number, Least: number } },
	Allowance = 3,
	AnswerRate = { Burst = 8, PerSecond = 6 },

	-- Humming: how far it counts as near. A5: she also listens for him at Silent errands, humming or not is then no signal.
	Near = 45,
	SilentErrands = true,

	-- Ordinary errands: Workspace.M8Night.Errands.<name>, one part per stop, facing the way she looks. Weight times the
	-- time since the last visit decides; never the same twice running.
	Errands = {
		gate = { Weight = 1, Stay = { 8, 14 }, Silent = true },
		hut = { Weight = 0.8, Stay = { 7, 12 }, Silent = true },
		step = { Weight = 1, Stay = { 6, 10 } },
		cabinet = { Weight = 1.2, Stay = { 8, 14 } },
		window = { Weight = 1.2, Stay = { 8, 14 } },
		garden = { Weight = 1, Stay = { 3, 5 } },
	} :: { [string]: { Weight: number, Stay: { number }, Silent: boolean? } },
	SilentTime = { 4, 6 },

	-- What she notices about her house (C1a.5), by sight alone, and sets right by hand. The first time a run it is an
	-- event: silence, then a search. After that she shuts the door in passing and only pauses at the cabinet.
	Notices = {
		DoorRange = 40,
		PhotographRange = 16,
		LeftFor = 4, -- seconds since a player opened the door: left open, not in use
		DoorStand = 3.6, -- from its line, on the inside; farther than Door.Clear
		DoorThrough = 5.8, -- the same when she comes in from the yard: she stops up to 2.4 short, clear of it herself
		ChairStand = -2.7, -- on the west side of the table (M8_C1A2_Patch)
		SwitchStand = 2.9,
		Turn = 0.8, -- seconds she turns to a thing before her hand moves
		Silent = 4, -- seconds she stands there, the first time
		Hand = 0.8, -- and otherwise
		Pause = 3, -- of humming, at the cabinet, when the photograph is still missing
		Reach = 6.5, -- of her hands: farther than this nothing in the house ever changes
	},
	Photograph = {
		Slack = 2,
		Rate = { Burst = 3, PerSecond = 1.5 },
		Sample = 0.5, -- how often the carrier's last good ground is taken
		LostBelow = -150,
	},

	-- Where players may be seen but never hunted or struck: zones of Workspace.M8Night.Safe.

	-- Hiding (Services/HidingService).
	Closet = {
		EntryTime = 0.6, -- from the accepted prompt until the door is shut
		WitnessTime = 0.25, -- of unbroken sight during that: she knows who went in
		Slow = 1.5,
		Fast = 4.5,
		Ease = 10, -- how quickly a body gets going and stops; per second
		LeanTime = 0.35,
		ExitTime = 0.35,
		ExitRoom = 3, -- studs in front of the door, and to either side, where a body can step out
		Slack = 3,
		Rate = { Burst = 3, PerSecond = 1.5 },
		MoveRate = { Burst = 20, PerSecond = 20 },
		Stand = 3.2, -- how far from the door she stops before she opens it
		Empty = 2, -- seconds she looks into an empty one
	},

	-- Between the Coats (src/server/Coats). Off: she opens a closet she saw somebody enter, after the full warning.
	Coats = {
		Enabled = true,
		Body = 0.55, -- half the width of a body
		Rail = 1.9, -- depth of the body behind the door
		LeanRail = 0.7,
		EyeBack = 1.2, -- her eye in front of the door
		-- As shares of the inner width, so both wardrobes work alike.
		EyeSide = 0.235,
		Gap = 0.0735, -- half the width of the gap she opens
		Clear = 0.4, -- share of the body she must see
		Glimpse = 0.25, -- less than that, but enough to make her move her eye to see more
		FaceNear = 0.75, -- a face at the slats this close to her own is seen, door shut or not
		EyeWalk = 2.5, -- studs per second along the door, between two looks
		EyeSlide = 0.8, -- while she looks in. Her view then moves 1.27 studs per second: slower than Closet.Slow
		Discover = 0.7, -- seconds of that until she is sure
		Swing = 1, -- seconds the coats swing after a fast move
		SwingSpeed = 2.5, -- of the body, from which they do
		-- Seconds she takes to another side, and seconds she looks in. Wide on purpose: at a fixed 1.1 s a blind left-right
		-- rhythm lived 96 % of the time.
		Step = { 0.6, 2.6 },
		Look = { 1.2, 3.2 },
		Least = 2, -- looks
		Most = 4,
		SeenAt = 14, -- distance at which she can notice coats or a face at the slats
		-- Reading the controls (Shared/Rail Wish); degrees the view is turned from the door.
		DeadZone = 0.35,
		AlongAngle = 60, -- beyond it forward moves along the rail
		BackAngle = 120, -- beyond it the player faces the back wall
	},

	-- Scenes of the duet (src/server/Scenes, C1a step 2): where she stands, on the floor, and what she turns to.
	Scenes = {
		Blind = 4, -- seconds after recognition before she notices anybody
		Again = 90, -- a call sent by hand this soon after she waited in vain brings her to the hut
		Window = {
			At = Vector3.new(-52.5, -36, 121), -- outside window 1
			Gate = Vector3.new(0, -31, 176),
			Door = Vector3.new(-56.5, -29, 103), -- the front door, over her shoulder
			House = Vector3.new(-61.2, -30, 116), -- and on to the window behind her
			Aside = Vector3.new(-50, -33, 111.5), -- her body meanwhile
			Step = 3,
			Stay = { 25, 30 },
		},
		Piano = { From = Vector3.new(-72, -36, 122.2), Keys = Vector3.new(-72, -32, 128) },
		Hut = {
			At = Vector3.new(-58.6, -36, 32.2),
			Switch = Vector3.new(-58.6, -32.5, 28), -- M8Chapter.Duet.Repeat
			Round = { Vector3.new(-67, -31, 38), Vector3.new(-51, -31, 44) },
		},
		Recognition = {
			Most = 90, -- seconds in all
			Hold = 60, -- the workroom door waits this long for her hand. Later than that is a failed test
			Lamp = Vector3.new(-58.5, -30, 108.8), -- on the hall table
			LampFrom = Vector3.new(-61.8, -36, 105.6),
			Bright = 1.2, -- as the blockout has it
			Lock = Vector3.new(-93, -31.5, 121.5),
			LockFrom = Vector3.new(-89.4, -36, 121.5),
			WindowFrom = Vector3.new(-80.5, -36, 127.6), -- window 2, inside
			Garden = Vector3.new(-88, -31, 146),
			Away = Vector3.new(-51, -36, 103),
		},
	},
}
