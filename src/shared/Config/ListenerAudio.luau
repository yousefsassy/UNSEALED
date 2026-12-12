--!strict
-- Listener audio tuning (pure data, M5 Phase 5B). Provisional volumes: set by measurement and ear, not final mix.
-- Asset IDs: the 18 original WAVs uploaded 2026-12-09 (private, owner user 9225283024). Registry: assets/README.md.
-- Server side: src/server/ListenerAudio.luau (cue relay). Client side: Controllers/ListenerAudioController.
-- Everything here is presentation: nothing in this file can change gameplay.
local function sound(id: number): string
	return `rbxassetid://{id}`
end

return {
	-- Sound groups under SoundService (src/client/AudioBus.luau). Critical cues are never ducked.
	Groups = { Critical = 1, Creature = 1, Gameplay = 1 },
	-- While a critical cue plays, the creature group drops to this volume (0.5 = -6 dB).
	Duck = { Volume = 0.5, Attack = 0.05, Release = 0.3 },
	-- While the debrief shows (Results, M6 P4), every project group fades to Volume over Fade s (with the fade to
	-- black) and returns over Release s when the next expedition is prepared.
	Isolate = { Volume = 0, Fade = 2, Release = 1.5 },

	-- Targeted player-facing cues: 2D, only the affected player. Length is the file length (the bus never reads it from the
	-- Sound, so its behaviour is the same before the asset loads). Priority: a newer cue of equal or higher priority
	-- replaces the one playing; a lower one waits until it ends or expires.
	Critical = {
		Warning = { id = sound(137756081707806), volume = 0.9, length = 1.8, priority = 1, expiry = 2.5 },
		Retarget = { id = sound(73391584238972), volume = 0.9, length = 1.4, priority = 2, expiry = 2.5 },
		-- The windup (exactly AttackWindup, 0.8 s). A late one joins at its true position, but never later than
		-- `length - CatchUpTail`, and is dropped once the strike time is within StrikeGuard.
		Telegraph = { id = sound(77108745217351), volume = 0.85, length = 0.8, priority = 3, expiry = 0 },
	},
	CatchUpTail = 0.2,
	StrikeGuard = 0.05,
	FadeOut = 0.05, -- stopping a critical cue (replaced or cancelled)

	-- Positional creature loops, one at a time (crossfaded). Distances in studs (InverseTapered: silent at Max).
	Loops = {
		Presence = { id = sound(84418336755064), volume = 0.18, min = 6, max = 45 },
		Listen = { id = sound(92154304952496), volume = 0.28, min = 8, max = 60 },
		Hunt = { id = sound(108229416185166), volume = 0.40, min = 10, max = 90 },
		Lost = { id = sound(129628264956772), volume = 0.28, min = 8, max = 60 },
	},
	-- Brain State attribute -> loop. Listening and Investigating share the listening resonance.
	LoopForState = {
		Dormant = "Presence",
		Listening = "Listen",
		Investigating = "Listen",
		Hunting = "Hunt",
		Lost = "Lost",
	},
	Crossfade = 0.3,
	WakeHold = 2.5, -- the Wake one-shot has the floor: no loop starts for this long after the wake cue (= Listener.WakeTime)

	-- Positional one-shots.
	Wake = { id = sound(94731647387671), volume = 0.55, min = 10, max = 90 },
	PostKill = { id = sound(78759074499740), volume = 0.45, min = 8, max = 70 },
	Windup = { id = sound(77108745217351), volume = 0.60, min = 8, max = 70 }, -- bystanders only (the target hears the 2D one)
	Strikes = {
		ids = { sound(129904296644304), sound(140109892477193), sound(100130385025404) },
		volume = 0.75,
		min = 8,
		max = 80,
	},

	-- Footsteps play on the Footstep / Footstep2 markers of the locomotion clips (never on a timer).
	Footsteps = {
		ids = {
			sound(120525242714278),
			sound(138919300753799),
			sound(138792337348133),
			sound(120400307068625),
			sound(118053825837744),
			sound(80318853885125),
		},
		min = 6,
		max = 55,
		-- By clip. The clips that never move the body (listening, windup, PostKill) have no step markers.
		Volume = { PatrolWalk = 0.30, InvestigateWalk = 0.38, HuntRun = 0.45 },
		PitchJitter = 0.04, -- +-4 %
		VolumeJitterDb = 1.5,
		Cooldown = 0.08, -- per binding, between two steps
		MinWeight = 0.3, -- a clip fading out below this weight makes no steps
		-- Primitive fallback body (no animation tracks): one step per this much travel, at or above MinSpeed.
		FallbackStride = 3,
		FallbackMinSpeed = 2,
	},

	-- Active positional one-shots (wake, windup, strike, post-kill, footsteps) allowed at once per Listener.
	MaxOneShots = 3,
	MaxFootsteps = 2,

	-- Accessibility twin of the three critical cues (M7-P2B, src/client/ListenerCueTwin.luau): a caption and a
	-- non-directional screen-edge glow, shown only while the cue sound itself plays (CriticalCues.Showing). Captions
	-- describe the sound, never the creature's state, intent or position. Provisional wording, colours and defaults.
	-- Each half is switched on its own by a key; the choice lasts for the session (no persistence).
	Twin = {
		CaptionsOn = true,
		VisualOn = true,
		CaptionsKey = Enum.KeyCode.K,
		VisualKey = Enum.KeyCode.V,
		Captions = {
			Warning = "[ A TAUT, DISSONANT STING ]",
			Retarget = "[ A FALLING STING ]",
			Telegraph = "[ RATCHETING CLICKS ]", -- short: the windup is 0.8 s
		},
		-- Edge glow opacity at the screen edge (0..1), fading to nothing inward. Warning and Retarget ease in to `peak`
		-- (they are the same voice, as in the audio); the Telegraph tightens from `start` to `peak` across the windup it
		-- has left. One rise and one fade per cue: it never pulses. Colours: VISUAL_DIRECTION sodium amber, emergency red.
		Edge = {
			Warning = { color = Color3.fromHex("E8A64A"), start = 0, peak = 0.35 },
			Retarget = { color = Color3.fromHex("E8A64A"), start = 0, peak = 0.35 },
			Telegraph = { color = Color3.fromHex("E0201C"), start = 0.2, peak = 0.55 },
		},
		FadeIn = 0.2,
		FadeOut = 0.15,
		HintTime = 2.5, -- a toggle's confirmation stays this long (it also shows between expeditions)
	},
}
