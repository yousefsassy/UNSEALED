--!strict
-- Contract: src/server/Duet.luau, docs/m8_c1a/STEP2_BRIEF_094.md section 3. Runs over every permitted layout.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Clues = require(ReplicatedStorage.Shared.Config.Clues)
local Duet = require(ServerScriptService.Server.Duet)
local Melody = require(ReplicatedStorage.Shared.Config.Melody)

local LAST = #Melody.Answer

return function(t)
	local expect = t.expect

	t.test("twelve layouts, no two alike, all of them dealt", function()
		local seen, count = {}, 0
		for _, layout in Duet.Layouts() do
			local key = `{layout.other}`
			for _, place in Clues.Places do
				key ..= ` {layout.clues[place]}`
			end
			expect.falsy(seen[key])
			seen[key] = true
			count += 1
		end
		expect.equal(count, 12)
		local dealt, kinds = {}, 0
		for seed = 1, 400 do
			local layout = Duet.Deal(seed)
			local key =
				`{layout.other}{layout.clues.cluePhotograph}{layout.clues.clueSongbook}{layout.clues.clueInscription}`
			kinds += if dealt[key] then 0 else 1
			dealt[key] = true
		end
		expect.equal(kinds, 12)
		expect.equal(Duet.Deal(7).other, Duet.Deal(7).other)
	end)

	t.test("score and clues together give exactly her answer, whatever is missing", function()
		for _, layout in Duet.Layouts() do
			local notes = Duet.Score(layout)
			expect.equal(notes[LAST], false)
			expect.equal(notes[layout.other], false)
			for _, place in Clues.Places do
				local at = layout.clues[place]
				expect.truthy(notes[at] == false or notes[at] == Melody.Answer[at])
				notes[at] = Melody.Answer[at]
			end
			expect.truthy(Duet.Right(notes))
		end
	end)

	t.test("the missing note that is not the last is always found inside the house", function()
		for _, layout in Duet.Layouts() do
			expect.truthy(layout.other < LAST)
			expect.truthy(layout.clues.cluePhotograph == layout.other or layout.clues.clueSongbook == layout.other)
			expect.falsy(layout.clues.clueInscription == layout.other)
		end
	end)

	t.test("the third place only confirms a note of the score", function()
		for _, layout in Duet.Layouts() do
			local confirms = 0
			for _, at in layout.clues do
				confirms += if at ~= LAST and at ~= layout.other then 1 else 0
			end
			expect.equal(confirms, 1)
		end
	end)

	t.test("two notes: exactly what the score shows, the missing one empty in time", function()
		for _, layout in Duet.Layouts() do
			local score, hum = Duet.Score(layout), Duet.Performance(layout, 2)
			expect.equal(#hum, LAST - 1)
			local sung = 0
			for place, note in hum do
				expect.equal(note, score[place])
				sung += if note then 1 else 0
			end
			expect.equal(sung, 2)
		end
	end)

	t.test("three notes give the missing one away, never the last; four are the answer", function()
		for _, layout in Duet.Layouts() do
			local three = Duet.Performance(layout, 3)
			expect.equal(#three, LAST - 1)
			for place, note in three do
				expect.equal(note, Melody.Answer[place])
			end
			expect.falsy(Duet.Right(three))
			expect.truthy(Duet.Right(Duet.Performance(layout, 4)))
		end
	end)

	t.test("one answer is right; his call, half an answer and one note too many are not", function()
		expect.truthy(Duet.Right(table.clone(Melody.Answer)))
		expect.falsy(Duet.Right(table.clone(Melody.Call)))
		expect.falsy(Duet.Right({}))
		expect.falsy(Duet.Right({ Melody.Answer[1], Melody.Answer[2] }))
		local long = table.clone(Melody.Answer)
		table.insert(long, 1)
		expect.falsy(Duet.Right(long))
		for place = 1, LAST do
			for key = 1, Melody.Keys do
				local keys = table.clone(Melody.Answer)
				keys[place] = key
				expect.equal(Duet.Right(keys), key == Melody.Answer[place])
			end
		end
	end)

	t.test("whatever the melody: keys that exist, and his note differs from hers in every place", function()
		-- The photograph (S2.2) shows two hands on two keys: only the call tells whose is whose.
		expect.equal(#Melody.Call, LAST)
		expect.equal(#Melody.Semitones, Melody.Keys)
		for place, key in Melody.Answer do
			expect.truthy(key >= 1 and key <= Melody.Keys and key % 1 == 0)
			expect.falsy(Melody.Call[place] == key)
		end
		for _, key in Melody.Dead do
			expect.truthy(table.find(Melody.Answer, key)) -- or the hammers would not matter
		end
	end)
end
