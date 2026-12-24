--!strict
-- Contract: src/server/DropSpot.luau. Uses throwaway anchored parts far above the facility.
local ServerScriptService = game:GetService("ServerScriptService")

local DropSpot = require(ServerScriptService.Server.DropSpot)

local AT = Vector3.new(0, 500, 0) -- floor top

return function(t: any)
	local expect = t.expect

	local function part(parent: Instance, size: Vector3, position: Vector3): Part
		local p = Instance.new("Part")
		p.Anchored, p.Size, p.Position, p.Parent = true, size, position, parent
		return p
	end

	-- Builds rooms.Room.Shell.Floor, runs `body(rooms, bodies)` and always cleans up.
	local function withRoom(body: (Folder, Folder) -> ())
		local rooms, bodies = Instance.new("Folder"), Instance.new("Folder")
		local shell = Instance.new("Folder")
		shell.Name, shell.Parent = "Shell", rooms
		part(shell, Vector3.new(20, 1, 20), AT - Vector3.new(0, 0.5, 0))
		rooms.Parent, bodies.Parent = workspace, workspace
		local ok, err = pcall(body, rooms, bodies)
		rooms:Destroy()
		bodies:Destroy()
		assert(ok, err)
	end

	local origin = AT + Vector3.new(0, 3, 0)

	t.test("a clear facility floor is a drop spot", function()
		withRoom(function(rooms)
			local spot = DropSpot(rooms, origin) :: CFrame
			expect.truthy(spot and (spot.Position - AT).Magnitude < 0.01)
		end)
	end)

	t.test("a body standing there (the Listener's collider) does not obstruct the drop", function()
		withRoom(function(rooms, bodies)
			-- The Listener's only collider (3x4x2), over the spot and at floor height inside the clearance box.
			part(bodies, Vector3.new(3, 4, 2), AT + Vector3.new(0, 4.5, 0))
			part(bodies, Vector3.new(3, 4, 2), AT + Vector3.new(1.5, 2, 0))
			local spot = DropSpot(rooms, origin + Vector3.new(0, 6, 0)) :: CFrame
			expect.truthy(spot and (spot.Position - AT).Magnitude < 0.01)
		end)
	end)

	t.test("graybox parts count as a floor by name, and as an obstacle whatever their name", function()
		withRoom(function(rooms, graybox)
			local above = AT + Vector3.new(0, 20, 0)
			local floor = part(graybox, Vector3.new(20, 1, 20), above - Vector3.new(0, 0.5, 0))
			local from = above + Vector3.new(0, 3, 0)
			expect.equal(DropSpot(rooms, from, { graybox }), nil) -- "Part": a roof, a bench, a crate
			for _, name in { "Floor", "Ground", "Landing", "Porch", "Catwalk", "Switchgear" } do
				floor.Name = name
				local spot = DropSpot(rooms, from, { graybox }) :: CFrame
				expect.truthy(spot and (spot.Position - above).Magnitude < 0.01)
			end
			expect.equal(DropSpot(rooms, from), nil) -- not without the graybox: nothing within reach below
			part(graybox, Vector3.new(1, 1, 1), above + Vector3.new(1, 1, 0))
			expect.equal(DropSpot(rooms, from, { graybox }), nil)
		end)
	end)

	t.test("facility geometry in the clearance box or a non-Shell floor gives no spot", function()
		withRoom(function(rooms)
			part(rooms, Vector3.new(1, 1, 1), AT + Vector3.new(1, 1, 0))
			expect.equal(DropSpot(rooms, origin), nil)
		end)
		withRoom(function(rooms)
			part(rooms, Vector3.new(4, 1, 4), AT + Vector3.new(0, 0.5, 0)) -- a prop under the carrier, not Shell
			expect.equal(DropSpot(rooms, origin), nil)
			expect.equal(DropSpot(rooms, AT + Vector3.new(40, 3, 0)), nil) -- nothing below
		end)
	end)
end
