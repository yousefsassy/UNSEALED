--!strict
-- The Listener tuning (pure data). Provisional Phase 1 values (owner-approved 2026-12-08), not final balance.
-- Brain: src/server/ListenerBrain.luau. Service: src/server/Services/ListenerService.luau. See docs/ARCHITECTURE.md.
-- Times in seconds, distances in studs, speeds in studs/s.
return {
	-- Off for M8-B2: the chapter is walked without monsters (owner, #083). Off means he is never spawned; nothing else about
	-- him changes. Read at every round reset. Studio only: ServerStorage attribute ListenerEnabled (boolean) overrides it.
	Enabled = false,

	-- Seeded choice from these Workspace.Facility.Markers.EntitySpawnPoints markers.
	SpawnPool = { "Listener1_Junction", "Listener2_Tunnel" },
	-- Entity template (place-owned): ServerStorage.Entities.<Template>.
	Template = "Listener",
	-- Pathfinding agent. The placeholder body must fit these.
	AgentRadius = 2.5,
	AgentHeight = 9,

	-- Hearing. Low never triggers hearing. Structural ignores distance (Config/Noise).
	DormantHears = { High = true, Structural = true },
	AwakeHears = { Moderate = true, High = true, Structural = true },
	-- Multiplier on a noise's radius while the Listener moves; 1.0 while it stands still.
	MovingHearing = 0.7,
	-- Noise sources that identify a player (footsteps, landings). Everything else is a location only.
	PlayerSources = { footsteps = true, landing = true },

	WakeTime = 2.5,
	PatrolSpeed = 7,
	PatrolSpeedAgitated = 9,
	InvestigateSpeed = 10,
	InvestigateSpeedAgitated = 11,
	HuntSpeed = 18,

	-- A warning cue always comes at least this long before a hunt, and a retarget cue this long before the Listener
	-- may start attacking its new target.
	WarningLead = 3,
	-- Confirmation: this many player stimuli from one player within ConfirmWindow (also the freshness window).
	ConfirmCount = 2,
	ConfirmWindow = 1.5,
	-- Stimuli older than this are forgotten.
	StimulusLifetime = 4,
	-- A new location stimulus within this distance of the current location focus is the same source.
	SameSourceDistance = 6,
	-- Seconds standing and listening on arrival at an investigation point.
	ArrivalSearch = 5,
	-- Hunting: lost after this long without fresh evidence, or on reaching a last known position this stale.
	HuntEvidenceTimeout = 6,
	StaleLKP = 1.5,
	LostSearch = 12,
	LostSearchAgitated = 16,
	SearchRadius = 16,
	-- Listening pauses (Listening and Lost): every PauseEvery seconds, for PauseTime.
	PauseEvery = { Min = 6, Max = 10 },
	PauseTime = 2,
	PauseTimeAgitated = 1.5,
	-- Within this distance (horizontal) of a goal counts as arrived.
	ArriveDistance = 4,

	TickInterval = 0.1,
	TargetSwitchLock = 2,

	-- Contact: physical touch-range sense with a clear line between the bodies. Separate from hearing.
	ContactRange = 3.5,
	-- Attacks.
	AttackTrigger = 6,
	StrikeHorizontal = 5.5,
	StrikeVertical = 4,
	FrontArcDot = 0.5,
	AttackWindup = 0.8,
	AttackCooldown = 2.5,
	Damage = 60,
	PostKillPause = 3,

	-- Safe zone: this Workspace.Facility.Rooms model's Bounds (server-checked).
	SafeZoneRoom = "FreightElevator",
	-- Rooms whose Bounds centre is not walkable patrol to this EntitySpawnPoints marker instead.
	PatrolMarkers = { ServiceTunnel = "Listener2_Tunnel" }, -- L-shaped: the centre is outside the floor
	-- Patrol points: room Bounds centres at floor height; weights before and after the vault noise (agitated).
	PatrolWeights = {
		MainCorridor = 2,
		PowerRoom = 2,
		ServiceTunnel = 2,
		SecurityAntechamber = 2,
		VaultChamber = 2,
	},
	PatrolWeightsAgitated = {
		MainCorridor = 3,
		PowerRoom = 1,
		ServiceTunnel = 1,
		SecurityAntechamber = 4,
		VaultChamber = 2,
	},

	-- Navigation.
	-- PathfindingModifier labels (place-owned volumes) and their cost. ListenerAvoid keeps paths off the north
	-- junction column, which PathfindingService otherwise cuts through. High but finite: nowhere becomes unreachable.
	PathCosts = { ListenerAvoid = 100 },
	RepathInterval = 0.5, -- Hunting / Investigating: recompute when the goal moved and this long passed
	RepathDistance = 3,
	-- Next waypoint within this horizontal distance. Above the Humanoid's own halt (about 1), small so corners are
	-- not cut.
	WaypointReach = 1.5,
	StuckWindow = 1.5, -- moving with a goal but less than StuckProgress closer in this window = stuck
	StuckProgress = 1,
	PathRetries = 3, -- failed or stuck attempts before the goal is reported unreachable
	AlternativeGoals = 6, -- nearby points tried when a goal itself cannot be pathed to
	AlternativeRadius = 4,

	-- Presentation (src/server/ListenerAnimation.luau). Cosmetic only: never gameplay timing or damage authority.
	-- Owner-uploaded clips (assets/README.md, Listener → Asset registry). They drive only the custom mesh rig.
	Animations = {
		DormantIdle = "rbxassetid://73926342601010",
		Wake = "rbxassetid://136430036891493",
		Listen = "rbxassetid://134598650392977",
		PatrolWalk = "rbxassetid://122229447735779",
		HuntRun = "rbxassetid://71006116882243",
		AttackStrike = "rbxassetid://125302290583651",
		InvestigateWalk = "rbxassetid://75928787435731",
		LostSearch = "rbxassetid://79945146586916",
		PostKill = "rbxassetid://72601594605023", -- 3.0 s one-shot, the length of PostKillPause
	},
	-- Ground speed each locomotion clip was authored at; playback rate = WalkSpeed / this.
	AnimationAuthoredSpeed = { PatrolWalk = 7, HuntRun = 18, InvestigateWalk = 10 },
	AnimationFade = 0.25,
	AttackFade = 0.1, -- AttackStrike's strike frame sits at AttackWindup (0.8 s) into the clip
	AttackCancelFade = 0.15,
	-- Locomotion hysteresis on horizontal speed (studs/s): starts above MoveStart, stops below MoveStop.
	MoveStart = 2,
	MoveStop = 1,
}
