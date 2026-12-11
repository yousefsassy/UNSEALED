--!strict
-- Contract: InteractionService.CanReach, the gate every prompt and panel action passes (docs/ARCHITECTURE.md
-- "Interaction pattern", "Round lifecycle"): only an acting agent of this expedition, alive, in range and in sight.
-- Runs against the real Facility prompts with throwaway bodies; players are plain tables. Nothing here yields, and the
-- round state it borrows is put back before each case ends.
local ServerScriptService = game:GetService("ServerScriptService")

local InteractionService = require(ServerScriptService.Server.Services.InteractionService)
local RoundState = require(ServerScriptService.Server.RoundState)

-- Where an agent stands to use each object (root position, standing on the facility floor).
local STATIONS = {
	{ path = { "SecurityAntechamber", "Props", "SecurityTerminal" }, at = Vector3.new(10, -96.9, -128) },
	{ path = { "PowerRoom", "Props", "JunctionBoxWall" }, at = Vector3.new(-62.5, -96.9, -91) },
	{ path = { "PowerRoom", "Props", "MainBreaker" }, at = Vector3.new(-66, -96.9, -83.7) },
	{ path = { "VaultChamber", "Props", "VaultDoor" }, at = Vector3.new(0, -96.9, -190.2) },
}

return function(t: any)
	local expect = t.expect

	local function body(at: Vector3): Model
		local model = Instance.new("Model")
		for name, offset in { HumanoidRootPart = Vector3.zero, Head = Vector3.new(0, 1.5, 0) } do
			local part = Instance.new("Part")
			part.Name, part.Size, part.Position = name, Vector3.one, at + offset
			part.Anchored, part.CanCollide, part.CanQuery = true, false, false
			part.Parent = model
		end
		model.PrimaryPart = model:FindFirstChild("HumanoidRootPart") :: BasePart
		Instance.new("Humanoid").Parent = model
		model.Parent = workspace
		return model
	end

	-- For each station: a living body stands there during `phase`; `check(target, player, character, at)` runs.
	local function atEach(phase: string, check: (Instance, any, Model, Vector3) -> ())
		local wasPhase, wasAttribute = RoundState.Phase(), workspace:GetAttribute("Phase")
		RoundState.SetPhase(phase)
		local ok, err = true, nil :: any
		for _, station in STATIONS do
			local target: Instance = workspace:FindFirstChild("Facility"):FindFirstChild("Rooms")
			for _, name in station.path do
				target = target:FindFirstChild(name) :: Instance
			end
			local character = body(station.at)
			local player: any = { Character = character }
			ok, err = pcall(check, target, player, character, station.at)
			RoundState.SetAgent(player, nil)
			character:Destroy()
			if not ok then
				err = `{target.Name}: {err}`
				break
			end
		end
		RoundState.SetPhase(wasPhase)
		workspace:SetAttribute("Phase", wasAttribute)
		assert(ok, err)
	end

	local function refused(player: any, target: Instance, reason: string)
		local ok, why = InteractionService.CanReach(player, target)
		expect.equal(ok, false)
		expect.equal(why, reason)
	end

	t.test("an acting agent in range and in sight may use each object", function()
		atEach("Expedition", function(target, player, character)
			RoundState.SetAgent(player, character)
			local ok, why = InteractionService.CanReach(player, target)
			expect.equal(why, nil)
			expect.equal(ok, true)
		end)
	end)

	t.test("a living non-participant standing in the same place is refused everywhere", function()
		atEach("Expedition", function(target, player)
			refused(player, target, "inactive")
		end)
	end)

	t.test("a participant on a body this expedition did not spawn is refused", function()
		atEach("Expedition", function(target, player, character, at)
			RoundState.SetAgent(player, character)
			local foreign = body(at)
			player.Character = foreign
			local ok, err = pcall(refused, player, target, "inactive")
			foreign:Destroy()
			assert(ok, err)
		end)
	end)

	t.test("an agent is refused outside Expedition", function()
		for _, phase in { "Idle", "Resetting", "Preparing", "Results" } do
			atEach(phase, function(target, player, character)
				RoundState.SetAgent(player, character)
				refused(player, target, "inactive")
			end)
		end
	end)

	t.test("an agent beyond the prompt's range plus the slack is refused", function()
		atEach("Expedition", function(target, player, character)
			RoundState.SetAgent(player, character)
			character:PivotTo(character:GetPivot() + Vector3.new(0, 20, 0))
			refused(player, target, "reach")
		end)
	end)
end
