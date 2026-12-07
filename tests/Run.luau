--!strict
-- Minimal spec runner (ServerStorage.Tests.Run). Each "<Name>.spec" ModuleScript returns function(t) and registers
-- cases with t.test(name, fn); t.expect holds the matchers. Run during Play from execute_luau on the Server:
--   return require(game.ServerStorage.Tests.Run)()      -- or (filter) to run specs whose name contains filter
-- Prints [PASS]/[FAIL] lines and a [SUMMARY]; returns { run, passed, failed }.
local expect = {}

function expect.equal(actual: any, expected: any)
	if actual ~= expected then
		error(`expected {tostring(expected)}, got {tostring(actual)}`, 2)
	end
end

function expect.truthy(value: any)
	if not value then
		error(`expected truthy, got {tostring(value)}`, 2)
	end
end

function expect.falsy(value: any)
	if value then
		error(`expected falsy, got {tostring(value)}`, 2)
	end
end

function expect.throws(fn: () -> ())
	if pcall(fn) then
		error("expected an error, none was raised", 2)
	end
end

return function(filter: string?)
	local totals = { run = 0, passed = 0, failed = 0 }
	for _, module in script.Parent:GetChildren() do
		if not module:IsA("ModuleScript") or not string.match(module.Name, "%.spec$") then
			continue
		end
		if filter and not string.find(module.Name, filter, 1, true) then
			continue
		end
		local t = { expect = expect }
		function t.test(name: string, fn: () -> ())
			totals.run += 1
			local ok, err = pcall(fn)
			if ok then
				totals.passed += 1
				print(`[PASS] {module.Name} > {name}`)
			else
				totals.failed += 1
				warn(`[FAIL] {module.Name} > {name} | {err}`)
			end
		end
		local ok, err = pcall(function()
			((require :: any)(module) :: (any) -> ())(t)
		end)
		if not ok then
			totals.run += 1
			totals.failed += 1
			warn(`[FAIL] {module.Name} | could not build cases: {err}`)
		end
	end
	print(`[SUMMARY] {totals.run} run, {totals.passed} passed, {totals.failed} failed`)
	return totals
end
