--!strict
-- Contract: the canonical catalog totals 1000; every integer roll 1..1000 maps to the tier owning its range; rolls
-- outside the range are refused; 100k rolls match the weights within ±0.5 percentage points; the same seed gives
-- the same sequence.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Artifacts = require(ReplicatedStorage.Shared.Config.Artifacts)
local ArtifactRoll = require(ServerScriptService.Server.ArtifactRoll)

local CATALOG = Artifacts.Catalog
-- Canonical ranges (docs/GDD.md §5): inclusive upper bound per id, in catalog order.
local RANGES = {
	{ "EmergencySupplies", "Common", 450 },
	{ "WhisperingRadio", "Uncommon", 730 },
	{ "BlindEye", "Rare", 900 },
	{ "BrokenClock", "Epic", 970 },
	{ "MirrorHeart", "Legendary", 997 },
	{ "FirstSeal", "Forbidden", 1000 },
}

return function(t: any)
	local expect = t.expect

	local function expected(roll: number): (string, string)
		for _, range in RANGES do
			if roll <= range[3] then
				return range[1], range[2]
			end
		end
		error("out of range")
	end

	t.test("catalog is valid and totals 1000", function()
		expect.equal(ArtifactRoll.Validate(CATALOG), 1000)
		expect.equal(#CATALOG, 6)
		for _, artifact in CATALOG do
			expect.truthy(Artifacts.RarityLight[artifact.Rarity])
			expect.truthy(artifact.Name ~= "" and artifact.Description ~= "" and artifact.Benefit ~= "")
			expect.truthy(artifact.Effect.Key ~= "" and artifact.Effect.Needs ~= "")
		end
	end)

	t.test("all 1000 integer rolls map to the canonical tier", function()
		for roll = 1, 1000 do
			local artifact = ArtifactRoll.Pick(CATALOG, roll)
			local id, rarity = expected(roll)
			expect.equal(artifact.Id, id)
			expect.equal(artifact.Rarity, rarity)
		end
	end)

	t.test("boundary rolls", function()
		local cases = {
			{ 1, "EmergencySupplies" },
			{ 450, "EmergencySupplies" },
			{ 451, "WhisperingRadio" },
			{ 730, "WhisperingRadio" },
			{ 731, "BlindEye" },
			{ 900, "BlindEye" },
			{ 901, "BrokenClock" },
			{ 970, "BrokenClock" },
			{ 971, "MirrorHeart" },
			{ 997, "MirrorHeart" },
			{ 998, "FirstSeal" },
			{ 1000, "FirstSeal" },
		}
		for _, case in cases do
			expect.equal(ArtifactRoll.Pick(CATALOG, case[1]).Id, case[2])
		end
	end)

	t.test("rolls outside 1..1000 or non-integer are refused", function()
		for _, roll in { 0, -1, 1001, 1.5, 0 / 0, math.huge } do
			expect.throws(function()
				ArtifactRoll.Pick(CATALOG, roll)
			end)
		end
	end)

	t.test("invalid catalogs are refused", function()
		expect.throws(function()
			ArtifactRoll.Validate({})
		end)
		local duplicate = table.clone(CATALOG)
		table.insert(duplicate, CATALOG[1])
		expect.throws(function()
			ArtifactRoll.Validate(duplicate)
		end)
	end)

	t.test("100k rolls match the weights within 0.5 percentage points", function()
		local rng = Random.new(20261208)
		local counts: { [string]: number } = {}
		local n = 100000
		for _ = 1, n do
			local artifact = ArtifactRoll.Roll(CATALOG, rng)
			counts[artifact.Rarity] = (counts[artifact.Rarity] or 0) + 1
		end
		local report = {}
		for _, artifact in CATALOG do
			local observed = 100 * (counts[artifact.Rarity] or 0) / n
			local wanted = artifact.Weight / 10
			table.insert(report, string.format("%s %.3f%% (config %.1f%%)", artifact.Rarity, observed, wanted))
			expect.truthy(math.abs(observed - wanted) <= 0.5)
		end
		print(`[ArtifactRoll] 100k distribution: {table.concat(report, ", ")}`)
	end)

	t.test("same seed gives the same results", function()
		for _, seed in { 1, 42, 987654321 } do
			local a, b = Random.new(seed), Random.new(seed)
			for _ = 1, 1000 do
				local first, rollA = ArtifactRoll.Roll(CATALOG, a)
				local second, rollB = ArtifactRoll.Roll(CATALOG, b)
				expect.equal(rollA, rollB)
				expect.equal(first.Id, second.Id)
			end
		end
	end)
end
