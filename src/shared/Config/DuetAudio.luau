--!strict
-- Temporary sounds of the duet and of the Mourner (pure data): CANDIDATES until the owner has listened (#094). Licensed
-- partner libraries of the Creator Store only (Pro Sound Effects, APM Music); nothing is uploaded or synthesised.
-- Listening file: assets/audio/soundboard. The first of each list is what the game plays; to choose another one, move it
-- to the top. From, To: the part of the file in seconds. Hz: the note in it, measured with AudioAnalyzer in Studio
-- (2026-12-25), so that she and the piano agree. High: gain of the high frequencies in dB (a hum has hardly any).
export type Take = {
	Name: string,
	Id: number,
	From: number,
	To: number,
	Volume: number,
	Hz: number?,
	Speed: number?,
	High: number?,
	Fade: number?, -- seconds at both ends
	Drift: { number }?, -- semitones between which an ordinary hum moves from breath to breath; never a tune
}

return {
	-- Her ordinary hum: no tune, means only that she hunts nobody.
	Hum = {
		{
			Name = "Stillness Speaks, solo voice (APM)",
			Id = 121685897767331,
			From = 2,
			To = 7.2,
			Volume = 0.9,
			High = -30,
			Fade = 0.5,
			Drift = { 0, -1 },
		},
		{
			Name = "Angel Wails 4, slowed (Pro Sound Effects)",
			Id = 9113123535,
			From = 2.1,
			To = 6.7,
			Speed = 0.42,
			Volume = 0.7,
			High = -40,
			Fade = 0.7,
			Drift = { 0, -2 },
		},
		{
			Name = "Angel Wails 2, slowed (Pro Sound Effects)",
			Id = 9113123209,
			From = 0.8,
			To = 5,
			Speed = 0.42,
			Volume = 0.5,
			High = -40,
			Fade = 0.7,
			Drift = { 0, -2 },
		},
		{
			Name = "Fragile Dream, solo voice (APM)",
			Id = 80677665664504,
			From = 0.2,
			To = 4,
			Volume = 0.5,
			High = -30,
			Fade = 0.5,
			Drift = { 0, -1 },
		},
	} :: { Take },
	-- One held note of a voice: she hums the tune with it.
	Voice = {
		{
			Name = "Angel Wails 4 (Pro Sound Effects)",
			Id = 9113123535,
			From = 2.2,
			To = 4.6,
			Hz = 664,
			Volume = 0.8,
			High = -30,
			Fade = 0.12,
		},
		{
			Name = "Angel Wails 2, a child (Pro Sound Effects)",
			Id = 9113123209,
			From = 1.2,
			To = 3.6,
			Hz = 645,
			Volume = 0.5,
			High = -30,
			Fade = 0.12,
		},
		{
			Name = "Stillness Speaks, solo voice (APM)",
			Id = 121685897767331,
			From = 5.1,
			To = 7.2,
			Hz = 234,
			Volume = 1.6,
			High = -20,
			Fade = 0.12,
		},
	} :: { Take },
	Piano = {
		{
			Name = "Piano Practice 16 (Pro Sound Effects)",
			Id = 9117317214,
			From = 1.9,
			To = 4.1,
			Hz = 188,
			Volume = 5,
			Fade = 0.03,
		},
		{
			Name = "Piano Practice 12 (Pro Sound Effects)",
			Id = 9117316673,
			From = 1.7,
			To = 3.6,
			Hz = 188,
			Volume = 5,
			Fade = 0.03,
		},
		{
			Name = "Piano Practice 9 (Pro Sound Effects)",
			Id = 9117316311,
			From = 0.4,
			To = 1.8,
			Hz = 252,
			Volume = 5,
			Fade = 0.03,
		},
	} :: { Take },
	-- While a call waits for an answer.
	Hiss = {
		{ Name = "Light Bulb Buzz 2, loop (Pro Sound Effects)", Id = 9112823813, From = 0.5, To = 48.5, Volume = 5 },
		{ Name = "Steady hum (Pro Sound Effects)", Id = 9119997818, From = 0.5, To = 31.5, Volume = 0.15 },
		{ Name = "1960s electricity (APM)", Id = 9038880848, From = 0.5, To = 30.5, Volume = 0.12 },
	} :: { Take },
	-- The relay drops at a wrong answer.
	Relay = {
		{ Name = "Moviola editing machine 17 (Pro Sound Effects)", Id = 9120089728, From = 0, To = 0.7, Volume = 2.5 },
		{ Name = "Moviola toggle switch 10 (Pro Sound Effects)", Id = 9117028855, From = 0, To = 1.1, Volume = 2.5 },
	} :: { Take },
	-- A key without its hammer.
	DeadKey = {
		{
			Name = "Moviola toggle switch 10, slowed (Pro Sound Effects)",
			Id = 9117028855,
			From = 0,
			To = 0.5,
			Speed = 0.6,
			Volume = 1.2,
		},
	} :: { Take },
	StepFloor = {
		{ Name = "Floorboards, creeping (Pro Sound Effects)", Id = 9120836291, From = 6.4, To = 7, Volume = 3 },
		{ Name = "Floorboards, another step (Pro Sound Effects)", Id = 9120836291, From = 2.9, To = 3.5, Volume = 3 },
	} :: { Take },
	StepSnow = {
		{ Name = "Snow, heavy single step (Pro Sound Effects)", Id = 9114166629, From = 0, To = 0.52, Volume = 4 },
	} :: { Take },
	-- Not used before S2.3; here so that it can be judged with the others.
	Glass = {
		{ Name = "Window glass (Pro Sound Effects)", Id = 9114592102, From = 0.5, To = 2.2, Volume = 0.7 },
	} :: { Take },
}
