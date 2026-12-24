--!strict
-- The evidence case (pure data; studs and seconds). Owner: EvidenceService.
return {
	DistanceSlack = 2,
	TriggerRate = { Burst = 3, PerSecond = 1 },
	-- Client requests: set the case down, or hand it to the nearest teammate.
	RequestRate = { Burst = 3, PerSecond = 1 },
	HandOverRange = 8,
	-- A dropped case nobody touches goes to the checkpoint.
	Untouched = 90,
	-- From the start of the broadcast to its end. The server's deadline: nobody needs to stay.
	BroadcastTime = 10,
	-- Below every floor: a carrier who falls out of the world loses the case before the engine destroys the body.
	LostBelow = -150,
	-- Where the case hangs on its carrier, from the root part.
	Back = CFrame.new(0, 0.2, 0.95),
}
