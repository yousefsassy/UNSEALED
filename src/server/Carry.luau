--!strict
-- One thing that at most one player carries (the artifact, the evidence case). It knows who and where they last stood on
-- good ground; the owner (VaultService, EvidenceService) moves the thing itself. Spec: tests/Carry.spec.luau.
-- onLost(player, spot) runs once when the carrier dies, respawns or leaves. spot: the last good ground, or nil.
-- Every change happens with no yield, so two players can never both have it.
export type Carry = {
	Holder: () -> Player?,
	Take: (player: Player, humanoid: Humanoid, spot: Vector3?) -> boolean, -- false: somebody has it
	Sample: (spot: Vector3) -> (),
	Lose: (player: Player) -> (), -- does nothing unless this player has it
	Freeze: () -> (), -- the carrier keeps it whatever happens, until Clear
	Clear: () -> (),
}

return function(onLost: (player: Player, spot: Vector3?) -> ()): Carry
	local holder: Player? = nil
	local last: Vector3? = nil
	local frozen = false
	local connections: { RBXScriptConnection } = {}
	local carry = {}

	-- Inside a closet is no good ground: a thing lost there would lie behind its shut door, out of everybody's reach.
	local function shutIn(player: Player): boolean
		return player:GetAttribute("Closet") ~= nil
	end

	function carry.Holder(): Player?
		return holder
	end

	function carry.Clear()
		for _, connection in connections do
			connection:Disconnect()
		end
		table.clear(connections)
		holder, last, frozen = nil, nil, false
	end

	function carry.Lose(player: Player)
		if holder ~= player or frozen then
			return
		end
		local spot = last
		carry.Clear()
		onLost(player, spot)
	end

	function carry.Take(player: Player, humanoid: Humanoid, spot: Vector3?): boolean
		if holder then
			return false
		end
		holder, last = player, if shutIn(player) then nil else spot
		local function lose()
			carry.Lose(player)
		end
		table.insert(connections, humanoid.Died:Connect(lose))
		table.insert(connections, player.CharacterRemoving:Connect(lose))
		return true
	end

	function carry.Sample(spot: Vector3)
		if holder and not shutIn(holder) then
			last = spot
		end
	end

	function carry.Freeze()
		frozen = true
	end

	return carry
end
