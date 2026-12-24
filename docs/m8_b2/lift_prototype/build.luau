-- B2.0 throwaway prototype: paired lift car. Only in UNSEALED_M8_WORKING_B20PROTO.
assert(game.Name:find("B20PROTO"), "prototype copy only: " .. game.Name)
return function()
local old = workspace:FindFirstChild("M8ChapterProto")
if old then old:Destroy() end
local root = Instance.new("Folder"); root.Name = "M8ChapterProto"
local room = workspace.Facility.Rooms.FreightElevator
local OFF = Vector3.new(0, 64, 0)
local function part(parent, name, cx, cy, cz, sx, sy, sz, color, tr, collide)
	local p = Instance.new("Part")
	p.Name, p.Anchored, p.Size, p.CFrame = name, true, Vector3.new(sx, sy, sz), CFrame.new(cx, cy, cz)
	p.Color, p.Transparency, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = Color3.fromHex(color), tr, collide, collide, false, false
	p.Material = Enum.Material.Metal
	p.Parent = parent
	return p
end
-- parts both cars share: y is the floor height. Group attribute says when a part shows.
local function car(name, y)
	local f = Instance.new("Folder"); f.Name = name; f.Parent = root
	local c = Instance.new("Folder"); c.Name = "Sides"; c.Parent = f
	part(c, "West", -9.6, y + 8, 12, 0.8, 16, 20, "ff00ff", 1, true)
	part(c, "East", 9.6, y + 8, 12, 0.8, 16, 20, "ff00ff", 1, true)
	part(c, "SouthEast", 4.8, y + 8, 21.6, 9.6, 16, 0.8, "ff00ff", 1, true)
	part(c, "NorthWest", -7.95, y + 8, 2.4, 3.3, 16, 0.8, "ff00ff", 1, true)
	part(c, "NorthEast", 7.95, y + 8, 2.4, 3.3, 16, 0.8, "ff00ff", 1, true)
	local g = Instance.new("Folder"); g.Name = "Gates"; g.Parent = f
	part(g, "NorthGate", 0, y + 5.75, 2.4, 11.8, 11.5, 0.3, "4a4f52", 0.25, true)
	part(g, "SouthGate", -4.8, y + 8, 21.6, 9.6, 16, 0.8, "4a4f52", 1, true)
	local s = Instance.new("Folder"); s.Name = "Shroud"; s.Parent = f
	part(s, "W", -10.4, y + 8, 12, 0.2, 16, 21, "0b0c0d", 0, false)
	part(s, "E", 10.4, y + 8, 12, 0.2, 16, 21, "0b0c0d", 0, false)
	part(s, "S", 0, y + 8, 22.3, 21, 16, 0.2, "0b0c0d", 0, false)
	part(s, "N", 0, y + 8, 1.5, 21, 16, 0.1, "0b0c0d", 0, false)
	part(s, "Top", 0, y + 15.95, 12, 21, 0.1, 21, "0b0c0d", 0, false)
	return f
end
car("Lower", -100)
local up = car("Upper", -36)
part(up, "Floor", 0, -36.5, 12, 20, 1, 20, "3d4144", 0, true)
-- visual copy of the accepted car, exactly OFF higher
local v = Instance.new("Folder"); v.Name = "Visual"; v.Parent = up
local function copy(x, size, pos)
	local wasArch = x.Archivable; x.Archivable = true
	local n = x:Clone(); x.Archivable = wasArch
	for _, d in n:GetDescendants() do if d:IsA("ProximityPrompt") then d:Destroy() end end
	n.CFrame = (pos and (x.CFrame - x.Position + pos) or x.CFrame) + OFF
	if size then n.Size = size end
	n.CanCollide, n.CanQuery, n.CanTouch = false, false, false
	n.Parent = v
	return n
end
for _, x in room.Art076["3_Car"]:GetChildren() do
	if x.Name ~= "Crosshead" then
		local n = copy(x)
		if x.Name == "MeshPanel" and x.Position.Z > 21 and x.Position.X < 0 then n.Name = "SouthGatePanel" end
	end
end
for _, x in room.Art076["4_Control"]:GetChildren() do copy(x) end
copy(room.Props.LiftLever)
for _, x in room.Props.Cage:GetChildren() do
	if x.Name == "KickSouth" or x.Name == "RailSouth" then
		copy(x, Vector3.new(9.6, x.Size.Y, x.Size.Z), Vector3.new(4.8, x.Position.Y, x.Position.Z))
		copy(x, Vector3.new(9.6, x.Size.Y, x.Size.Z), Vector3.new(-4.8, x.Position.Y, x.Position.Z)).Name = "SouthGatePanel"
	elseif x.Name ~= "Chain" and x.Transparency < 1 then
		copy(x)
	end
end
for _, x in room.Art076["6_Landing"]:GetChildren() do
	if (x.Name == "LampRod" or x.Name == "CageLamp_PassageLamp_Housing") and x.Position.Z > 10 then copy(x) end
end
for _, x in room.Lights.Art076:GetChildren() do if x:IsA("BasePart") and x.Position.Z > 10 then copy(x) end end
for _, x in room.Lights.CageLamp:GetDescendants() do if x:IsA("BasePart") and x:FindFirstChildWhichIsA("Light", true) then copy(x) end end
copy(room.Art076["2_Shaft"].PitCover, Vector3.new(20, 0.03, 20), Vector3.new(0, -99.99, 12))
-- marker for the test: which parts belong to the upper car, with their resting look
for _, x in up:GetDescendants() do
	if x:IsA("BasePart") then x:SetAttribute("T", x.Transparency); x:SetAttribute("C", x.CanCollide) end
end
for _, x in root.Lower:GetDescendants() do
	if x:IsA("BasePart") then x:SetAttribute("T", x.Transparency); x:SetAttribute("C", x.CanCollide) end
end
root.Parent = workspace
-- TEST ladder and catch blocks out of the way (this copy only)
local bo, gone = workspace.M8Blockout, 0
for _, x in bo:GetDescendants() do
	if x.Name == "TestCatch" or x.Name:match("^TestLadder") then x.Parent = nil; gone += 1 end
end
local n, lights = 0, 0
for _, x in root:GetDescendants() do if x:IsA("BasePart") then n += 1 elseif x:IsA("Light") then lights += 1 end end
return ("parts %d lights %d removed %d"):format(n, lights, gone)
end
