--!strict
-- Whether a point lies inside a part's box (zones, the lift car). Rotation counts.
return function(volume: BasePart, position: Vector3): boolean
	local offset = volume.CFrame:PointToObjectSpace(position)
	local half = volume.Size / 2
	return math.abs(offset.X) <= half.X and math.abs(offset.Y) <= half.Y and math.abs(offset.Z) <= half.Z
end
