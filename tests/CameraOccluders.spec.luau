--!strict
-- Contract: src/client/CameraOccluders.luau (the spectator camera never rests inside visual-only art, and nothing else
-- can see the mirror). Uses throwaway parts far from the facility; a client module, run here in the server's DataModel.
local StarterPlayer = game:GetService("StarterPlayer")

local CameraOccluders = require(StarterPlayer.StarterPlayerScripts.Client.CameraOccluders)

local ORIGIN = Vector3.new(0, 5000, 0)
local BACK = Vector3.zAxis

return function(t: any)
	local expect = t.expect

	-- A 2-stud visual-only beam across the boom, 4 to 6 studs out, in a fresh mirrored folder.
	local function with(check: (Part, Folder) -> ())
		local root = Instance.new("Folder")
		root.Parent = workspace
		CameraOccluders.Mirror(root)
		local beam = Instance.new("Part")
		beam.Size, beam.Position = Vector3.new(10, 2, 2), ORIGIN + BACK * 5
		beam.Anchored, beam.CanCollide, beam.CanQuery = true, false, false
		beam.Parent = root
		task.wait()
		local ok, err = pcall(check, beam, root)
		root:Destroy()
		task.wait()
		assert(ok, err)
	end
	local function settle(length: number): (number, boolean)
		return CameraOccluders.Settle(ORIGIN, BACK, length)
	end

	t.test("the camera rests in front of art it would sit in, and passes art it clears", function()
		with(function()
			local rest = settle(5)
			expect.truthy(rest < 3.8 and rest > 3.7) -- beam face at 4, minus the clearance
			expect.equal(settle(rest), rest) -- stable: no creeping or flicker on the next frame
			expect.equal(settle(3), 3)
			expect.equal(settle(8), 8) -- beyond the beam: passing it does not pull the camera in
		end)
		expect.equal(settle(5), 5) -- gone with its folder
	end)

	t.test("art around the origin is ignored instead of trapping the camera", function()
		with(function(beam)
			beam.Position = ORIGIN
			task.wait()
			local rest, clear = settle(0.5)
			expect.equal(rest, 0.5)
			expect.falsy(clear) -- so SpectatorView lowers its pivot
			expect.truthy(select(2, settle(3))) -- backed right out of it
		end)
	end)

	t.test("the mirror follows movement, visibility and collision", function()
		with(function(beam)
			beam.Position += BACK * 10
			task.wait()
			expect.equal(settle(5), 5)
			beam.Position -= BACK * 10
			task.wait()
			expect.truthy(settle(5) < 4)
			beam.Transparency = 1
			task.wait()
			expect.equal(settle(5), 5)
			beam.Transparency = 0
			beam.CanCollide = true -- now the camera's workspace sweep stops at it
			task.wait()
			expect.equal(settle(5), 5)
		end)
	end)

	t.test("workspace queries never see the art or its copy", function()
		with(function(beam)
			expect.equal(workspace:Raycast(ORIGIN, BACK * 8), nil)
			expect.equal(#workspace:GetPartBoundsInRadius(beam.Position, 1), 0)
			expect.falsy(beam.CanQuery)
		end)
	end)
end
