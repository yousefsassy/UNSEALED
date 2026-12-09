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

	-- Falls: airborne samples from `height` down to 0 at walking pace, then the landing sample. Returns every
	-- landing value Step produced (one per sample).
	local function fall(track: any, height: number, crouching: boolean): { any }
		local landings = {}
		local start = track.position
		NoiseService.Step(track, BODY, start + Vector3.new(0, height, 0), track.time + DT, true, crouching)
		for i = 1, 4 do
			local y = height * (1 - i / 4) + 0.5
			local _, landing =
				NoiseService.Step(track, BODY, start + Vector3.new(i, y, 0), track.time + DT, false, crouching)
			table.insert(landings, landing or false)
		end
		for i = 1, 3 do
			local _, landing =
				NoiseService.Step(track, BODY, start + Vector3.new(4 + i, 0, 0), track.time + DT, true, crouching)
			table.insert(landings, landing or false)
		end
		return landings
	end

	local function count(landings: { any }): (number, any)
		local n, tier = 0, nil
		for _, landing in landings do
			if landing then
				n += 1
				tier = landing
			end
		end
		return n, tier
	end

	-- An ordinary jump on flat ground (peak about 7 studs) lands silently; repeated jumps never emit.
	t.test("ordinary jump landing makes no landing event", function()
		local track = settled()
		for _ = 1, 3 do
			local up = track.position + Vector3.new(1, 7, 0)
			local _, a = NoiseService.Step(track, BODY, up, track.time + DT, false, false)
			local _, b = NoiseService.Step(track, BODY, up - Vector3.new(-1, 7, 0), track.time + DT, true, false)
			expect.falsy(a)
			expect.falsy(b)
		end
	end)

	-- A meaningful fall lands exactly once, with its tier from the drop height.
	t.test("meaningful fall emits exactly one landing", function()
		local n, tier = count(fall(settled(), Noise.Landing.MinDrop + 1, false))
		expect.equal(n, 1)
		expect.equal(tier, "Moderate")
		n, tier = count(fall(settled(), Noise.Landing.HighDrop + 2, false))
		expect.equal(n, 1)
		expect.equal(tier, "High")
	end)

	-- The root dips below standing height on impact (or is still above it): the drop uses the ground, not the sample.
	t.test("landing drop is measured to the ground, not the dipped root", function()
		for _, sampleY in { -3, 1.2 } do
			local track = settled()
			local start = track.position
			NoiseService.Step(track, BODY, start + Vector3.new(0, 15, 0), track.time + DT, false, false)
			local _, landing = NoiseService.Step(
				track,
				BODY,
				start + Vector3.new(1, sampleY, 0),
				track.time + DT,
				true,
				false,
				start.Y
			)
			expect.equal(landing, "Moderate")
		end
	end)

	-- Crouching just before (and during) a significant fall does not suppress its landing.
	t.test("crouching does not suppress a landing", function()
		local n, tier = count(fall(settled(), Noise.Landing.HighDrop + 2, true))
		expect.equal(n, 1)
		expect.equal(tier, "High")
	end)

	-- A respawn or Reset (fresh body) mid-fall forgets the fall; a teleport-speed sample is not a fall either.
	t.test("respawn and teleport cancel a pending landing", function()
		local track = settled()
		NoiseService.Step(track, BODY, track.position + Vector3.new(0, 30, 0), track.time + DT, false, false)
		local other = {}
		NoiseService.Step(track, other, track.position, track.time + DT, false, false)
		local _, landing =
			NoiseService.Step(track, other, track.position - Vector3.new(0, 30, 0), track.time + 1, true, false)
		expect.falsy(landing)
		track = settled()
		NoiseService.Step(track, BODY, track.position + Vector3.new(0, 30, 0), track.time + DT, false, false)
		NoiseService.Step(track, BODY, track.position + Vector3.new(500, 0, 0), track.time + DT, false, false)
		_, landing =
			NoiseService.Step(track, BODY, track.position - Vector3.new(0, 30, 0), track.time + DT, true, false)
		expect.falsy(landing)
	end)

	-- Structural is reserved for the listed machinery sources; footsteps, landings and terminals cannot emit it.
	t.test("only structural sources may emit Structural", function()
		expect.equal(Noise.Tiers.Structural.Radius, math.huge)
		for _, source in { "footsteps", "landing", "terminal" } do
			expect.throws(function()
				NoiseService.Emit(Vector3.zero, "Structural", source)
			end)
		end
		expect.truthy(Noise.StructuralSources.breaker and Noise.StructuralSources.vault)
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
