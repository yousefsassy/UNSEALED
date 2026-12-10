--!strict
-- Locked spectator view tuning (pure data; seconds and radians). Contract: docs/ARCHITECTURE.md "Spectating".
return {
	-- A living agent sends its view this often, only while somebody spectates. The server limit is 1.5 times that.
	Interval = 1 / 20,
	Rate = { Burst = 10, PerSecond = 30 },
	-- The server drops a sample whose send time is further than this from its own clock.
	MaxSkew = 2,
	-- Spectators replay the view this far behind the newest sample: one lost packet leaves no gap.
	Delay = 0.1,
}
