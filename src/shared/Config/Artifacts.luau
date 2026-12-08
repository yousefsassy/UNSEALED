--!strict
-- Artifact catalog (pure data). The server rolls one entry per vault opening with these integer weights (total
-- 1000, so each tier's chance is weight / 10 %). Canonical rarities: docs/GDD.md §5. The roll itself and the seed
-- never leave the server; the weights are public on purpose (odds transparency).
-- Effect.Needs names the milestone whose systems the effect requires. No effect is implemented in M4: the
-- artifact is identified, revealed and carried only.
-- Model is the template name in ServerStorage.Artifacts (Studio-owned).
export type Artifact = {
	Id: string,
	Name: string,
	Rarity: string,
	Weight: number,
	Description: string,
	Benefit: string,
	Curse: string?,
	Model: string,
	Effect: { Key: string, Needs: string },
}

local Artifacts = {}

Artifacts.Catalog = {
	{
		Id = "EmergencySupplies",
		Name = "Emergency Supplies",
		Rarity = "Common",
		Weight = 450,
		Description = "A sealed 1987 field locker. Its manifest is still taped to the lid.",
		Benefit = "Supplies",
		Model = "EmergencySupplies",
		Effect = { Key = "Supplies", Needs = "MVP" },
	},
	{
		Id = "WhisperingRadio",
		Name = "Whispering Radio",
		Rarity = "Uncommon",
		Weight = 280,
		Description = "A field radio tuned to a frequency nobody assigned.",
		Benefit = "Detects entities",
		Curse = "Produces false transmissions",
		Model = "WhisperingRadio",
		Effect = { Key = "DetectEntities", Needs = "M5" },
	},
	{
		Id = "BlindEye",
		Name = "Blind Eye",
		Rarity = "Rare",
		Weight = 170,
		Description = "An obsidian eye in a stone cradle. It follows nothing, yet it is never still.",
		Benefit = "Reveals hidden rooms",
		Curse = "Disrupts light sources",
		Model = "BlindEye",
		Effect = { Key = "RevealHiddenRooms", Needs = "MVP" },
	},
	{
		Id = "BrokenClock",
		Name = "Broken Clock",
		Rarity = "Epic",
		Weight = 70,
		Description = "Its hands stopped at 03:17. Sometimes they are somewhere else.",
		Benefit = "Temporarily freezes entities",
		Curse = "Temporal distortions",
		Model = "BrokenClock",
		Effect = { Key = "FreezeEntities", Needs = "M5" },
	},
	{
		Id = "MirrorHeart",
		Name = "Mirror Heart",
		Rarity = "Legendary",
		Weight = 27,
		Description = "A heart of mirrored shards. Your reflection in it is a moment late.",
		Benefit = "Creates a decoy",
		Curse = "Releases a hostile reflection",
		Model = "MirrorHeart",
		Effect = { Key = "Decoy", Needs = "M5" },
	},
	{
		Id = "FirstSeal",
		Name = "The First Seal",
		Rarity = "Forbidden",
		Weight = 3,
		Description = "The stone the facility was built to keep closed.",
		Benefit = "Triggers an extraordinary forbidden encounter",
		Model = "FirstSeal",
		Effect = { Key = "ForbiddenEncounter", Needs = "Later" },
	},
} :: { Artifact }

-- Containment light colour per rarity: a restrained cue (docs/VISUAL_DIRECTION.md palette).
Artifacts.RarityLight = {
	Common = Color3.fromHex("7FB8D9"),
	Uncommon = Color3.fromHex("7FB8D9"),
	Rare = Color3.fromHex("7FB8D9"),
	Epic = Color3.fromHex("C2401E"),
	Legendary = Color3.fromHex("C2401E"),
	Forbidden = Color3.fromHex("F2F4FF"),
} :: { [string]: Color3 }

return Artifacts
