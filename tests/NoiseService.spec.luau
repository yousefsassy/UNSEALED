--!strict
-- Contract (docs/GDD.md, Config/Noise): stationary None, crouching Low, walking Moderate, sprinting High,
-- derived from observed horizontal movement. A crouch claim never lowers the tier of fast movement.
-- Respawns and fresh tracks get a grace period; unexplained position jumps are High; a jump holds the take-off
-- tier briefly and a long fall goes silent; vertical movement alone makes no footstep noise.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Movement = require(ReplicatedStorage.Shared.Config.Movement)
local Noise = require(ReplicatedStorage.Shared.Config.Noise)
local NoiseService = require(ServerScriptService.Server.Services.NoiseService)

return function(t: any)
	local expect = t.expect
	local BODY = {}
	local DT = Noise.SampleInterval

	-- A track already past its grace period at x = 0, t = 10.
	local function settled()
		local track = NoiseService.NewTrack()
		NoiseService.Step(track, BODY, Vector3.zero, 0, true, false)
		NoiseService.Step(track, BODY, Vector3.zero, 10, true, false)
		return track
	end

	-- Moves `speed` studs/s along X for one sample interval.
	local function move(track: any, speed: number, grounded: boolean, crouching: boolean)
		local position = track.position + Vector3.new(speed * DT, 0, 0)
		return NoiseService.Step(track, BODY, position, track.time + DT, grounded, crouching)
	end

	-- Each configured stance speed lands in its own tier.
	t.test("configured speeds map to their tiers", function()
		expect.equal(NoiseService.Classify(0, false), "None")
		expect.equal(NoiseService.Classify(Movement.CrouchSpeed, true), "Low")
		expect.equal(NoiseService.Classify(Movement.WalkSpeed, false), "Moderate")
		expect.equal(NoiseService.Classify(Movement.SprintSpeed, false), "High")
	end)

	-- Standing still is silent whatever the stance.
	t.test("stationary is None", function()
		expect.equal(move(settled(), 0, true, false), "None")
		expect.equal(move(settled(), 0, true, true), "None")
	end)

	-- A crouch claim at walking or sprinting pace earns no reduction.
	t.test("crouch claim does not hide fast movement", function()
		expect.equal(move(settled(), Movement.WalkSpeed, true, true), "Moderate")
		expect.equal(move(settled(), Movement.SprintSpeed, true, true), "High")
	end)

	-- Moving at crouch pace while standing is still Moderate.
	t.test("slow walking without crouch is Moderate", function()
		expect.equal(move(settled(), Movement.CrouchSpeed, true, false), "Moderate")
	end)

	-- Speed above sprint but below teleport (speed hack) is High.
	t.test("abnormal speed is High", function()
		expect.equal(move(settled(), Movement.SprintSpeed * 2, true, false), "High")
	end)

	-- An unexplained jump in position is High, and the next normal sample is classified normally.
	t.test("unexplained teleport is High then recovers", function()
		local track = settled()
		expect.equal(move(track, Noise.TeleportSpeed * 5, true, false), "High")
		expect.equal(move(track, Movement.CrouchSpeed, true, true), "Low")
	end)

	-- A new body (respawn) is silent through the grace period even if it moved far.
	t.test("respawn gets a grace period", function()
		local track = settled()
		local newBody = {}
		expect.equal(NoiseService.Step(track, newBody, Vector3.new(500, 0, 0), track.time + DT, true, false), "None")
		expect.equal(
			NoiseService.Step(track, newBody, Vector3.new(1000, 0, 0), track.time + DT / 2, true, false),
			"None"
		)
	end)

	-- After the grace period a respawned body is classified normally.
	t.test("respawned body is classified after grace", function()
		local track = settled()
		local newBody = {}
		NoiseService.Step(track, newBody, Vector3.zero, 20, true, false)
		NoiseService.Step(track, newBody, Vector3.zero, 20 + Noise.SpawnGrace + 0.01, true, false)
		local position = track.position + Vector3.new(Movement.SprintSpeed * DT, 0, 0)
		expect.equal(NoiseService.Step(track, newBody, position, track.time + DT, true, false), "High")
	end)

	-- A jump keeps the take-off tier while briefly airborne.
	t.test("short jump holds the take-off tier", function()
		local track = settled()
		expect.equal(move(track, Movement.SprintSpeed, true, false), "High")
		expect.equal(move(track, Movement.SprintSpeed, false, false), "High")
	end)

	-- A long fall goes silent once AirHoldTime has passed.
	t.test("long fall goes silent", function()
		local track = settled()
		move(track, Movement.WalkSpeed, true, false)
		local samples = math.ceil(Noise.AirHoldTime / DT) + 2
		local tier = nil
		for _ = 1, samples do
			tier = move(track, Movement.WalkSpeed, false, false)
		end
		expect.equal(tier, "None")
	end)

	-- Pure vertical movement (falling straight down while grounded on landing) makes no footstep noise.
	t.test("vertical movement alone is None", function()
		local track = settled()
		local position = track.position + Vector3.new(0, -40, 0)
		expect.equal(NoiseService.Step(track, BODY, position, track.time + DT, true, false), "None")
	end)

	-- A non-finite position (corrupt sample) is treated as loud, not silent.
	t.test("NaN position is High", function()
		local track = settled()
		local nan = 0 / 0
		expect.equal(NoiseService.Step(track, BODY, Vector3.new(nan, 0, 0), track.time + DT, true, false), "High")
	end)

	-- Emit reaches subscribers with the configured radius, and unsubscribing stops delivery.
	t.test("emit reaches subscribers and unsubscribe stops it", function()
		local received = {}
		local unsubscribe = NoiseService.OnNoise(function(event)
			table.insert(received, event)
		end)
		NoiseService.Emit(Vector3.zero, "Moderate", "spec")
		unsubscribe()
		NoiseService.Emit(Vector3.zero, "High", "spec")
		task.wait()
		expect.equal(#received, 1)
		expect.equal(received[1].radius, Noise.Tiers.Moderate.Radius)
		expect.equal(received[1].source, "spec")
	end)
end
