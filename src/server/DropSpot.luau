--!strict
-- Where a dropped artifact or the case can rest and be recovered (spec: tests/DropSpot.spec): a floor below origin that
-- faces up, with a clear standing box above it. nil when there is none.
-- A floor is a facility Shell part under `rooms`, or a part under `graybox` with a floor's name (M8's surface, gallery,
-- archive and lift). Only geometry under those two counts: bodies (players, the Listener) move away again.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Vault = require(ReplicatedStorage.Shared.Config.Vault)

local FLOORS: { [string]: boolean } = {
	Floor = true,
	Ground = true,
	Landing = true,
	Porch = true,
	HeadworksRamp = true,
	HutRamp = true,
	RoadSpawn = true,
	Catwalk = true,
	Switchgear = true, -- the generator cabin stands on it
}

local ray = RaycastParams.new()
ray.FilterType = Enum.RaycastFilterType.Include
ray.RespectCanCollide = true
local box = OverlapParams.new()
box.FilterType = Enum.RaycastFilterType.Include
box.RespectCanCollide = true

return function(rooms: Instance, origin: Vector3, graybox: { Instance }?): CFrame?
	local world = table.clone(graybox or {})
	table.insert(world, rooms)
	ray.FilterDescendantsInstances = world
	local hit = workspace:Raycast(origin, Vector3.new(0, -Vault.Drop.RayLength, 0), ray)
	if not hit or hit.Normal.Y < Vault.Drop.MinNormalY then
		return nil
	end
	if hit.Instance:IsDescendantOf(rooms) then
		local shell = hit.Instance:FindFirstAncestor("Shell")
		if not shell or not shell:IsDescendantOf(rooms) then
			return nil
		end
	elseif not FLOORS[hit.Instance.Name] then
		return nil
	end
	box.FilterDescendantsInstances = world
	local space = CFrame.new(hit.Position + Vector3.new(0, Vault.Drop.Clearance.Y / 2 + 0.05, 0))
	if #workspace:GetPartBoundsInBox(space, Vault.Drop.Clearance, box) > 0 then
		return nil
	end
	return CFrame.new(hit.Position)
end
