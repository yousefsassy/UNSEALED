--!strict
-- The tune of the duet (pure data). A PLACEHOLDER: the final melody is the owner's and still open. Nothing outside this
-- file and Config/Clues may depend on these digits. A note is the number of one of the eight keys, its mark on screen.
return {
	Keys = 8,
	Call = { 5, 3, 6, 2 }, -- his
	Answer = { 2, 4, 7, 5 }, -- hers. In every place it differs from his: the photograph needs that (tests/Duet.spec)
	Dead = { 4, 7 }, -- keys without a hammer until the fact `hammers`
	-- Sound only. Semitones of the eight keys above the lowest one, and its pitch.
	Semitones = { 0, 2, 4, 5, 7, 9, 11, 12 },
	Hz = 188,
	VoiceOctave = 2, -- she hums the same notes this many times higher
	NoteTime = 0.85, -- seconds from place to place when she hums; a missing place stays empty for as long
}
