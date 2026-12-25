--!strict
-- The call from the hut and the piano that answers it (pure data; seconds, studs). Rules: Services/PianoService. The tune:
-- Config/Melody.
return {
	RepeatTime = 40, -- the repeat switch sends again this long after the last call began or was answered
	Slack = 2, -- studs beyond a prompt's reach that the server allows
	TriggerRate = { Burst = 3, PerSecond = 1.5 }, -- prompts
	KeyRate = { Burst = 8, PerSecond = 6 }, -- keys: nobody has to play faster than two or three a second
	Check = 0.1, -- how often the operator's reach is looked at
}
