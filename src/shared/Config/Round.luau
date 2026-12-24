--!strict
-- Round lifecycle tuning (pure data; seconds unless noted). Contract: docs/ARCHITECTURE.md "Round lifecycle (M6)".
return {
	-- Admission window before each expedition. First: the server was idle (players are still connecting).
	-- Next: after results or an abandoned expedition. Admission closes early once MaxAgents are admitted.
	AdmitFirst = 10,
	AdmitNext = 3,
	MaxAgents = 4,
	-- Added to AdmitNext after each expedition in a row that could not start (every spawn failed), capped, so
	-- repeated spawn failures retry slowly instead of in a tight loop.
	FailedStartBackoff = 5,
	FailedStartBackoffMax = 30,
	-- A body not ready by this deadline fails (the load is not cancelled: a late completion is discarded). The first body
	-- of an expedition gets one more try, RejoinDelay later (Expedition.NoBody).
	SpawnDeadline = 10,
	ResultsTime = 12,
	-- Everyone living on the road with the evidence, for this long, ends the chapter (M8-B2.4). Stepping back cancels.
	GateTime = 5,
	-- Returns (M8-B2). Provisional values (owner, #083). One charge brings back everyone who waits (src/server/Returns).
	Reserve = 3,
	ReturnDelay = { Solo = 10, Group = 40 },
	-- How many returns one player's deaths may start in a group. No limit alone, or while nobody is alive.
	TriggersPerPlayer = 2,
	-- A player who left alive and comes back gets a free body after this.
	RejoinDelay = 5,
	-- Studs the Listener must be from a checkpoint before anyone appears there.
	ReturnClearance = 40,
	-- The one lifecycle tick that makes every transition.
	TickInterval = 0.2,
}
