--!strict
-- Contract: src/server/Carry.luau. Needs one player in the server (solo Play); the body is a throwaway Humanoid.
local Players = game:GetService("Players")
local ServerScriptService = game:GetService("ServerScriptService")

local Carry = require(ServerScriptService.Server.Carry)

return function(t: any)
	local expect = t.expect
	local player = Players:GetPlayers()[1]
	if not player then
		return
	end

	local function new(): (Carry.Carry, { any }, Humanoid)
		local lost = {}
		local carry = Carry(function(who, spot)
			table.insert(lost, { who = who, spot = spot })
		end)
		return carry, lost, Instance.new("Humanoid")
	end

	t.test("one carrier at a time", function()
		local carry, _, humanoid = new()
		expect.truthy(carry.Take(player, humanoid, Vector3.zero))
		expect.falsy(carry.Take(player, humanoid, Vector3.zero))
		expect.equal(carry.Holder(), player)
		carry.Clear()
		expect.equal(carry.Holder(), nil)
		expect.truthy(carry.Take(player, humanoid, nil))
		carry.Clear()
	end)

	t.test("losing it is reported once, with the last good ground", function()
		local carry, lost, humanoid = new()
		carry.Lose(player) -- carries nothing
		expect.equal(#lost, 0)
		carry.Take(player, humanoid, Vector3.zero)
		carry.Sample(Vector3.one)
		carry.Lose(player)
		carry.Lose(player)
		expect.equal(#lost, 1)
		expect.equal(lost[1].spot, Vector3.one)
		expect.equal(carry.Holder(), nil)
	end)

	t.test("inside a closet is no good ground", function()
		local carry, lost, humanoid = new()
		carry.Take(player, humanoid, Vector3.zero)
		player:SetAttribute("Closet", "Spec")
		carry.Sample(Vector3.one)
		player:SetAttribute("Closet", nil)
		carry.Lose(player)
		expect.equal(lost[1].spot, Vector3.zero)

		player:SetAttribute("Closet", "Spec")
		carry.Take(player, humanoid, Vector3.one) -- through its open door
		player:SetAttribute("Closet", nil)
		carry.Lose(player)
		expect.equal(lost[2].spot, nil)
	end)

	t.test("setting it down cuts the old carrier's callbacks", function()
		local carry, lost, humanoid = new()
		carry.Take(player, humanoid, Vector3.zero)
		carry.Clear()
		carry.Lose(player)
		expect.equal(#lost, 0)
	end)

	t.test("frozen: the carrier keeps it until Clear", function()
		local carry, lost, humanoid = new()
		carry.Take(player, humanoid, Vector3.zero)
		carry.Freeze()
		carry.Lose(player)
		expect.equal(#lost, 0)
		expect.equal(carry.Holder(), player)
		carry.Clear()
		carry.Take(player, humanoid, Vector3.zero)
		carry.Lose(player)
		expect.equal(#lost, 1)
	end)
end
