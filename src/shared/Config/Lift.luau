--!strict
-- The paired lift car (pure data; studs and seconds). Two cars that never move: the accepted one below
-- (Facility.Rooms.FreightElevator) and its copy exactly Offset above it (Workspace.M8Chapter.Lift.Upper). A ride moves
-- the passengers by Offset while both cars are closed. Rules: src/shared/Ride.luau. Owner: TransportService.
return {
	Offset = 64,
	Floor = { Top = -36, Bottom = -100 },
	-- Inside of the car: half its width about X = 0, its north and south face, its height.
	HalfWidth = 9.6,
	North = 2.4,
	South = 21.6,
	Height = 16,
	-- Whoever is closer than this to the open door is not aboard yet, so the closing door catches nobody.
	DoorMargin = 1.5,

	BoardingTime = 5, -- stepping out cancels
	RideTime = 8, -- passengers change level halfway
	-- Seconds after the change of level at which the server moves every passenger who is not there yet.
	CheckAfter = 1.7,
	-- How long the server keeps a body it had to move, before the player's own client simulates it again.
	KeepOwnership = 0.5,
	RearmTime = 3, -- after a cancelled departure
	-- Levers: studs beyond the prompt's distance, and pulls per player.
	LeverSlack = 2,
	LeverRate = { Burst = 3, PerSecond = 1 },
}
