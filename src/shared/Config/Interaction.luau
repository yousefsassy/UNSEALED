--!strict
-- Interaction tuning (pure data). Interactables are Studio objects tagged with Tag that contain a ProximityPrompt.
return {
	Tag = "Interactable",
	-- Studs allowed beyond the prompt's MaxActivationDistance, for latency.
	DistanceSlack = 4,
	-- Prompt triggers and panel actions, per player.
	TriggerRate = { Burst = 3, PerSecond = 1 },
	ActionRate = { Burst = 5, PerSecond = 2 },
	-- Seconds between server checks that open panels are still in range.
	SessionCheckInterval = 0.5,
	-- Noise tier of a switched circuit (terminal machinery).
	ActivateNoise = "Moderate",
}
