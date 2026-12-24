--!strict
-- Above or below ground, from a position and never as a value for the whole team: players can be on both levels at once
-- (the maintenance stair in Venting). Noise, the objective line and the way up all ask here.
local Chapter = require(script.Parent.Config.Chapter)

local Zones = {}

function Zones.Underground(position: Vector3): boolean
	return position.Y <= Chapter.SurfaceY
end

return Zones
