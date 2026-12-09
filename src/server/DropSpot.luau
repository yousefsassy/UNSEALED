--!strict
-- Where a dropped artifact can rest and be recovered (VaultService; spec: tests/DropSpot.spec): a facility floor
-- (Shell part, facing up) below origin with a clear standing box above it. nil when there is none.
-- Only geometry under `rooms` counts: bodies (players, the Listener) move away again.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Vault = require(ReplicatedStorage.Shared.Config.Vault)

local ray = RaycastParams.new()
ray.FilterType = Enum.RaycastFilterType.Include
ray.RespectCanCollide = true
local box = OverlapParams.new()
box.FilterType = Enum.RaycastFilterType.Include
box.RespectCanCollide = true

return function(rooms: Instance, origin: Vector3): CFrame?
	ray.FilterDescendantsInstances = { rooms }
	local hit = workspace:Raycast(origin, Vector3.new(0, -Vault.Drop.RayLength, 0), ray)
	if not hit or hit.Normal.Y < Vault.Drop.MinNormalY then
		return nil
	end
	local shell = hit.Instance:FindFirstAncestor("Shell")
	if not shell or not shell:IsDescendantOf(rooms) then
		return nil
	end
	box.FilterDescendantsInstances = { rooms }
	local space = CFrame.new(hit.Position + Vector3.new(0, Vault.Drop.Clearance.Y / 2 + 0.05, 0))
	if #workspace:GetPartBoundsInBox(space, Vault.Drop.Clearance, box) > 0 then
		return nil
	end
	return CFrame.new(hit.Position)
end
