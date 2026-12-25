--!strict
-- Where the missing notes of her answer are found, and the words for it (pure data). Which note is in which place is dealt
-- on the server (src/server/Duet) and sent only once somebody has read it. Pictures instead of words: S2.2.
return {
	Places = { "cluePhotograph", "clueSongbook", "clueInscription" }, -- facts of Config/Chapter
	Inside = { "cluePhotograph", "clueSongbook" }, -- one of these holds the missing note that is not the last
	Note = "Her %s note is %d.",
	Order = { "first", "second", "third", "fourth" },
	Call = "His four notes: %s.",
	Score = "HER ANSWER",
	Blot = "▒", -- a place nobody can read
}
