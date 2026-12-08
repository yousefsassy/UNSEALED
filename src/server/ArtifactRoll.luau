--!strict
-- Pure weighted artifact selection (server-only, like ElectricalPuzzle). A roll is a whole number 1..total;
-- entries own consecutive ranges in catalog order, so with weights 450/280/170/70/27/3:
--   1-450 Common, 451-730 Uncommon, 731-900 Rare, 901-970 Epic, 971-997 Legendary, 998-1000 Forbidden.
-- The randomness is injected (a Random), so specs and Studio overrides are deterministic.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Artifacts = require(ReplicatedStorage.Shared.Config.Artifacts)

type Artifact = Artifacts.Artifact

local ArtifactRoll = {}

-- Checks ids are unique and non-empty and weights are positive whole numbers; returns the total weight.
function ArtifactRoll.Validate(catalog: { Artifact }): number
	assert(#catalog > 0, "ArtifactRoll: empty catalog")
	local seen: { [string]: boolean } = {}
	local total = 0
	for _, artifact in catalog do
		assert(type(artifact.Id) == "string" and artifact.Id ~= "", "ArtifactRoll: artifact without Id")
		assert(not seen[artifact.Id], `ArtifactRoll: duplicate Id {artifact.Id}`)
		seen[artifact.Id] = true
		local weight = artifact.Weight
		assert(type(weight) == "number" and weight >= 1 and weight % 1 == 0, `ArtifactRoll: bad weight {artifact.Id}`)
		total += weight
	end
	return total
end

-- The entry owning roll (1..total). Errors outside that range or for a non-integer.
function ArtifactRoll.Pick(catalog: { Artifact }, roll: number): Artifact
	assert(type(roll) == "number" and roll % 1 == 0 and roll >= 1, `ArtifactRoll: bad roll {roll}`)
	local upper = 0
	for _, artifact in catalog do
		upper += artifact.Weight
		if roll <= upper then
			return artifact
		end
	end
	error(`ArtifactRoll: roll {roll} above total {upper}`)
end

-- One roll from rng; returns the artifact and the roll number (for the server log).
function ArtifactRoll.Roll(catalog: { Artifact }, rng: Random): (Artifact, number)
	local roll = rng:NextInteger(1, ArtifactRoll.Validate(catalog))
	return ArtifactRoll.Pick(catalog, roll), roll
end

return ArtifactRoll
