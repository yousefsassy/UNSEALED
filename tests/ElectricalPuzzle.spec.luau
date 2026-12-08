--!strict
-- Contract: every generated puzzle is a solvable permutation with exactly `known` schedule pairs; the same seed
-- reproduces it and different seeds vary; patches move, displace and pull wires; only the exact solution solves.
local ServerScriptService = game:GetService("ServerScriptService")

local ElectricalPuzzle = require(ServerScriptService.Server.ElectricalPuzzle)

local N, KNOWN = 5, 2

return function(t: any)
	local expect = t.expect

	local function isPermutation(list: { number }, n: number): boolean
		if #list ~= n then
			return false
		end
		local seen = {}
		for _, v in list do
			if v < 1 or v > n or v % 1 ~= 0 or seen[v] then
				return false
			end
			seen[v] = true
		end
		return true
	end

	t.test("1000 seeds give valid, solvable puzzles", function()
		for seed = 1, 1000 do
			local puzzle = ElectricalPuzzle.Generate(Random.new(seed), N, KNOWN)
			expect.truthy(isPermutation(puzzle.solution, N))
			expect.equal(#puzzle.known, KNOWN)
			local seen = {}
			for _, feed in puzzle.known do
				expect.truthy(feed >= 1 and feed <= N and not seen[feed])
				seen[feed] = true
			end
			local patch = ElectricalPuzzle.NewPatch(N)
			for feed, terminal in puzzle.solution do
				expect.equal(ElectricalPuzzle.Patch(patch, feed, terminal), nil)
			end
			expect.truthy(ElectricalPuzzle.Solved(patch, puzzle.solution))
			expect.equal(ElectricalPuzzle.Reading(patch, puzzle.solution), N)
		end
	end)

	t.test("4 and 6 connections also generate", function()
		for _, n in { 4, 6 } do
			expect.truthy(isPermutation(ElectricalPuzzle.Generate(Random.new(7), n, 2).solution, n))
		end
	end)

	t.test("same seed reproduces the puzzle", function()
		local a = ElectricalPuzzle.Generate(Random.new(424242), N, KNOWN)
		local b = ElectricalPuzzle.Generate(Random.new(424242), N, KNOWN)
		expect.equal(ElectricalPuzzle.Encode(a.solution), ElectricalPuzzle.Encode(b.solution))
		expect.equal(ElectricalPuzzle.EncodeKnown(a), ElectricalPuzzle.EncodeKnown(b))
	end)

	t.test("different seeds vary", function()
		local distinct, count = {}, 0
		for seed = 1, 50 do
			local key = ElectricalPuzzle.Encode(ElectricalPuzzle.Generate(Random.new(seed * 7919), N, KNOWN).solution)
			if not distinct[key] then
				distinct[key] = true
				count += 1
			end
		end
		expect.truthy(count >= 30) -- 120 permutations; 50 seeds rarely collide this much
	end)

	t.test("bad sizes are refused", function()
		expect.throws(function()
			ElectricalPuzzle.Generate(Random.new(1), 5, 5)
		end)
		expect.throws(function()
			ElectricalPuzzle.Generate(Random.new(1), 0, 0)
		end)
	end)

	t.test("patch rules: seat, displace, pull, no-change, range", function()
		local patch = ElectricalPuzzle.NewPatch(N)
		expect.equal(ElectricalPuzzle.Patch(patch, 1, 3), nil)
		expect.equal(ElectricalPuzzle.Encode(patch), "3,0,0,0,0")
		expect.equal(ElectricalPuzzle.Patch(patch, 1, 3), "nochange")
		expect.equal(ElectricalPuzzle.Patch(patch, 2, 3), nil) -- feed 2 takes terminal 3, feed 1 drops loose
		expect.equal(ElectricalPuzzle.Encode(patch), "0,3,0,0,0")
		expect.equal(ElectricalPuzzle.Patch(patch, 2, 0), nil) -- pull
		expect.equal(ElectricalPuzzle.Encode(patch), "0,0,0,0,0")
		expect.equal(ElectricalPuzzle.Patch(patch, 2, 0), "nochange")
		for _, bad in { { 0, 1 }, { 6, 1 }, { 1, 6 }, { 1, -1 }, { 1.5, 1 }, { 1, 0 / 0 }, { math.huge, 1 } } do
			expect.equal(ElectricalPuzzle.Patch(patch, bad[1], bad[2]), "range")
		end
		expect.equal(ElectricalPuzzle.Encode(patch), "0,0,0,0,0")
	end)

	t.test("wrong arrangements never solve", function()
		local solution = ElectricalPuzzle.Generate(Random.new(99), N, KNOWN).solution
		-- every rotation of the solution except the identity is a full arrangement with 0 correct wires
		for shift = 1, N - 1 do
			local patch = ElectricalPuzzle.NewPatch(N)
			for feed = 1, N do
				patch[feed] = solution[(feed + shift - 1) % N + 1]
			end
			expect.falsy(ElectricalPuzzle.Solved(patch, solution))
			expect.equal(ElectricalPuzzle.Reading(patch, solution), 0)
		end
		-- one swapped pair: N - 2 correct, not solved
		local patch = table.clone(solution)
		patch[1], patch[2] = patch[2], patch[1]
		expect.falsy(ElectricalPuzzle.Solved(patch, solution))
		expect.equal(ElectricalPuzzle.Reading(patch, solution), N - 2)
		-- a partial correct patch is not solved
		local partial = table.clone(solution)
		partial[N] = 0
		expect.falsy(ElectricalPuzzle.Solved(partial, solution))
	end)

	t.test("known pairs match the solution", function()
		local puzzle = ElectricalPuzzle.Generate(Random.new(5), N, KNOWN)
		for pair in string.gmatch(ElectricalPuzzle.EncodeKnown(puzzle), "[^,]+") do
			local feed, terminal = string.match(pair, "^(%d+):(%d+)$")
			expect.equal(puzzle.solution[tonumber(feed) :: number], tonumber(terminal))
		end
	end)
end
