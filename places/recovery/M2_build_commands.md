# M2 build command log (Edit mode)

Every `execute_luau` call made in **Edit mode** during the M2 session, in order, copied verbatim from the session transcript.
Playtest (Server/Client) calls are left out: they don't persist. Some entries are read-only inspections or scans.

**Use `M2_Facility_Rebuild.luau` to recover the facility.** It is a snapshot of the final state. This log is the history:
replaying it from `UNSEALED_M2_BEFORE.rbxl` in order should give the same result, but entry 5 raised an error *after* its
build finished (an undo-recording wrapper, `FinishRecording(nil)`), so check the result before going on.

## 1

```lua
-- READ-ONLY inspection
local L = game:GetService("Lighting")
local out = {}
local function p(s) table.insert(out, s) end
local function try(o, prop) local ok, v = pcall(function() return o[prop] end) return ok and tostring(v) or "n/a" end
p("Lighting: Technology="..try(L,"Technology").." LightingStyle="..try(L,"LightingStyle").." PrioritizeLightingQuality="..try(L,"PrioritizeLightingQuality"))
for _, k in {"Brightness","ClockTime","Ambient","OutdoorAmbient","EnvironmentDiffuseScale","EnvironmentSpecularScale","ExposureCompensation","GlobalShadows","ShadowSoftness","FogEnd"} do p("  "..k.."="..try(L,k)) end
for _, c in L:GetChildren() do p("  child "..c.ClassName.." "..c.Name) end
local W = workspace
for _, k in {"StreamingEnabled","StreamingMinRadius","StreamingTargetRadius","StreamOutBehavior","ModelStreamingMode","Gravity","SignalBehavior"} do p("Workspace."..k.."="..try(W,k)) end
for _, c in W:GetChildren() do
  local n = 0; for _, d in c:GetDescendants() do if d:IsA("BasePart") then n += 1 end end
  p("WS child "..c.ClassName.." "..c.Name.." parts="..n)
end
local SP = game:GetService("StarterPlayer")
p("StarterPlayer CameraMode="..try(SP,"CameraMode").." CharacterWalkSpeed="..try(SP,"CharacterWalkSpeed").." AvatarRig? (Game settings) JumpHeight="..try(SP,"CharacterJumpHeight").." UseJumpPower="..try(SP,"CharacterUseJumpPower"))
local SS = game:GetService("ServerStorage")
for _, c in SS:GetChildren() do p("ServerStorage "..c.ClassName.." "..c.Name) end
local MS = game:GetService("MaterialService")
p("MaterialService variants="..#MS:GetChildren())
local A = W:FindFirstChild("M1TestArea")
if A then for _, c in A:GetChildren() do p("  M1TestArea."..c.Name.." "..c.ClassName.." pos="..(c:IsA("BasePart") and tostring(c.Position) or (c:IsA("Model") and tostring(c:GetPivot().Position) or ""))) end end
local sl = W:FindFirstChildOfClass("SpawnLocation"); if sl then p("Spawn at "..tostring(sl.Position).." size "..tostring(sl.Size)) end
return table.concat(out, "\n")
```

Result: `Lighting: Technology=n/a LightingStyle=Enum.LightingStyle.Soft PrioritizeLightingQuality=true /   Brightness=3 /   ClockTime=14.5 /   Ambient=0.27451, 0.27451, 0.27451 /   OutdoorAmbient=0.27451, 0.27451, 0.27451 /   EnvironmentDiffuseScale=1 /   EnvironmentSpecularScale=1 /   ExposureCompensation=0 /   GlobalShadows=true /   ShadowSoftness=0.20000000298023224 /   FogEnd=100000 /   child Sky Sky /   child SunRaysEffect SunRays /   child Atmosphere Atmosphere /   child BloomEffect Bloom /   child DepthOfFieldEffect DepthOfField / Workspace.StreamingEnabled=true / Workspace.StreamingMinRadius=64 / Workspace.StreamingTargetRadius=1 …`

## 2

```lua
-- READ-ONLY
local out = {}
local b = workspace.Baseplate
table.insert(out, "Baseplate "..tostring(b.Position).." "..tostring(b.Size))
for _, d in workspace.M1TestArea:GetDescendants() do
  local s = d.ClassName.." "..d:GetFullName()
  if d:IsA("BasePart") then s ..= " size="..tostring(d.Size).." mat="..d.Material.Name end
  if d:IsA("Light") then s ..= " bright="..d.Brightness.." range="..d.Range end
  table.insert(out, s)
end
local A = game:GetService("Lighting").Atmosphere
table.insert(out, ("Atmosphere density=%s offset=%s haze=%s glare=%s color=%s decay=%s"):format(A.Density, A.Offset, A.Haze, A.Glare, tostring(A.Color), tostring(A.Decay)))
local okR, r = pcall(function() return game:GetService("StarterPlayer").GameSettingsAvatar end)
table.insert(out, "FallenPartsDestroyHeight="..workspace.FallenPartsDestroyHeight)
return table.concat(out, "\n")
```

Result: `Baseplate 0, -8, 0 2048, 16, 2048 / Folder Workspace.M1TestArea.MovementLane / Part Workspace.M1TestArea.MovementLane.Lane size=10, 0.20000000298023224, 80 mat=Concrete / Part Workspace.M1TestArea.MovementLane.Marker0 size=10, 0.2199999988079071, 0.30000001192092896 mat=SmoothPlastic / Part Workspace.M1TestArea.MovementLane.Marker10 size=10, 0.2199999988079071, 0.30000001192092896 mat=SmoothPlastic / Part Workspace.M1TestArea.MovementLane.Marker20 size=10, 0.2199999988079071, 0.30000001192092896 mat=SmoothPlastic / Part Workspace.M1TestArea.MovementLane.Marker30 size=10, 0.2199999988079071, 0.300000011920 …`

## 3

```lua
-- READ-ONLY: full snapshot of Lighting and its effects for rollback
local L = game:GetService("Lighting")
local out = {"placeId="..game.PlaceId}
local function dump(o, props)
  local parts = {}
  for _, k in props do
    local ok, v = pcall(function() return o[k] end)
    if ok then table.insert(parts, k.."="..tostring(v)) end
  end
  table.insert(out, o:GetFullName().." ("..o.ClassName.."): "..table.concat(parts, "; "))
end
dump(L, {"LightingStyle","PrioritizeLightingQuality","Ambient","Brightness","ColorShift_Bottom","ColorShift_Top","EnvironmentDiffuseScale","EnvironmentSpecularScale","GlobalShadows","OutdoorAmbient","ShadowSoftness","ClockTime","GeographicLatitude","ExposureCompensation","FogColor","FogEnd","FogStart"})
for _, c in L:GetChildren() do
  if c:IsA("Atmosphere") then dump(c, {"Density","Offset","Color","Decay","Glare","Haze"})
  elseif c:IsA("BloomEffect") then dump(c, {"Enabled","Intensity","Size","Threshold"})
  elseif c:IsA("SunRaysEffect") then dump(c, {"Enabled","Intensity","Spread"})
  elseif c:IsA("DepthOfFieldEffect") then dump(c, {"Enabled","FarIntensity","FocusDistance","InFocusRadius","NearIntensity"})
  elseif c:IsA("Sky") then dump(c, {"CelestialBodiesShown","StarCount","SunAngularSize","MoonAngularSize","SkyboxBk"})
  else dump(c, {"Name"}) end
end
local sl = workspace.SpawnLocation
dump(sl, {"Position","Size","Orientation","Anchored","CanCollide","Neutral","Duration","Material","Color","Transparency"})
for _, c in sl:GetChildren() do table.insert(out, "  SpawnLocation child "..c.ClassName.." "..c.Name) end
local t = workspace.M1TestArea.DarkRoom.Terminal
table.insert(out, "Terminal pivot "..tostring(t:GetPivot()).." attrs DisplayName="..tostring(t:GetAttribute("DisplayName")).." tags="..table.concat(game:GetService("CollectionService"):GetTags(t), ","))
local pp = t:FindFirstChildWhichIsA("ProximityPrompt", true)
dump(pp, {"ActionText","ObjectText","KeyboardKeyCode","HoldDuration","MaxActivationDistance","RequiresLineOfSight","Style"})
return table.concat(out, "\n")
```

Result: `placeId=123215732655467 / Lighting (Lighting): LightingStyle=Enum.LightingStyle.Soft; PrioritizeLightingQuality=true; Ambient=0.27451, 0.27451, 0.27451; Brightness=3; ColorShift_Bottom=0, 0, 0; ColorShift_Top=0, 0, 0; EnvironmentDiffuseScale=1; EnvironmentSpecularScale=1; GlobalShadows=true; OutdoorAmbient=0.27451, 0.27451, 0.27451; ShadowSoftness=0.20000000298023224; ClockTime=14.5; GeographicLatitude=0; ExposureCompensation=0; FogColor=0.752941, 0.752941, 0.752941; FogEnd=100000; FogStart=0 / Lighting.Sky (Sky): CelestialBodiesShown=true; StarCount=3000; SunAngularSize=11; MoonAngularSize=11; Sk …`

## 4

```lua
-- Unparented probe, destroyed: checks engine clamps for Range/Angle/Brightness
local s = Instance.new("SpotLight"); s.Range = 200; s.Angle = 200; s.Brightness = 200
local p = Instance.new("PointLight"); p.Range = 200
local r = ("SpotLight Range->%s Angle->%s Brightness->%s | PointLight Range->%s"):format(s.Range, s.Angle, s.Brightness, p.Range)
s:Destroy(); p:Destroy()
return r
```

Result: `SpotLight Range->120 Angle->180 Brightness->200 | PointLight Range->120`

## 5  (returned an error)

```lua
local CHS = game:GetService("ChangeHistoryService")
local rec = CHS:TryBeginRecording("M2 A1: Facility shells (elevator, corridor, junction)")
local F = -100
local WALL, FLOOR, CEIL, PLATE = Color3.fromRGB(43,50,56), Color3.fromRGB(36,40,44), Color3.fromRGB(30,34,38), Color3.fromRGB(58,60,62)
local M = Enum.Material
local function box(parent, name, x0,x1,y0,y1,z0,z1, mat, col)
  local p = Instance.new("Part")
  p.Name = name; p.Anchored = true
  p.Size = Vector3.new(x1-x0, y1-y0, z1-z0)
  p.CFrame = CFrame.new((x0+x1)/2, F+(y0+y1)/2, (z0+z1)/2)
  p.Material = mat or M.Concrete; p.Color = col or WALL
  p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
  p.Parent = parent
  return p
end
-- wall along X (spans x0..x1, thickness z0..z1) with openings {a,b,top}
local function wallX(parent, name, x0,x1,z0,z1,h, opens)
  local cur, i = x0, 0
  table.sort(opens, function(a,b) return a[1] < b[1] end)
  for _, o in opens do
    if o[1] > cur then i += 1; box(parent, name.."_"..i, cur,o[1],0,h,z0,z1) end
    box(parent, name.."_Lintel"..i, o[1],o[2],o[3],h,z0,z1)
    cur = o[2]
  end
  if cur < x1 then i += 1; box(parent, name.."_"..(i), cur,x1,0,h,z0,z1) end
end
local function wallZ(parent, name, x0,x1,z0,z1,h, opens)
  local cur, i = z0, 0
  table.sort(opens, function(a,b) return a[1] < b[1] end)
  for _, o in opens do
    if o[1] > cur then i += 1; box(parent, name.."_"..i, x0,x1,0,h,cur,o[1]) end
    box(parent, name.."_Lintel"..i, x0,x1,o[3],h,o[1],o[2])
    cur = o[2]
  end
  if cur < z1 then i += 1; box(parent, name.."_"..i, x0,x1,0,h,cur,z1) end
end
local function room(rooms, name)
  local m = Instance.new("Model"); m.Name = name
  for _, f in {"Shell","Props","Lights"} do local d = Instance.new("Folder"); d.Name = f; d.Parent = m end
  m.Parent = rooms
  return m, m.Shell
end
local function bounds(m, x0,x1,y0,y1,z0,z1, doors)
  local b = box(m, "Bounds", x0,x1,y0,y1,z0,z1)
  b.Transparency = 1; b.CanCollide = false; b.CanQuery = false; b.CanTouch = false; b.CastShadow = false
  m.PrimaryPart = b
  for dname, d in doors do
    local a = Instance.new("Attachment"); a.Name = "Door_"..dname
    local pos = Vector3.new(d[1], F + d[2], d[3])
    a.Parent = b
    a.WorldCFrame = CFrame.lookAt(pos, pos + d[4])
  end
end

assert(not workspace:FindFirstChild("Facility"), "Facility already exists")
local facility = Instance.new("Folder"); facility.Name = "Facility"
local rooms = Instance.new("Folder"); rooms.Name = "Rooms"; rooms.Parent = facility
local markers = Instance.new("Folder"); markers.Name = "Markers"; markers.Parent = facility

-- FreightElevator: landing X-12..12 Z-14..0 (ceil 14), shaft X-12..12 Z0..24 open to Y60
local fe, s = room(rooms, "FreightElevator")
box(s, "LandingFloor", -14,14,-2,0,-16,0, M.Slate, FLOOR)
box(s, "ShaftFloor", -14,14,-2,0,0,26, M.DiamondPlate, PLATE)
box(s, "WallWestLanding", -14,-12,0,14,-14,0); box(s, "WallEastLanding", 12,14,0,14,-14,0)
box(s, "WallWestShaft", -14,-12,0,60,-2,24); box(s, "WallEastShaft", 12,14,0,60,-2,24)
box(s, "WallSouthShaft", -14,14,0,60,24,26)
wallX(s, "WallNorth", -14,14,-16,-14,14, {{-5,5,10}})
box(s, "LandingCeiling", -14,14,14,16,-16,0, M.Concrete, CEIL)
box(s, "ShaftHeader", -14,14,16,60,-2,0)
box(s, "ShaftCap", -14,14,60,62,-2,26, M.Concrete, CEIL)
bounds(fe, -12,12,0,14,-14,24, { Corridor = {0,5,-15,Vector3.new(0,0,-1)} })

-- MainCorridor: corridor X-6..6 Z-68..-16 (ceil 12); junction X-14..14 Z-98..-70 (ceil 16); recess X16..22 Z-87..-81 (ceil 10)
local mc, s2 = room(rooms, "MainCorridor")
box(s2, "CorridorFloor", -8,8,-2,0,-68,-16, M.Slate, FLOOR)
box(s2, "CorridorWallWest", -8,-6,0,12,-68,-16); box(s2, "CorridorWallEast", 6,8,0,12,-68,-16)
box(s2, "CorridorCeiling", -8,8,12,14,-68,-16, M.Concrete, CEIL)
box(s2, "JunctionFloor", -16,16,-2,0,-100,-68, M.Slate, FLOOR)
wallX(s2, "JunctionWallSouth", -16,16,-70,-68,16, {{-6,6,12}})
wallX(s2, "JunctionWallNorth", -16,16,-100,-98,16, {{-5,5,10}})
wallZ(s2, "JunctionWallWest", -16,-14,-98,-70,16, {{-89,-79,10}})
wallZ(s2, "JunctionWallEast", 14,16,-98,-70,16, {{-87,-81,10}})
box(s2, "JunctionCeiling", -16,16,16,18,-100,-68, M.Concrete, CEIL)
box(s2, "RecessFloor", 16,24,-2,0,-89,-79, M.Slate, FLOOR)
box(s2, "RecessWallNorth", 16,24,0,10,-89,-87); box(s2, "RecessWallSouth", 16,24,0,10,-81,-79)
box(s2, "RecessWallEast", 22,24,0,10,-87,-81)
box(s2, "RecessCeiling", 16,24,10,12,-89,-79, M.Concrete, CEIL)
bounds(mc, -14,14,0,16,-98,-16, {
  Elevator = {0,5,-15,Vector3.new(0,0,1)},
  PowerRoom = {-15,5,-84,Vector3.new(-1,0,0)},
  Antechamber = {0,5,-99,Vector3.new(0,0,-1)},
  Recess = {15,5,-84,Vector3.new(1,0,0)},
})
facility.Parent = workspace
CHS:FinishRecording(rec, Enum.FinishRecordingOperation.Commit)
local n = 0; for _, d in facility:GetDescendants() do if d:IsA("BasePart") then n += 1 end end
return "parts="..n
```

Result: `sabuiltin_Assistant.rbxm.Assistant.Packages._Index.AssistantUI.AssistantUI.Tools.ExecuteLuauTool:101: sabuiltin_Assistant.rbxm.Assistant.Packages._Index.AssistantUI.AssistantUI.Util.CommandExecution:54: Argument 1 missing or nil`

## 6

```lua
local f = workspace:FindFirstChild("Facility")
local CHS = game:GetService("ChangeHistoryService")
local ok, id = pcall(function() return CHS:TryBeginRecording("probe") end)
local r = "facility="..tostring(f ~= nil).." tryBegin ok="..tostring(ok).." id="..tostring(id)
if ok and id then CHS:FinishRecording(id, Enum.FinishRecordingOperation.Cancel) end
return r
```

Result: `facility=true tryBegin ok=true id=nil`

## 7

```lua
local out = {}
for _, r in workspace.Facility.Rooms:GetChildren() do
  local n = 0; for _, d in r:GetDescendants() do if d:IsA("BasePart") then n += 1 end end
  local doors = {}; for _, a in r.Bounds:GetChildren() do table.insert(doors, a.Name) end
  table.insert(out, r.Name.." parts="..n.." primary="..tostring(r.PrimaryPart).." doors="..table.concat(doors, ","))
end
return table.concat(out, "\n")
```

Result: `FreightElevator parts=14 primary=Bounds doors=Door_Corridor / MainCorridor parts=24 primary=Bounds doors=Door_Recess,Door_Elevator,Door_PowerRoom,Door_Antechamber`

## 8

```lua
local F = -100
local WALL, FLOOR, CEIL = Color3.fromRGB(43,50,56), Color3.fromRGB(36,40,44), Color3.fromRGB(30,34,38)
local M = Enum.Material
local function box(parent, name, x0,x1,y0,y1,z0,z1, mat, col)
  local p = Instance.new("Part")
  p.Name = name; p.Anchored = true
  p.Size = Vector3.new(x1-x0, y1-y0, z1-z0)
  p.CFrame = CFrame.new((x0+x1)/2, F+(y0+y1)/2, (z0+z1)/2)
  p.Material = mat or M.Concrete; p.Color = col or WALL
  p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
  p.Parent = parent
  return p
end
local function wallX(parent, name, x0,x1,z0,z1,h, opens)
  local cur, i = x0, 0
  for _, o in opens do
    if o[1] > cur then i += 1; box(parent, name.."_"..i, cur,o[1],0,h,z0,z1) end
    box(parent, name.."_Lintel"..i, o[1],o[2],o[3],h,z0,z1); cur = o[2]
  end
  if cur < x1 then i += 1; box(parent, name.."_"..i, cur,x1,0,h,z0,z1) end
end
local function wallZ(parent, name, x0,x1,z0,z1,h, opens)
  local cur, i = z0, 0
  for _, o in opens do
    if o[1] > cur then i += 1; box(parent, name.."_"..i, x0,x1,0,h,cur,o[1]) end
    box(parent, name.."_Lintel"..i, x0,x1,o[3],h,o[1],o[2]); cur = o[2]
  end
  if cur < z1 then i += 1; box(parent, name.."_"..i, x0,x1,0,h,cur,z1) end
end
local function room(rooms, name)
  local m = Instance.new("Model"); m.Name = name
  for _, f in {"Shell","Props","Lights"} do local d = Instance.new("Folder"); d.Name = f; d.Parent = m end
  return m, m.Shell
end
local function bounds(m, x0,x1,y0,y1,z0,z1, doors)
  local b = box(m, "Bounds", x0,x1,y0,y1,z0,z1)
  b.Transparency = 1; b.CanCollide = false; b.CanQuery = false; b.CanTouch = false; b.CastShadow = false
  m.PrimaryPart = b
  for dname, d in doors do
    local a = Instance.new("Attachment"); a.Name = "Door_"..dname
    local pos = Vector3.new(d[1], F + d[2], d[3]); a.Parent = b
    a.WorldCFrame = CFrame.lookAt(pos, pos + d[4])
  end
end
local rooms = workspace.Facility.Rooms
assert(not rooms:FindFirstChild("PowerRoom"), "already built")

-- PowerRoom: passage X-38..-16 Z-89..-79 (ceil 12); room X-70..-40 Z-106..-76 (ceil 16)
local pr, s = room(rooms, "PowerRoom")
box(s, "PassageFloor", -38,-16,-2,0,-91,-77, M.Slate, FLOOR)
box(s, "PassageWallNorth", -38,-16,0,12,-91,-89); box(s, "PassageWallSouth", -38,-16,0,12,-79,-77)
box(s, "PassageCeiling", -38,-16,12,14,-91,-77, M.Concrete, CEIL)
box(s, "RoomFloor", -72,-38,-2,0,-108,-74, M.Slate, FLOOR)
wallZ(s, "WallEast", -40,-38,-106,-76,16, {{-89,-79,10}})
box(s, "WallWest", -72,-70,0,16,-106,-76)
wallX(s, "WallNorth", -72,-38,-108,-106,16, {{-61,-53,10}})
box(s, "WallSouth", -72,-38,0,16,-76,-74)
box(s, "RoomCeiling", -72,-38,16,18,-108,-74, M.Concrete, CEIL)
bounds(pr, -70,-40,0,16,-106,-76, {
  Junction = {-15,5,-84,Vector3.new(1,0,0)},
  ServiceTunnel = {-57,5,-107,Vector3.new(0,0,-1)},
})
pr.Parent = rooms

-- ServiceTunnel: leg A X-61..-53 Z-138..-108; leg B X-61..-20 Z-146..-138; ceiling 11
local st, s3 = room(rooms, "ServiceTunnel")
box(s3, "FloorA", -63,-51,-2,0,-148,-108, M.Slate, FLOOR)
box(s3, "FloorB", -51,-20,-2,0,-148,-136, M.Slate, FLOOR)
box(s3, "WallWest", -63,-61,0,11,-146,-108)
box(s3, "WallEastA", -53,-51,0,11,-136,-108)
box(s3, "WallNorthB", -63,-20,0,11,-148,-146)
box(s3, "WallSouthB", -53,-20,0,11,-138,-136)
box(s3, "CeilingA", -63,-51,11,13,-136,-108, M.Concrete, CEIL)
box(s3, "CeilingB", -63,-20,11,13,-148,-136, M.Concrete, CEIL)
bounds(st, -61,-20,0,11,-146,-108, {
  PowerRoom = {-57,5,-107,Vector3.new(0,0,1)},
  Antechamber = {-19,5,-142,Vector3.new(1,0,0)},
})
st.Parent = rooms

-- SecurityAntechamber: checkpoint X-5..5 Z-120..-100 (ceil 12); room X-18..18 Z-150..-122 (ceil 14)
local sa, s4 = room(rooms, "SecurityAntechamber")
box(s4, "CheckpointFloor", -7,7,-2,0,-120,-100, M.Slate, FLOOR)
box(s4, "CheckpointWallWest", -7,-5,0,12,-120,-100); box(s4, "CheckpointWallEast", 5,7,0,12,-120,-100)
box(s4, "CheckpointCeiling", -7,7,12,14,-120,-100, M.Concrete, CEIL)
box(s4, "RoomFloor", -20,20,-2,0,-150,-120, M.Slate, FLOOR)
wallX(s4, "WallSouth", -20,20,-122,-120,14, {{-5,5,10}})
wallZ(s4, "WallWest", -20,-18,-150,-122,14, {{-146,-138,10}})
box(s4, "WallEast", 18,20,0,14,-150,-122)
box(s4, "RoomCeiling", -20,20,14,16,-150,-120, M.Concrete, CEIL)
bounds(sa, -18,18,0,14,-150,-100, {
  Junction = {0,5,-99,Vector3.new(0,0,1)},
  ServiceTunnel = {-19,5,-142,Vector3.new(-1,0,0)},
  VaultChamber = {0,6,-151,Vector3.new(0,0,-1)},
})
sa.Parent = rooms

-- VaultChamber: X-20..20 Z-198..-152 (ceil 24); cell X-8..8 Z-214..-200 (ceil 16); door hole X-5..5 h12
local vc, s5 = room(rooms, "VaultChamber")
box(s5, "Floor", -22,22,-2,0,-200,-150, M.Slate, FLOOR)
wallX(s5, "WallSouth", -22,22,-152,-150,24, {{-6,6,12}})
box(s5, "WallWest", -22,-20,0,24,-198,-152); box(s5, "WallEast", 20,22,0,24,-198,-152)
wallX(s5, "WallNorth", -22,22,-200,-198,24, {{-5,5,12}})
box(s5, "Ceiling", -22,22,24,26,-200,-150, M.Concrete, CEIL)
box(s5, "CellFloor", -10,10,-2,0,-216,-200, M.Slate, FLOOR)
box(s5, "CellWallWest", -10,-8,0,16,-214,-200); box(s5, "CellWallEast", 8,10,0,16,-214,-200)
box(s5, "CellWallNorth", -10,10,0,16,-216,-214)
box(s5, "CellCeiling", -10,10,16,18,-216,-200, M.Concrete, CEIL)
-- Vault door stand-in (M4 replaces): collidable plug sealing the cell + disc added in pass C
local door = Instance.new("Model"); door.Name = "VaultDoor"; door.Parent = vc.Props
local plug = box(door, "Plug", -5,5,0,12,-200,-198, M.Metal, Color3.fromRGB(46,40,38))
door.PrimaryPart = plug
bounds(vc, -20,20,0,24,-198,-152, {
  Antechamber = {0,6,-151,Vector3.new(0,0,1)},
  VaultCell = {0,6,-199,Vector3.new(0,0,-1)},
})
vc.Parent = rooms

local n = 0; for _, d in workspace.Facility:GetDescendants() do if d:IsA("BasePart") then n += 1 end end
return "facility parts="..n
```

Result: `facility parts=93`

## 9

```lua
local F = -100
local fac = workspace.Facility
-- PlayerSpawn: existing SpawnLocation, flush in the cage floor, facing north (-Z), invisible pad
local sl = workspace:FindFirstChild("SpawnLocation")
assert(sl and sl:IsA("SpawnLocation"), "SpawnLocation missing")
local decal = sl:FindFirstChildOfClass("Decal"); if decal then decal:Destroy() end
sl.Name = "PlayerSpawn"
sl.Size = Vector3.new(12, 1, 12)
sl.CFrame = CFrame.new(0, F - 0.5, 12)
sl.Transparency = 1; sl.CanCollide = false; sl.CastShadow = false
sl.Parent = fac.Markers

-- Regression fixture: M1 terminal -> SecurityAntechamber, against the east wall, screen facing west
local t = workspace.M1TestArea.DarkRoom.Terminal
local body, screen = t.Body, t.Screen
local d = (screen.Position - body.Position) * Vector3.new(1, 0, 1)
local cur = math.atan2(-d.X, -d.Z)         -- yaw of the screen direction
local want = math.atan2(1, 0)               -- screen direction (-1,0,0): atan2(-(-1), -0)
local base = t:GetPivot()
local baseY = base.Position.Y - body.Size.Y/2 + (base.Position.Y - body.Position.Y) -- pivot height above the body bottom
local pivotAboveBottom = base.Position.Y - (body.Position.Y - body.Size.Y/2)
local rot = CFrame.Angles(0, want - cur, 0) * (base - base.Position)
t:PivotTo(CFrame.new(16.4, F + pivotAboveBottom, -128) * rot)
t.Name = "SecurityTerminal"
t:SetAttribute("DisplayName", "SECURITY TERMINAL S-01")
t.Parent = fac.Rooms.SecurityAntechamber.Props
local nd = (t.Screen.Position - t.Body.Position).Unit
workspace.M1TestArea:Destroy()
return ("spawn %s | terminal pivot %s body bottom Y %.2f screenDir %s"):format(tostring(sl.Position), tostring(t:GetPivot().Position), t.Body.Position.Y - t.Body.Size.Y/2, tostring(nd))
```

Result: `spawn 0, -100.5, 12 | terminal pivot 16.399999618530273, -98, -128 body bottom Y -100.00 screenDir -0.7071055173873901, 0.7071080207824707, 0`

## 10

```lua
local F = -100
local rects = {
  {"Elevator", -12,12,-14,24}, {"ElevGate", -5,5,-16,-14}, {"Corridor", -6,6,-68,-16}, {"JuncSouth", -6,6,-70,-68},
  {"Junction", -14,14,-98,-70}, {"JuncWest", -16,-14,-89,-79}, {"JuncNorth", -5,5,-100,-98}, {"JuncEast", 14,16,-87,-81},
  {"Recess", 16,22,-87,-81}, {"PowerPassage", -38,-16,-89,-79}, {"PowerEastDoor", -40,-38,-89,-79},
  {"PowerRoom", -70,-40,-106,-76}, {"PowerNorthDoor", -61,-53,-108,-106}, {"TunnelA", -61,-53,-138,-108},
  {"TunnelB", -61,-20,-146,-138}, {"AnteWestDoor", -20,-18,-146,-138}, {"Checkpoint", -5,5,-120,-100},
  {"AnteSouthDoor", -5,5,-122,-120}, {"Antechamber", -18,18,-150,-122}, {"VaultArch", -6,6,-152,-150},
  {"VaultChamber", -20,20,-198,-152}, {"VaultCell", -8,8,-214,-200},
}
local params = RaycastParams.new(); params.FilterType = Enum.RaycastFilterType.Include
params.FilterDescendantsInstances = { workspace.Facility }
local out, bad = {}, 0
for _, r in rects do
  local name, x0, x1, z0, z1 = r[1], r[2], r[3], r[4], r[5]
  local floorMiss, minHead, leaks, pts = 0, math.huge, 0, 0
  local x = x0 + 0.5
  while x <= x1 - 0.5 do
    local z = z0 + 0.5
    while z <= z1 - 0.5 do
      pts += 1
      local o = Vector3.new(x, F + 0.5, z)
      local h = workspace:Raycast(o, Vector3.new(0, -2, 0), params)
      if not h or math.abs(h.Position.Y - F) > 0.05 then floorMiss += 1 end
      local up = workspace:Raycast(o, Vector3.new(0, 80, 0), params)
      if not up then leaks += 1 else minHead = math.min(minHead, up.Position.Y - F) end
      for _, hy in {3, 8} do
        for a = 0, 15 do
          local th = a * math.pi / 8
          if not workspace:Raycast(Vector3.new(x, F + hy, z), Vector3.new(math.cos(th), 0, math.sin(th)) * 400, params) then leaks += 1 end
        end
      end
      z += 2
    end
    x += 2
  end
  if floorMiss > 0 or leaks > 0 or minHead < 10 then bad += 1 end
  table.insert(out, ("%-15s pts=%3d floorMiss=%d minHeadroom=%.1f leaks=%d"):format(name, pts, floorMiss, minHead, leaks))
end
local below = 0
for _, p in workspace.Facility:GetDescendants() do
  if p:IsA("BasePart") and p.Position.Y - p.Size.Y/2 < F - 2.05 then below += 1 end
  if p:IsA("BasePart") and not p.Anchored then table.insert(out, "UNANCHORED "..p:GetFullName()) end
end
table.insert(out, "parts below Y-102: "..below.."  rects failing: "..bad)
return table.concat(out, "\n")
```

Result: `Elevator        pts=228 floorMiss=0 minHeadroom=14.0 leaks=0 / ElevGate        pts=  5 floorMiss=0 minHeadroom=10.0 leaks=0 / Corridor        pts=156 floorMiss=0 minHeadroom=12.0 leaks=0 / JuncSouth       pts=  6 floorMiss=0 minHeadroom=12.0 leaks=0 / Junction        pts=196 floorMiss=0 minHeadroom=16.0 leaks=0 / JuncWest        pts=  5 floorMiss=0 minHeadroom=10.0 leaks=0 / JuncNorth       pts=  5 floorMiss=0 minHeadroom=10.0 leaks=0 / JuncEast        pts=  3 floorMiss=0 minHeadroom=10.0 leaks=0 / Recess          pts=  9 floorMiss=0 minHeadroom=10.0 leaks=0 / PowerPassage    pts= 55 floorMiss=0 minHeadroom=12. …`

## 11

```lua
local L = game:GetService("Lighting")
local F = -100
-- Global baseline (VISUAL_DIRECTION §3)
L.LightingStyle = Enum.LightingStyle.Realistic
L.PrioritizeLightingQuality = true
L.Brightness = 0
L.ClockTime = 0
L.Ambient = Color3.fromRGB(10, 12, 15)
L.OutdoorAmbient = Color3.fromRGB(10, 12, 15)
L.EnvironmentDiffuseScale = 0.2
L.EnvironmentSpecularScale = 0.3
L.ExposureCompensation = 0
L.SunRays.Enabled = false
local A = L.Atmosphere
A.Density = 0.35; A.Offset = 0; A.Color = Color3.fromRGB(34, 40, 48); A.Decay = Color3.fromRGB(18, 22, 28); A.Haze = 0.5; A.Glare = 0
local B = L.Bloom
B.Intensity = 0.6; B.Size = 20; B.Threshold = 1.4
local cc = L:FindFirstChild("Grade") or Instance.new("ColorCorrectionEffect")
cc.Name = "Grade"; cc.Saturation = -0.2; cc.Contrast = 0.1; cc.Brightness = 0; cc.TintColor = Color3.fromRGB(232, 240, 255); cc.Parent = L

-- Fixtures: a visible source part per light (motivated lighting)
local CYAN, AMBER, RED, HAZE, GREEN = Color3.fromRGB(127,184,217), Color3.fromRGB(232,166,74), Color3.fromRGB(224,32,28), Color3.fromRGB(194,64,30), Color3.fromRGB(91,227,107)
local HOUSING = Color3.fromRGB(38,40,42)
local rooms = workspace.Facility.Rooms
local count, shadowed = 0, 0
local function part(parent, name, size, cf, mat, col)
  local p = Instance.new("Part"); p.Name = name; p.Anchored = true; p.Size = size; p.CFrame = cf
  p.Material = mat; p.Color = col; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.CastShadow = false
  p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
  p.Parent = parent; return p
end
local function light(src, class, props)
  local l = Instance.new(class)
  for k, v in props do l[k] = v end
  l.Parent = src; count += 1; if l.Shadows then shadowed += 1 end
  return l
end
-- fixture: housing + emissive lens; lit=false makes a dead fixture (Glass lens, no light)
local function fixture(roomName, name, size, cf, col, lit, class, props)
  local folder = rooms[roomName].Lights
  local m = Instance.new("Model"); m.Name = name; m.Parent = folder
  part(m, "Housing", size + Vector3.new(0.3, 0.2, 0.3), cf * CFrame.new(0, 0.12, 0), Enum.Material.Metal, HOUSING)
  local lens = part(m, "Lens", size, cf, lit and Enum.Material.Neon or Enum.Material.Glass, lit and col or Color3.fromRGB(70,78,84))
  if lit then props.Color = col; light(lens, class, props) end
  return m
end
local function at(x, y, z) return CFrame.new(x, F + y, z) end

-- FreightElevator
fixture("FreightElevator", "WorkLamp", Vector3.new(2, 0.3, 1.2), at(0, 13.75, -6), AMBER, true, "SpotLight", {Face = Enum.NormalId.Bottom, Angle = 80, Range = 26, Brightness = 2.2, Shadows = true})
fixture("FreightElevator", "BeaconWest", Vector3.new(0.8, 0.8, 0.8), at(-11.4, 11, 1.5), RED, true, "PointLight", {Range = 10, Brightness = 0.8})
fixture("FreightElevator", "BeaconEast", Vector3.new(0.8, 0.8, 0.8), at(11.4, 11, 1.5), RED, true, "PointLight", {Range = 10, Brightness = 0.8})
fixture("FreightElevator", "ShaftLight", Vector3.new(3, 0.3, 3), at(0, 59.75, 12), CYAN, true, "SpotLight", {Face = Enum.NormalId.Bottom, Angle = 40, Range = 62, Brightness = 0.6})
-- MainCorridor: tubes every 16 (one dead), cold source at the far end, junction cage lamp, red containment cue
fixture("MainCorridor", "Tube1", Vector3.new(0.4, 0.3, 6), at(-3.5, 11.75, -22), CYAN, true, "SurfaceLight", {Face = Enum.NormalId.Bottom, Angle = 120, Range = 14, Brightness = 1.2})
fixture("MainCorridor", "Tube2Dead", Vector3.new(0.4, 0.3, 6), at(-3.5, 11.75, -38), CYAN, false)
fixture("MainCorridor", "Tube3", Vector3.new(0.4, 0.3, 6), at(-3.5, 11.75, -54), CYAN, true, "SurfaceLight", {Face = Enum.NormalId.Bottom, Angle = 120, Range = 14, Brightness = 1.2})
fixture("MainCorridor", "FarEndColdSource", Vector3.new(6, 0.4, 0.4), at(0, 12.5, -97.6), CYAN, true, "SurfaceLight", {Face = Enum.NormalId.Back, Angle = 100, Range = 22, Brightness = 1.6})
fixture("MainCorridor", "JunctionCageLamp", Vector3.new(1.2, 1.2, 1.2), at(0, 11.5, -84), AMBER, true, "PointLight", {Range = 22, Brightness = 1.6, Shadows = true})
fixture("MainCorridor", "ContainmentLamp", Vector3.new(0.7, 0.7, 0.5), at(6.6, 8, -97.55), RED, true, "PointLight", {Range = 8, Brightness = 0.6})
-- PowerRoom: amber key over the junction-box wall, passage bulkhead lamp, dead ceiling tube
local pr = fixture("PowerRoom", "TaskLamp", Vector3.new(1.6, 0.4, 1.6), CFrame.lookAt(Vector3.new(-64, F + 14, -91), Vector3.new(-70, F + 4, -91)) * CFrame.Angles(math.rad(90), 0, 0), AMBER, true, "SpotLight", {Face = Enum.NormalId.Bottom, Angle = 60, Range = 24, Brightness = 2.5, Shadows = true})
fixture("PowerRoom", "PassageLamp", Vector3.new(0.8, 0.8, 0.5), at(-27, 9, -88.6), AMBER, true, "PointLight", {Range = 12, Brightness = 0.8})
fixture("PowerRoom", "CeilingTubeDead", Vector3.new(0.4, 0.3, 8), at(-55, 15.75, -91), CYAN, false)
-- ServiceTunnel: two dim amber cage lamps, dead lamp at the bend
fixture("ServiceTunnel", "LampLegA", Vector3.new(0.8, 0.8, 0.5), at(-60.6, 8.5, -122), AMBER, true, "PointLight", {Range = 10, Brightness = 0.7})
fixture("ServiceTunnel", "LampBendDead", Vector3.new(0.8, 0.8, 0.5), at(-60.6, 8.5, -142), AMBER, false)
fixture("ServiceTunnel", "LampLegB", Vector3.new(0.8, 0.8, 0.5), at(-34, 8.5, -145.6), AMBER, true, "PointLight", {Range = 10, Brightness = 0.7})
-- SecurityAntechamber: cyan tubes, CRT glow, red emergency over the vault arch
fixture("SecurityAntechamber", "CheckpointTube", Vector3.new(0.4, 0.3, 6), at(0, 11.75, -110), CYAN, true, "SurfaceLight", {Face = Enum.NormalId.Bottom, Angle = 120, Range = 12, Brightness = 1})
fixture("SecurityAntechamber", "RoomTube", Vector3.new(6, 0.3, 0.4), at(0, 13.75, -132), CYAN, true, "SurfaceLight", {Face = Enum.NormalId.Bottom, Angle = 120, Range = 16, Brightness = 1.1})
fixture("SecurityAntechamber", "VaultArchEmergency", Vector3.new(1.2, 0.8, 0.5), at(0, 13, -149.6), RED, true, "PointLight", {Range = 18, Brightness = 1.2, Shadows = true})
local crt = part(rooms.SecurityAntechamber.Lights, "CRTGlow", Vector3.new(0.2, 0.2, 0.2), at(14.8, 5, -128), Enum.Material.SmoothPlastic, GREEN)
crt.Transparency = 1
light(crt, "PointLight", {Range = 7, Brightness = 0.6, Color = GREEN})
-- VaultChamber: low red emergency lights on the walls, vault-haze up-light at the door
fixture("VaultChamber", "EmergencyWest", Vector3.new(0.6, 1, 0.8), at(-19.55, 6, -166), RED, true, "PointLight", {Range = 18, Brightness = 1.2, Shadows = true})
fixture("VaultChamber", "EmergencyEast", Vector3.new(0.6, 1, 0.8), at(19.55, 6, -182), RED, true, "PointLight", {Range = 18, Brightness = 1.2})
fixture("VaultChamber", "DoorHazeStrip", Vector3.new(10, 0.2, 0.4), at(0, 0.1, -196.8), HAZE, true, "PointLight", {Range = 22, Brightness = 1.6, Shadows = true})
return ("lights=%d shadowed=%d"):format(count, shadowed)
```

Result: `lights=20 shadowed=6`

## 12

```lua
local F = -100
local M = Enum.Material
local RUST, STEEL, DARK, CONC2, AMBER, OLIVE, BLACK = Color3.fromRGB(78,62,50), Color3.fromRGB(70,74,78), Color3.fromRGB(32,34,36), Color3.fromRGB(52,58,64), Color3.fromRGB(196,140,60), Color3.fromRGB(60,64,52), Color3.fromRGB(20,20,22)
local CAB, RED = Color3.fromRGB(58,66,62), Color3.fromRGB(120,30,26)
local count = 0
-- p(parent,name,size,cf,mat,col,decor): decor = no collision/query/touch
local function p(parent, name, size, cf, mat, col, decor, noShadow)
  local x = Instance.new("Part"); x.Name = name; x.Anchored = true; x.Size = size; x.CFrame = cf
  x.Material = mat; x.Color = col; x.TopSurface = Enum.SurfaceType.Smooth; x.BottomSurface = Enum.SurfaceType.Smooth
  if decor then x.CanCollide = false; x.CanQuery = false; x.CanTouch = false end
  if noShadow then x.CastShadow = false end
  x.Parent = parent; count += 1; return x
end
local function cyl(parent, name, len, dia, cf, mat, col, decor) -- cf: axis along cf X
  local x = p(parent, name, Vector3.new(len, dia, dia), cf, mat, col, decor); x.Shape = Enum.PartType.Cylinder; return x
end
local function at(x, y, z) return CFrame.new(x, F + y, z) end
local ALONG_Z, UPRIGHT = CFrame.Angles(0, math.rad(90), 0), CFrame.Angles(0, 0, math.rad(90))
local function folder(parent, name) local f = Instance.new("Folder"); f.Name = name; f.Parent = parent; return f end
local function sign(part, face, text, color)
  local g = Instance.new("SurfaceGui"); g.Face = face; g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; g.PixelsPerStud = 40
  g.LightInfluence = 1; g.Parent = part
  local t = Instance.new("TextLabel"); t.Size = UDim2.fromScale(1, 1); t.BackgroundTransparency = 1; t.Text = text
  t.TextColor3 = color; t.Font = Enum.Font.SourceSansBold; t.TextScaled = true; t.Parent = g
end
local R = workspace.Facility.Rooms

-- FreightElevator: open-frame cage, chains, folded gate, hazard edge, cases, sign
local fe = R.FreightElevator.Props
local cage = folder(fe, "Cage")
for _, c in {{-9.6, 2.4}, {9.6, 2.4}, {-9.6, 21.6}, {9.6, 21.6}, {-6.3, 2.4}, {6.3, 2.4}, {-9.6, 12}, {9.6, 12}, {0, 21.6}} do
  p(cage, "Post", Vector3.new(0.8, 16, 0.8), at(c[1], 8, c[2]), M.CorrodedMetal, RUST)
end
-- side walls: kick plate + rails (collidable: the cage is a wall)
for _, s in {{"West", -9.6, 12, 0.3, 19.2}, {"East", 9.6, 12, 0.3, 19.2}} do
  p(cage, "Kick"..s[1], Vector3.new(s[4], 3.5, s[5]), at(s[2], 1.75, s[3]), M.DiamondPlate, STEEL)
  for _, y in {7, 11} do p(cage, "Rail"..s[1], Vector3.new(0.3, 0.3, 19.2), at(s[2], y, 12), M.CorrodedMetal, RUST) end
  p(cage, "Brace"..s[1], Vector3.new(0.25, 0.25, 9.5), at(s[2], 5.25, 7.2) * CFrame.Angles(math.rad(-21), 0, 0), M.CorrodedMetal, RUST, true)
  p(cage, "Brace"..s[1], Vector3.new(0.25, 0.25, 9.5), at(s[2], 5.25, 16.8) * CFrame.Angles(math.rad(21), 0, 0), M.CorrodedMetal, RUST, true)
end
p(cage, "KickSouth", Vector3.new(19.2, 3.5, 0.3), at(0, 1.75, 21.6), M.DiamondPlate, STEEL)
for _, y in {7, 11} do p(cage, "RailSouth", Vector3.new(19.2, 0.3, 0.3), at(0, y, 21.6), M.CorrodedMetal, RUST) end
for _, xs in {{-7.95, 3.3}, {7.95, 3.3}} do
  p(cage, "KickNorth", Vector3.new(xs[2], 3.5, 0.3), at(xs[1], 1.75, 2.4), M.DiamondPlate, STEEL)
  for _, y in {7, 11} do p(cage, "RailNorth", Vector3.new(xs[2], 0.3, 0.3), at(xs[1], y, 2.4), M.CorrodedMetal, RUST) end
end
-- top frame and lifting beams (overhead decor)
for _, b in {{0, 2.4, 20, 0.8}, {0, 21.6, 20, 0.8}, {0, 12, 20, 0.6}} do p(cage, "TopBeam", Vector3.new(b[3], 0.8, b[4]), at(b[1], 15.6, b[2]), M.CorrodedMetal, RUST, true) end
for _, x in {-9.6, 9.6} do p(cage, "TopBeamSide", Vector3.new(0.8, 0.8, 19.2), at(x, 15.6, 12), M.CorrodedMetal, RUST, true) end
for _, c in {{-8, 4}, {8, 4}, {-8, 20}, {8, 20}} do p(cage, "Chain", Vector3.new(0.3, 44, 0.3), at(c[1], 38, c[2]), M.CorrodedMetal, DARK, true) end
-- folded gate, stacked at the east jamb
for i = 0, 4 do p(cage, "GateFold", Vector3.new(0.2, 9.5, 0.6), at(6.9 + i * 0.35, 4.75, 2.9 + (i % 2) * 0.3), M.Metal, STEEL, true) end
-- lever box (future extraction control; prop only)
p(fe, "LiftControlBox", Vector3.new(1.2, 1.8, 0.8), at(-8.2, 4.5, 3.1), M.Metal, OLIVE)
p(fe, "LiftLever", Vector3.new(0.2, 1.2, 0.2), at(-8.2, 5.6, 2.6) * CFrame.Angles(math.rad(25), 0, 0), M.Metal, RED, true)
-- landing: hazard edge, equipment cases, sign over the corridor gate
for i = -5, 5 do p(fe, "HazardStripe", Vector3.new(1.1, 0.04, 0.8), at(i * 2.2, 0.02, -0.6), M.SmoothPlastic, (i % 2 == 0) and AMBER or BLACK, true, true) end
for _, c in {{-9.5, -11, 4, 3, 3}, {-9.5, -11, 3, 2.4, 2.6, 3}, {9.6, -10.5, 3, 4, 2.6}, {9.8, -6, 2.4, 2.4, 2.4}} do
  local y = (c[6] or 0) + c[4] / 2
  p(fe, "EquipmentCase", Vector3.new(c[3], c[4], c[5]), at(c[1], y, c[2]) * CFrame.Angles(0, math.rad((c[1] * 7) % 9 - 4), 0), M.Metal, OLIVE)
end
local signPlate = p(fe, "LiftSign", Vector3.new(7, 1.4, 0.1), at(0, 11.6, -13.95), M.SmoothPlastic, AMBER, true, true)
sign(signPlate, Enum.NormalId.Back, "FREIGHT LIFT B-2   MAX 4000 KG", BLACK)

-- MainCorridor: pilasters + ceiling beams every 8, wall pipes, cabinets
local mc = R.MainCorridor.Props
local struct = folder(mc, "Structure")
for z = -20, -64, -8 do
  p(struct, "PilasterW", Vector3.new(1, 12, 1.2), at(-5.5, 6, z), M.Concrete, CONC2)
  p(struct, "PilasterE", Vector3.new(1, 12, 1.2), at(5.5, 6, z), M.Concrete, CONC2)
  p(struct, "CeilingBeam", Vector3.new(12, 1, 1.2), at(0, 11.5, z), M.Concrete, CONC2, true)
end
local pipes = folder(mc, "Pipes")
cyl(pipes, "PipeLow", 52, 0.8, at(-4.6, 10.3, -42) * ALONG_Z, M.CorrodedMetal, RUST, true)
cyl(pipes, "PipeHigh", 52, 0.6, at(-3.7, 10.9, -42) * ALONG_Z, M.Metal, STEEL, true)
cyl(pipes, "PipeConduit", 52, 0.35, at(4.6, 11.2, -42) * ALONG_Z, M.Metal, DARK, true)
for z = -24, -56, -16 do
  p(mc, "Cabinet", Vector3.new(1, 6.5, 3.2), at(5.5, 3.25, z), M.Metal, CAB)
  p(mc, "CabinetSeam", Vector3.new(0.05, 6, 0.08), at(4.98, 3.25, z), M.Metal, DARK, true, true)
  p(mc, "CabinetLamp", Vector3.new(0.06, 0.25, 0.25), at(4.97, 5.6, z + 1.1), M.Neon, Color3.fromRGB(120, 30, 26), true, true)
end
-- Junction: two offset columns (cover, silhouettes vs the amber lamp), wayfinding stencils, north bulkhead frame,
-- open door leaf, cage-lamp drop rod, crossing pipes, recess drain grate
local jn = folder(mc, "Junction")
for _, c in {{-8, -78, "POWER  <", Enum.NormalId.Front}, {8, -91, "^  VAULT", Enum.NormalId.Back}} do
  local col = p(jn, "Column", Vector3.new(3, 16, 3), at(c[1], 8, c[2]), M.Concrete, CONC2)
  p(jn, "ColumnCollar", Vector3.new(3.4, 0.6, 3.4), at(c[1], 13, c[2]), M.Metal, STEEL)
  p(jn, "ColumnCollar", Vector3.new(3.4, 0.6, 3.4), at(c[1], 2, c[2]), M.Metal, STEEL)
  local stencil = p(jn, "Stencil", Vector3.new(2.6, 0.9, 0.05), at(c[1], 6.5, c[2] + ((c[4] == Enum.NormalId.Back) and 1.53 or -1.53)), M.SmoothPlastic, CONC2, true, true)
  stencil.Transparency = 1
  sign(stencil, c[4], c[3], Color3.fromRGB(200, 190, 170))
end
for _, x in {-5.5, 5.5} do p(jn, "BulkheadJamb", Vector3.new(1, 10.5, 0.6), at(x, 5.25, -97.7), M.Metal, RED) end
p(jn, "BulkheadHeader", Vector3.new(12, 1, 0.6), at(0, 10.5, -97.7), M.Metal, RED)
p(jn, "DoorLeafOpen", Vector3.new(0.4, 9, 5), at(-13.8, 4.5, -76.5), M.Metal, STEEL)
p(jn, "LampRod", Vector3.new(0.15, 4, 0.15), at(0, 14, -84), M.Metal, DARK, true)
cyl(jn, "CrossPipe", 30, 0.9, at(0, 14.6, -80) , M.CorrodedMetal, RUST, true)
cyl(jn, "CrossPipe", 30, 0.6, at(0, 15.2, -82) , M.Metal, STEEL, true)
p(jn, "RecessGrate", Vector3.new(5, 0.04, 5), at(19, 0.02, -84), M.DiamondPlate, DARK, true, true)
cyl(jn, "RecessPipe", 6, 1.2, at(21.2, 6, -84) * UPRIGHT, M.CorrodedMetal, RUST, true)
return "C1 parts="..count
```

Result: `C1 parts=107`

## 13

```lua
local F = -100
local M = Enum.Material
local RUST, STEEL, DARK, CONC2, AMBER, OLIVE, BLACK = Color3.fromRGB(78,62,50), Color3.fromRGB(70,74,78), Color3.fromRGB(32,34,36), Color3.fromRGB(52,58,64), Color3.fromRGB(196,140,60), Color3.fromRGB(60,64,52), Color3.fromRGB(20,20,22)
local CAB, RED, PANEL = Color3.fromRGB(58,66,62), Color3.fromRGB(120,30,26), Color3.fromRGB(64,72,66)
local count = 0
local function p(parent, name, size, cf, mat, col, decor, noShadow)
  local x = Instance.new("Part"); x.Name = name; x.Anchored = true; x.Size = size; x.CFrame = cf
  x.Material = mat; x.Color = col; x.TopSurface = Enum.SurfaceType.Smooth; x.BottomSurface = Enum.SurfaceType.Smooth
  if decor then x.CanCollide = false; x.CanQuery = false; x.CanTouch = false end
  if noShadow then x.CastShadow = false end
  x.Parent = parent; count += 1; return x
end
local function cyl(parent, name, len, dia, cf, mat, col, decor)
  local x = p(parent, name, Vector3.new(len, dia, dia), cf, mat, col, decor); x.Shape = Enum.PartType.Cylinder; return x
end
local function at(x, y, z) return CFrame.new(x, F + y, z) end
local ALONG_Z, UPRIGHT, FACE_Z = CFrame.Angles(0, math.rad(90), 0), CFrame.Angles(0, 0, math.rad(90)), CFrame.Angles(0, math.rad(90), 0)
local function folder(parent, name) local f = Instance.new("Folder"); f.Name = name; f.Parent = parent; return f end
local R = workspace.Facility.Rooms

-- fix C1 stencil: POWER arrow must face the corridor approach (+Z)
for _, s in R.MainCorridor.Props.Junction:GetChildren() do
  if s.Name == "Stencil" and s.Position.X < 0 then
    s.CFrame = at(-8, 6.5, -76.47); s.SurfaceGui.Face = Enum.NormalId.Back
  end
end

-- PowerRoom
local pr = R.PowerRoom.Props
-- junction-box wall (M3 task stand-in): panel, breaker lamp row (red = power out), ammeter, conduits
local jb = folder(pr, "JunctionBoxWall")
p(jb, "Panel", Vector3.new(1, 7, 8), at(-69.5, 4.5, -91), M.Metal, PANEL)
p(jb, "PanelHood", Vector3.new(1.6, 0.4, 8.6), at(-69.3, 8.2, -91), M.Metal, DARK)
for i = 0, 5 do
  p(jb, "BreakerLamp", Vector3.new(0.1, 0.35, 0.35), at(-68.96, 7.2, -93.5 + i), M.Neon, i < 4 and Color3.fromRGB(200, 30, 26) or Color3.fromRGB(40, 70, 44), true, true)
end
cyl(jb, "Ammeter", 0.15, 1.4, at(-68.95, 5.6, -88.4), M.SmoothPlastic, Color3.fromRGB(200, 196, 180), true)
for i = 0, 3 do p(jb, "Conduit", Vector3.new(0.35, 8, 0.35), at(-69.6, 12, -93 + i * 1.3), M.Metal, DARK, true) end
p(pr, "CableTray", Vector3.new(26, 0.3, 1.2), at(-56, 14.6, -91), M.Metal, DARK, true)
-- transformers (cover) with cooling fins
for _, t in {{-60, -80, 6, 8, 4}, {-48, -100, 4, 6, 6}} do
  p(pr, "Transformer", Vector3.new(t[3], t[4], t[5]), at(t[1], t[4] / 2, t[2]), M.CorrodedMetal, RUST)
  p(pr, "TransformerFins", Vector3.new(t[3] + 0.6, t[4] - 2, 0.3), at(t[1], t[4] / 2, t[2] + t[5] / 2 + 0.15), M.Metal, DARK, true)
  cyl(pr, "Insulator", 1.2, 0.5, at(t[1] - 1, t[4] + 0.6, t[2]) * UPRIGHT, M.SmoothPlastic, Color3.fromRGB(150, 110, 70), true)
  cyl(pr, "Insulator", 1.2, 0.5, at(t[1] + 1, t[4] + 0.6, t[2]) * UPRIGHT, M.SmoothPlastic, Color3.fromRGB(150, 110, 70), true)
end
-- switchgear row on the south wall (clear of the east doorway)
for _, x in {-66, -62.6, -52, -48.6} do
  p(pr, "Switchgear", Vector3.new(3.2, 7, 1.4), at(x, 3.5, -76.7), M.Metal, CAB)
  p(pr, "SwitchgearLamp", Vector3.new(0.25, 0.25, 0.06), at(x + 1, 6.2, -77.42), M.Neon, Color3.fromRGB(200, 30, 26), true, true)
end
cyl(pr, "WallPipe", 30, 1, at(-55, 12.6, -105.2), M.CorrodedMetal, RUST, true)
cyl(pr, "WallPipe", 30, 0.6, at(-55, 13.6, -105.4), M.Metal, STEEL, true)
cyl(pr, "PassagePipe", 22, 0.8, at(-27, 11, -80.2), M.CorrodedMetal, RUST, true)
cyl(pr, "ValveWheel", 0.2, 1.6, at(-30, 6, -79.8) * FACE_Z * CFrame.Angles(0, 0, 0), M.Metal, RED, true)

-- ServiceTunnel: pipe runs in the upper corners, brackets, valve and small junction box at the bend
local st = R.ServiceTunnel.Props
cyl(st, "PipeA_W", 30, 0.8, at(-60.4, 10.1, -123) * ALONG_Z, M.CorrodedMetal, RUST, true)
cyl(st, "PipeA_E", 30, 0.6, at(-53.6, 10.3, -123) * ALONG_Z, M.Metal, STEEL, true)
cyl(st, "PipeB_N", 41, 0.8, at(-40.5, 10.1, -145.4), M.CorrodedMetal, RUST, true)
cyl(st, "PipeB_S", 33, 0.6, at(-36.5, 10.3, -138.6), M.Metal, STEEL, true)
for z = -112, -136, -8 do p(st, "Bracket", Vector3.new(8, 0.3, 0.4), at(-57, 10.75, z), M.Metal, DARK, true) end
for x = -48, -24, -8 do p(st, "Bracket", Vector3.new(0.4, 0.3, 8), at(x, 10.75, -142), M.Metal, DARK, true) end
cyl(st, "ValveWheel", 0.2, 1.4, at(-60.85, 5.5, -139.5), M.Metal, RED, true)
p(st, "BendBox", Vector3.new(0.8, 2.2, 1.6), at(-56, 4.2, -145.5), M.Metal, PANEL)

-- SecurityAntechamber
local sa = R.SecurityAntechamber.Props
-- checkpoint shutter frame (open), roll housing overhead
for _, x in {-4.6, 4.6} do p(sa, "ShutterJamb", Vector3.new(0.8, 10, 1), at(x, 5, -110), M.Metal, STEEL) end
p(sa, "ShutterHeader", Vector3.new(10, 0.8, 1), at(0, 10.4, -110), M.Metal, STEEL)
cyl(sa, "ShutterRoll", 10, 1.4, at(0, 11.3, -110), M.Metal, DARK, true)
for _, x in {-4.1, 4.1} do p(sa, "HazardPost", Vector3.new(0.2, 3, 0.2), at(x, 1.5, -109.4), M.SmoothPlastic, AMBER, true) end
-- security booth (NE): half wall + glass, desk, open side toward the room
local booth = folder(sa, "Booth")
p(booth, "HalfWallSouth", Vector3.new(8, 3.5, 0.6), at(14, 1.75, -133.7), M.Concrete, CONC2)
local g = p(booth, "GlassSouth", Vector3.new(8, 5, 0.2), at(14, 6, -133.7), M.Glass, Color3.fromRGB(120, 140, 150)); g.Transparency = 0.7; g.CastShadow = false
p(booth, "HalfWallWest", Vector3.new(0.6, 3.5, 4), at(10.3, 1.75, -131.7), M.Concrete, CONC2)
p(booth, "Mullion", Vector3.new(0.4, 5, 0.4), at(10.3, 6, -133.7), M.Metal, STEEL)
p(booth, "Desk", Vector3.new(2, 3, 6), at(16.9, 1.5, -131.5), M.Metal, CAB)
-- lockers on the west wall (clear of the tunnel door)
for i = 0, 4 do p(sa, "Locker", Vector3.new(1.4, 6.5, 1.8), at(-17.3, 3.25, -125 - i * 1.9), M.Metal, OLIVE) end
-- vault arch frame and hazard line
for _, x in {-6.6, 6.6} do p(sa, "ArchJamb", Vector3.new(1.2, 12.5, 0.8), at(x, 6.25, -149.6), M.Metal, RED) end
p(sa, "ArchHeader", Vector3.new(14.4, 1.2, 0.8), at(0, 12.6, -149.6), M.Metal, RED)
for i = -3, 3 do p(sa, "HazardStripe", Vector3.new(1.6, 0.04, 0.8), at(i * 1.75, 0.02, -148.6), M.SmoothPlastic, (i % 2 == 0) and AMBER or BLACK, true, true) end
return "C2 parts="..count
```

Result: `C2 parts=70`

## 14

```lua
local F = -100
local M = Enum.Material
local RUST, STEEL, DARK, CONC2, AMBER, OLIVE, BLACK = Color3.fromRGB(78,62,50), Color3.fromRGB(70,74,78), Color3.fromRGB(32,34,36), Color3.fromRGB(52,58,64), Color3.fromRGB(196,140,60), Color3.fromRGB(60,64,52), Color3.fromRGB(20,20,22)
local DOOR, DOOR2, RIB = Color3.fromRGB(92,70,58), Color3.fromRGB(64,52,46), Color3.fromRGB(48,54,60)
local count = 0
local function p(parent, name, size, cf, mat, col, decor, noShadow, class)
  local x = Instance.new(class or "Part"); x.Name = name; x.Anchored = true; x.Size = size; x.CFrame = cf
  x.Material = mat; x.Color = col; x.TopSurface = Enum.SurfaceType.Smooth; x.BottomSurface = Enum.SurfaceType.Smooth
  if decor then x.CanCollide = false; x.CanQuery = false; x.CanTouch = false end
  if noShadow then x.CastShadow = false end
  x.Parent = parent; count += 1; return x
end
local function cyl(parent, name, len, dia, cf, mat, col, decor)
  local x = p(parent, name, Vector3.new(len, dia, dia), cf, mat, col, decor); x.Shape = Enum.PartType.Cylinder; return x
end
local function at(x, y, z) return CFrame.new(x, F + y, z) end
local FACE_Z, UPRIGHT = CFrame.Angles(0, math.rad(90), 0), CFrame.Angles(0, 0, math.rad(90))
local function folder(parent, name) local f = Instance.new("Folder"); f.Name = name; f.Parent = parent; return f end
local R = workspace.Facility.Rooms

-- fix C2 booth desk overlapping the terminal
for _, d in R.SecurityAntechamber.Props.Booth:GetChildren() do
  if d.Name == "Desk" then d.Size = Vector3.new(2, 3, 2.6); d.CFrame = at(16.9, 1.5, -132) end
end

local vc = R.VaultChamber.Props
-- Ribbed arches every 8: wall pilasters, haunch wedges, ceiling beam
local ribs = folder(vc, "Ribs")
for _, z in {-160, -168, -176, -184, -192} do
  p(ribs, "PilasterW", Vector3.new(1.5, 18, 2), at(-19.25, 9, z), M.Concrete, RIB)
  p(ribs, "PilasterE", Vector3.new(1.5, 18, 2), at(19.25, 9, z), M.Concrete, RIB)
  p(ribs, "HaunchW", Vector3.new(2, 6, 6), CFrame.fromMatrix(Vector3.new(-15.5, F + 15, z), Vector3.new(0, 0, -1), Vector3.new(0, -1, 0)), M.Concrete, RIB, true, false, "WedgePart")
  p(ribs, "HaunchE", Vector3.new(2, 6, 6), CFrame.fromMatrix(Vector3.new(15.5, F + 15, z), Vector3.new(0, 0, 1), Vector3.new(0, -1, 0)), M.Concrete, RIB, true, false, "WedgePart")
  p(ribs, "Beam", Vector3.new(40, 2, 2), at(0, 19, z), M.Concrete, RIB, true)
end
-- ceiling services: pipe bundle along the vault axis
cyl(vc, "CeilingPipe", 46, 1.6, at(-3, 21.6, -175) * FACE_Z, M.CorrodedMetal, RUST, true)
cyl(vc, "CeilingPipe", 46, 1.1, at(-0.8, 22, -175) * FACE_Z, M.Metal, STEEL, true)
cyl(vc, "CeilingPipe", 46, 0.7, at(3, 22.4, -175) * FACE_Z, M.Metal, DARK, true)

-- Vault door stand-in (M4 replaces): frame ring, disc, hub, spokes, four radial locking pistons with wall clamps
local door = vc.VaultDoor
local cy = 8
cyl(door, "FrameRing", 0.6, 20, at(0, cy, -197.7) * FACE_Z, M.Metal, DOOR2, true)
local disc = cyl(door, "Disc", 1.4, 16, at(0, cy, -197.1) * FACE_Z, M.Metal, DOOR, false)
cyl(door, "Hub", 0.8, 4.2, at(0, cy, -196.1) * FACE_Z, M.Metal, DOOR2, true)
cyl(door, "HubCap", 0.3, 1.6, at(0, cy, -195.6) * FACE_Z, M.Metal, STEEL, true)
for _, a in {0, 90} do
  p(door, "Spoke", Vector3.new(14, 0.8, 0.5), at(0, cy, -196.2) * CFrame.Angles(0, 0, math.rad(a)), M.Metal, DOOR2, true)
end
for _, a in {45, 135, 225, 315} do
  local r = math.rad(a)
  local cf = at(9 * math.cos(r), cy + 9 * math.sin(r), -196.9) * CFrame.Angles(0, 0, r)
  cyl(door, "Piston", 5, 1.2, cf, M.Metal, STEEL, true)
  cyl(door, "PistonSleeve", 2, 1.8, cf * CFrame.new(1.8, 0, 0), M.Metal, DOOR2, true)
  p(door, "Clamp", Vector3.new(1.6, 2.2, 1.2), at(11.4 * math.cos(r), cy + 11.4 * math.sin(r), -197.4) * CFrame.Angles(0, 0, r), M.Metal, DARK, true)
end
p(door, "StatusLamp", Vector3.new(0.6, 0.6, 0.2), at(7.2, 15.6, -197.3), M.Neon, Color3.fromRGB(224, 32, 28), true, true)
door.PrimaryPart = door.Plug

-- Cover: staggered machinery that blocks sightlines but leaves >= 10-stud lanes
local cover = folder(vc, "Cover")
cyl(cover, "CoolantTank", 10, 6, at(-12, 5.5, -172) * UPRIGHT, M.CorrodedMetal, RUST)
p(cover, "TankPlinth", Vector3.new(7, 0.5, 7), at(-12, 0.25, -172), M.Concrete, CONC2)
p(cover, "TankBand", Vector3.new(6.3, 0.5, 6.3), at(-12, 8, -172), M.Metal, DARK, true)
p(cover, "CrateLarge", Vector3.new(4, 6, 4), at(12, 3, -162) * CFrame.Angles(0, math.rad(6), 0), M.Metal, OLIVE)
p(cover, "CrateSmall", Vector3.new(3, 3, 3), at(12.4, 7.5, -162.3) * CFrame.Angles(0, math.rad(-9), 0), M.Metal, OLIVE)
p(cover, "CrateLoose", Vector3.new(2.4, 2.4, 2.4), at(9, 1.2, -165.2) * CFrame.Angles(0, math.rad(20), 0), M.Metal, OLIVE)
p(cover, "MachineLow", Vector3.new(6, 3.5, 3), at(-6, 1.75, -186), M.Metal, Color3.fromRGB(58, 66, 62))
p(cover, "MachineLowTop", Vector3.new(5, 0.6, 2.4), at(-6, 3.8, -186), M.Metal, DARK, true)
p(cover, "Generator", Vector3.new(5, 7, 5), at(13, 3.5, -188), M.CorrodedMetal, RUST)
cyl(cover, "GeneratorExhaust", 9, 1, at(14.5, 11.5, -189) * UPRIGHT, M.Metal, DARK, true)
-- floor cable bundles along the walls (decor, step < 0.5)
p(vc, "CableBundleW", Vector3.new(0.8, 0.4, 44), at(-17.8, 0.2, -175), M.Plastic, BLACK, true, true)
p(vc, "CableBundleE", Vector3.new(0.8, 0.4, 44), at(17.8, 0.2, -175), M.Plastic, BLACK, true, true)

-- VaultCell: pedestal for the artifact reveal
p(vc, "Pedestal", Vector3.new(3, 3.4, 3), at(0, 1.7, -208), M.Concrete, CONC2)
p(vc, "PedestalTop", Vector3.new(3.4, 0.3, 3.4), at(0, 3.55, -208), M.Metal, STEEL)
return "C3 parts="..count
```

Result: `C3 parts=61`

## 15

```lua
local F = -100
local mk = workspace.Facility.Markers
local function marker(parent, name, size, cf, approach)
  local x = Instance.new("Part"); x.Name = name; x.Anchored = true; x.Size = size; x.CFrame = cf
  x.Transparency = 1; x.CanCollide = false; x.CanQuery = false; x.CanTouch = false; x.CastShadow = false
  x.Parent = parent
  if approach then
    local a = Instance.new("Attachment"); a.Name = "Approach"; a.Parent = x
    a.WorldCFrame = CFrame.lookAt(approach, Vector3.new(cf.Position.X, approach.Y, cf.Position.Z))
  end
  return x
end
local ONE = Vector3.one
-- Surface points: CFrame faces out of the surface (toward the player); Approach = standing spot on the floor (+3 = root height)
marker(mk, "ElectricalTaskPoint", ONE, CFrame.lookAt(Vector3.new(-68.9, F + 4.5, -91), Vector3.new(-60, F + 4.5, -91)), Vector3.new(-65, F + 3, -91))
marker(mk, "VaultDoorPoint", ONE, CFrame.lookAt(Vector3.new(0, F + 8, -196.4), Vector3.new(0, F + 8, -180)), Vector3.new(0, F + 3, -190))
marker(mk, "ArtifactRevealPoint", ONE, CFrame.lookAt(Vector3.new(0, F + 4.2, -208), Vector3.new(0, F + 4.2, -200)), Vector3.new(0, F + 3, -203))
marker(mk, "ExtractionPoint", Vector3.new(19.2, 10, 19.2), CFrame.new(0, F + 5, 12))
local es = Instance.new("Folder"); es.Name = "EntitySpawnPoints"; es.Parent = mk
for _, s in {{"Listener1_Junction", 19, -84, 0, -84}, {"Listener2_Tunnel", -57, -142, -40, -142}, {"Listener3_Vault", 16, -172, 0, -172}} do
  marker(es, s[1], ONE, CFrame.lookAt(Vector3.new(s[2], F + 0.5, s[3]), Vector3.new(s[4], F + 0.5, s[5])))
end
-- validity: an agent-sized box (Listener r2.5 h9) at each standing spot must not overlap collidable geometry
local op = OverlapParams.new(); op.FilterType = Enum.RaycastFilterType.Include; op.FilterDescendantsInstances = { workspace.Facility }
op.RespectCanCollide = true
local out = {}
local function check(name, pos)
  local hits = workspace:GetPartBoundsInBox(CFrame.new(pos.X, F + 4.6, pos.Z), Vector3.new(4.6, 9, 4.6), op)
  local names = {}; for _, h in hits do table.insert(names, h:GetFullName()) end
  table.insert(out, ("%-22s clear=%s %s"):format(name, tostring(#hits == 0), table.concat(names, ",")))
end
for _, m in mk:GetDescendants() do
  if m:IsA("Attachment") and m.Name == "Approach" then check(m.Parent.Name..".Approach", m.WorldPosition)
  elseif m:IsA("BasePart") and m.Parent == es then check(m.Name, m.Position) end
end
check("PlayerSpawn", mk.PlayerSpawn.Position)
return table.concat(out, "\n")
```

Result: `ElectricalTaskPoint.Approach clear=true  / VaultDoorPoint.Approach clear=true  / ArtifactRevealPoint.Approach clear=true  / Listener1_Junction     clear=true  / Listener2_Tunnel       clear=true  / Listener3_Vault        clear=true  / PlayerSpawn            clear=true`

## 16

```lua
local F = -100
local op = OverlapParams.new(); op.FilterType = Enum.RaycastFilterType.Include
op.FilterDescendantsInstances = { workspace.Facility }; op.RespectCanCollide = true
-- clear width along a line: longest run of sample points whose column (floor+0.6 .. floor+h) is free
local function clear(axis, fixed, a0, a1, h)
  local best, run = 0, 0
  local step = 0.25
  for v = a0, a1, step do
    local pos = axis == "X" and Vector3.new(v, F + 0.6 + h / 2, fixed) or Vector3.new(fixed, F + 0.6 + h / 2, v)
    local free = #workspace:GetPartBoundsInBox(CFrame.new(pos), Vector3.new(0.1, h, 0.1), op) == 0
    if free then run += step; best = math.max(best, run) else run = 0 end
  end
  return best
end
local lines = {
  {"Landing gate (Z-15)", "X", -15, -8, 8}, {"Corridor @cabinet (Z-24)", "X", -24, -7, 7}, {"Corridor @pilaster (Z-28)", "X", -28, -7, 7},
  {"Junction south (Z-69)", "X", -69, -8, 8}, {"Junction mid (Z-84)", "X", -84, -15, 15}, {"Junction @colW (Z-78)", "X", -78, -15, 15},
  {"Junction @colE (Z-91)", "X", -91, -15, 15}, {"Junction W door (X-15)", "Z", -15, -92, -76}, {"Power passage (X-27)", "Z", -27, -92, -76},
  {"Power E door (X-39)", "Z", -39, -92, -76}, {"Power @transformer (X-60)", "Z", -60, -107, -75}, {"Power N door (Z-107)", "X", -107, -64, -50},
  {"Tunnel A (Z-122)", "X", -122, -64, -50}, {"Tunnel B (X-40)", "Z", -40, -149, -135}, {"Ante W door (X-19)", "Z", -19, -149, -135},
  {"Checkpoint shutter (Z-110)", "X", -110, -7, 7}, {"Antechamber (Z-130)", "X", -130, -19, 19}, {"Vault arch (Z-151)", "X", -151, -9, 9},
  {"Vault @rib (Z-168)", "X", -168, -21, 21}, {"Vault @tank (Z-172)", "X", -172, -21, 21}, {"Vault @crate (Z-162)", "X", -162, -21, 21},
  {"Vault @machine (Z-186)", "X", -186, -21, 21}, {"Vault @generator (Z-188)", "X", -188, -21, 21},
}
local out = {"section                      player(h5)  listener(h9)"}
for _, l in lines do
  table.insert(out, ("%-28s %6.2f %10.2f"):format(l[1], clear(l[2], l[3], l[4], l[5], 5), clear(l[2], l[3], l[4], l[5], 9)))
end
-- static audit
local parts, unanch, below, decorColl, lights, shadow = 0, 0, 0, 0, 0, 0
for _, d in workspace.Facility:GetDescendants() do
  if d:IsA("BasePart") then
    parts += 1
    if not d.Anchored then unanch += 1 end
    if d.Position.Y - d.Size.Y / 2 < F - 2.05 then below += 1 end
  elseif d:IsA("Light") then lights += 1; if d.Shadows then shadow += 1 end end
end
table.insert(out, ("parts=%d unanchored=%d belowY-102=%d lights=%d shadowed=%d instances=%d"):format(parts, unanch, below, lights, shadow, #workspace.Facility:GetDescendants()))
return table.concat(out, "\n")
```

Result: `section                      player(h5)  listener(h9) / Landing gate (Z-15)            9.75       9.75 / Corridor @cabinet (Z-24)      10.75      10.75 / Corridor @pilaster (Z-28)      9.75       9.75 / Junction south (Z-69)         11.75      11.75 / Junction mid (Z-84)           30.25      30.25 / Junction @colW (Z-78)         20.00      20.00 / Junction @colE (Z-91)         20.00      20.00 / Junction W door (X-15)         9.75       9.75 / Power passage (X-27)           9.75       9.75 / Power E door (X-39)            9.75       9.75 / Power @transformer (X-60)     25.00      25.00 / Power N door (Z-107)          …`

## 17

```lua
local F = -100
local L = game:GetService("Lighting")
L.Ambient = Color3.fromRGB(76, 82, 94); L.OutdoorAmbient = Color3.fromRGB(76, 82, 94)
L.ExposureCompensation = 0.35
local R = workspace.Facility.Rooms
local AMBER_LENS = Color3.fromRGB(190, 118, 44)
local n = 0
for _, d in workspace.Facility:GetDescendants() do
  if d:IsA("BasePart") and d.Name == "Lens" and d.Material == Enum.Material.Neon then
    local l = d:FindFirstChildWhichIsA("Light")
    if l and l.Color.R > 0.85 and l.Color.G > 0.55 then d.Color = AMBER_LENS; n += 1 end
  end
end
-- corridor tubes: centred between ceiling beams so both walls catch light
local function moveFixture(m, cf) for _, p in m:GetChildren() do if p:IsA("BasePart") then p.CFrame = cf * CFrame.new(0, p.Name == "Housing" and 0.12 or 0, 0) end end end
local cl = R.MainCorridor.Lights
moveFixture(cl.Tube1, CFrame.new(0, F + 11.75, -24)); moveFixture(cl.Tube2Dead, CFrame.new(0, F + 11.75, -40)); moveFixture(cl.Tube3, CFrame.new(0, F + 11.75, -56))
-- power room: stronger task key, dim live ceiling tube
local pl = R.PowerRoom.Lights
local s = pl.TaskLamp.Lens:FindFirstChildWhichIsA("SpotLight"); s.Brightness = 4; s.Angle = 75; s.Range = 26
local tube = pl.CeilingTubeDead; tube.Name = "CeilingTubeDim"
tube.Lens.Material = Enum.Material.Neon; tube.Lens.Color = Color3.fromRGB(80, 120, 140)
local sl = Instance.new("SurfaceLight"); sl.Face = Enum.NormalId.Bottom; sl.Angle = 120; sl.Range = 18; sl.Brightness = 0.8; sl.Color = Color3.fromRGB(127, 184, 217); sl.Parent = tube.Lens
-- antechamber and tunnel readability
local a = R.SecurityAntechamber.Lights.RoomTube.Lens:FindFirstChildWhichIsA("SurfaceLight"); a.Brightness = 2.2; a.Range = 18
for _, nm in {"LampLegA", "LampLegB"} do local t = R.ServiceTunnel.Lights[nm].Lens:FindFirstChildWhichIsA("PointLight"); t.Brightness = 1.1; t.Range = 13 end
-- vault: haze strip out of the door disc, plus a key light under the last rib aimed at the door (hero)
local vl = R.VaultChamber.Lights
moveFixture(vl.DoorHazeStrip, CFrame.new(0, F + 0.1, -195.2))
local h = vl.DoorHazeStrip.Lens:FindFirstChildWhichIsA("PointLight"); h.Brightness = 3.2; h.Range = 20
local key = Instance.new("Model"); key.Name = "DoorKeyLight"; key.Parent = vl
local function part(name, size, cf, mat, col)
  local p = Instance.new("Part"); p.Name = name; p.Anchored = true; p.Size = size; p.CFrame = cf; p.Material = mat; p.Color = col
  p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.CastShadow = false; p.Parent = key; return p
end
local aim = CFrame.lookAt(Vector3.new(0, F + 17.4, -190.6), Vector3.new(0, F + 7, -198))
part("Housing", Vector3.new(1.4, 1.4, 1.2), aim * CFrame.new(0, 0, 0.3), Enum.Material.Metal, Color3.fromRGB(38, 40, 42))
local lens = part("Lens", Vector3.new(1, 1, 0.2), aim * CFrame.new(0, 0, -0.35), Enum.Material.Neon, Color3.fromRGB(194, 64, 30))
local sp = Instance.new("SpotLight"); sp.Face = Enum.NormalId.Front; sp.Angle = 90; sp.Range = 20; sp.Brightness = 2.8; sp.Color = Color3.fromRGB(194, 64, 30); sp.Shadows = false; sp.Parent = lens
local lights, shadow = 0, 0
for _, d in workspace.Facility:GetDescendants() do if d:IsA("Light") then lights += 1; if d.Shadows then shadow += 1 end end end
return ("amber lenses %d | lights=%d shadowed=%d"):format(n, lights, shadow)
```

Result: `amber lenses 6 | lights=22 shadowed=6`

## 18

```lua
local s = game.ReplicatedStorage.Shared.Config.Flashlight.Source
return ("synced=%s shadows=%s rojoLock=%s"):format(tostring(s:find("Brightness = 1.8", 1, true) ~= nil), tostring(s:find("LocalShadows = true", 1, true) ~= nil), tostring(game.ServerStorage:FindFirstChild("__Rojo_SessionLock") ~= nil))
```

Result: `synced=true shadows=true rojoLock=true`

## 19

```lua
local f = workspace.Facility
local vd = f.Rooms.VaultChamber.Props.VaultDoor
local L = game.Lighting
local perRoom = {}
for _, r in ipairs(f.Rooms:GetChildren()) do
	local p, l, s = 0, 0, 0
	for _, d in ipairs(r:GetDescendants()) do
		if d:IsA("BasePart") then p += 1 end
		if d:IsA("Light") then l += 1 if d.Shadows then s += 1 end end
	end
	perRoom[r.Name] = string.format("%d parts, %d lights (%d shadowed)", p, l, s)
end
return {plug = vd.Plug.CanCollide, disc = vd.Disc.CanCollide, style = L.LightingStyle.Name, ambient = tostring(L.Ambient), rojo = workspace:FindFirstChild("__Rojo_SessionLock") ~= nil or game:FindFirstChild("__Rojo_SessionLock", true) ~= nil,
	m1 = workspace:FindFirstChild("M1TestArea") ~= nil, perRoom = perRoom, placeId = game.PlaceId}
```

Result: `{"plug":true,"m1":false,"style":"Realistic","ambient":"0.298039, 0.321569, 0.368627","placeId":123215732655467,"perRoom":{"ServiceTunnel":"25 parts, 2 lights (0 shadowed)","VaultChamber":"86 parts, 4 lights (2 shadowed)","FreightElevator":"82 parts, 4 lights (1 shadowed)","PowerRoom":"55 parts, 3 lights (1 shadowed)","SecurityAntechamber":"50 parts, 4 lights (1 shadowed)","MainCorridor":"83 parts, 5 lights (1 shadowed)"},"rojo":true,"disc":true}`

## 20

```lua
-- READ-ONLY inventory
local CS = game:GetService("CollectionService")
local counts, tags, attrs = {}, {}, {}
for _, d in ipairs(workspace.Facility:GetDescendants()) do
	counts[d.ClassName] = (counts[d.ClassName] or 0) + 1
	for _, t in ipairs(CS:GetTags(d)) do tags[t] = (tags[t] or 0) + 1 end
	for k in pairs(d:GetAttributes()) do attrs[k] = (attrs[k] or 0) + 1 end
end
local L = {}
for _, c in ipairs(game.Lighting:GetChildren()) do table.insert(L, c.ClassName .. ":" .. c.Name) end
return {counts = counts, tags = tags, attrs = attrs, lighting = L}
```

Result: `{"lighting":{"1":"Sky:Sky","3":"Atmosphere:Atmosphere","2":"SunRaysEffect:SunRays","5":"DepthOfFieldEffect:DepthOfField","4":"BloomEffect:Bloom","6":"ColorCorrectionEffect:Grade"},"attrs":{"DisplayName":1},"counts":{"ProximityPrompt":1,"Part":378,"SpawnLocation":1,"SurfaceGui":3,"Folder":29,"PointLight":12,"TextLabel":3,"Model":31,"SpotLight":4,"Attachment":18,"WedgePart":10,"SurfaceLight":6},"tags":{"Interactable":1}}`

## 21

```lua
-- READ-ONLY: serializes Workspace.Facility + Lighting into a rebuild script. Returns one slice of it.
local SLICE, SIZE = 0, 400000
local CS = game:GetService("CollectionService")
local L = game:GetService("Lighting")

local function num(n) return string.format("%.9g", n) end
local function val(v)
	local t = typeof(v)
	if t == "number" then return num(v)
	elseif t == "boolean" then return tostring(v)
	elseif t == "string" then return string.format("%q", v)
	elseif t == "Vector3" then return `V({num(v.X)},{num(v.Y)},{num(v.Z)})`
	elseif t == "Vector2" then return `Vector2.new({num(v.X)},{num(v.Y)})`
	elseif t == "Color3" then return `C({num(v.R)},{num(v.G)},{num(v.B)})`
	elseif t == "CFrame" then
		local c = { v:GetComponents() }
		for i, x in ipairs(c) do c[i] = num(x) end
		return `CF({table.concat(c, ",")})`
	elseif t == "EnumItem" then return tostring(v)
	elseif t == "UDim2" then return `UDim2.new({num(v.X.Scale)},{num(v.X.Offset)},{num(v.Y.Scale)},{num(v.Y.Offset)})`
	elseif t == "Font" then return `Font.new({string.format("%q", v.Family)},{tostring(v.Weight)},{tostring(v.Style)})`
	end
	error("unhandled type " .. t)
end

local BASE = { "Size", "CFrame", "Color", "Material", "Transparency", "Reflectance", "Anchored", "CanCollide", "CanQuery", "CanTouch", "CastShadow" }
local LIGHT = { "Brightness", "Range", "Color", "Shadows", "Enabled" }
local PROPS = {
	Part = { "Shape" },
	WedgePart = {},
	SpawnLocation = { "Neutral", "Duration", "Enabled", "AllowTeamChangeOnTouch" },
	Model = { "WorldPivot" },
	Folder = {},
	Attachment = { "CFrame" },
	PointLight = LIGHT,
	SpotLight = { "Angle", "Face" },
	SurfaceLight = { "Angle", "Face" },
	SurfaceGui = { "Face", "SizingMode", "PixelsPerStud", "CanvasSize", "LightInfluence", "Brightness", "AlwaysOnTop", "ClipsDescendants", "ZOffset" },
	TextLabel = { "Size", "Position", "AnchorPoint", "Rotation", "BackgroundTransparency", "BackgroundColor3", "BorderSizePixel", "Text", "TextColor3", "TextTransparency", "TextStrokeTransparency", "TextScaled", "TextSize", "TextWrapped", "TextXAlignment", "TextYAlignment", "FontFace" },
	ProximityPrompt = { "ActionText", "ObjectText", "KeyboardKeyCode", "GamepadKeyCode", "HoldDuration", "MaxActivationDistance", "RequiresLineOfSight", "Enabled", "Style", "Exclusivity", "ClickablePrompt", "UIOffset" },
}
local function propsFor(inst)
	local list = {}
	if inst:IsA("BasePart") then for _, p in ipairs(BASE) do table.insert(list, p) end end
	if inst:IsA("SpotLight") or inst:IsA("SurfaceLight") then for _, p in ipairs(LIGHT) do table.insert(list, p) end end
	local extra = PROPS[inst.ClassName]
	assert(extra, "unhandled class " .. inst.ClassName .. " at " .. inst:GetFullName())
	for _, p in ipairs(extra) do table.insert(list, p) end
	return list
end

local out = {}
local function emit(s) table.insert(out, s) end
local ids, n = {}, 0
local refs = {}

local function walk(inst, parentId)
	n += 1
	local id = n
	ids[inst] = id
	local parts = { `Name={val(inst.Name)}` }
	for _, p in ipairs(propsFor(inst)) do
		table.insert(parts, `{p}={val((inst :: any)[p])}`)
	end
	emit(`I[{id}]=N({val(inst.ClassName)},{parentId and ("I[" .. parentId .. "]") or "nil"},\{{table.concat(parts, ",")}})`)
	local attrs = inst:GetAttributes()
	for k, v in pairs(attrs) do emit(`I[{id}]:SetAttribute({val(k)},{val(v)})`) end
	for _, t in ipairs(CS:GetTags(inst)) do emit(`CS:AddTag(I[{id}],{val(t)})`) end
	if inst:IsA("Model") and inst.PrimaryPart then table.insert(refs, { id, "PrimaryPart", inst.PrimaryPart }) end
	if inst:IsA("SurfaceGui") and inst.Adornee then table.insert(refs, { id, "Adornee", inst.Adornee }) end
	for _, c in ipairs(inst:GetChildren()) do walk(c, id) end
end

emit("-- header")
emit("local I = {}")
walk(workspace.Facility, nil)
for _, r in ipairs(refs) do
	assert(ids[r[3]], "ref outside Facility: " .. r[3]:GetFullName())
	emit(`I[{r[1]}].{r[2]}=I[{ids[r[3]]}]`)
end
local LP = { "LightingStyle", "PrioritizeLightingQuality", "Ambient", "OutdoorAmbient", "Brightness", "ClockTime", "GeographicLatitude", "EnvironmentDiffuseScale", "EnvironmentSpecularScale", "ExposureCompensation", "GlobalShadows", "ShadowSoftness", "ColorShift_Top", "ColorShift_Bottom", "FogColor", "FogStart", "FogEnd" }
for _, p in ipairs(LP) do emit(`Lt.{p}={val((L :: any)[p])}`) end
local text = table.concat(out, "\n") .. "\n"
return { total = #text, instances = n, refs = #refs, sample = string.sub(text, 1, 1200) }
```

Result: `{"instances":497,"total":142645,"sample":"-- header\nlocal I = {}\nI[1]=N(\"Folder\",nil,{Name=\"Facility\"})\nI[2]=N(\"Folder\",I[1],{Name=\"Rooms\"})\nI[3]=N(\"Model\",I[2],{Name=\"FreightElevator\",WorldPivot=CF(0,-70,5,1,0,0,0,1,0,0,0,1)})\nI[4]=N(\"Folder\",I[3],{Name=\"Shell\"})\nI[5]=N(\"Part\",I[4],{Name=\"LandingFloor\",Size=V(28,2,16),CFrame=CF(0,-101,-8,1,0,0,0,1,0,0,0,1),Color=C(0.141176477,0.156862751,0.172549024),Material=Enum.Material.Slate,Transparency=0,Reflectance=0,Anchored=true,CanCollide=true,CanQuery=true,CanTouch=true,CastShadow=true,Shape=Enum.PartType.Block})\nI[6]=N(\ …`

## 22

```lua
-- READ-ONLY: serializes Workspace.Facility + Lighting into a rebuild script.
local CS = game:GetService("CollectionService")
local L = game:GetService("Lighting")

local function num(n) return string.format("%.9g", n) end
local function val(v)
	local t = typeof(v)
	if t == "number" then return num(v)
	elseif t == "boolean" then return tostring(v)
	elseif t == "string" then return string.format("%q", v)
	elseif t == "Vector3" then return `V({num(v.X)},{num(v.Y)},{num(v.Z)})`
	elseif t == "Vector2" then return `Vector2.new({num(v.X)},{num(v.Y)})`
	elseif t == "Color3" then return `C({num(v.R)},{num(v.G)},{num(v.B)})`
	elseif t == "CFrame" then
		local c = { v:GetComponents() }
		for i, x in ipairs(c) do c[i] = num(x) end
		return `CF({table.concat(c, ",")})`
	elseif t == "EnumItem" then return tostring(v)
	elseif t == "UDim2" then return `UDim2.new({num(v.X.Scale)},{num(v.X.Offset)},{num(v.Y.Scale)},{num(v.Y.Offset)})`
	elseif t == "Font" then return `Font.new({string.format("%q", v.Family)},{tostring(v.Weight)},{tostring(v.Style)})`
	end
	error("unhandled type " .. t)
end

local BASE = { "Size", "CFrame", "Color", "Material", "Transparency", "Reflectance", "Anchored", "CanCollide", "CanQuery", "CanTouch", "CastShadow" }
local LIGHT = { "Brightness", "Range", "Color", "Shadows", "Enabled" }
local PROPS = {
	Part = { "Shape" },
	WedgePart = {},
	SpawnLocation = { "Neutral", "Duration", "Enabled", "AllowTeamChangeOnTouch" },
	Model = { "WorldPivot" },
	Folder = {},
	Attachment = { "CFrame" },
	PointLight = LIGHT,
	SpotLight = { "Angle", "Face" },
	SurfaceLight = { "Angle", "Face" },
	SurfaceGui = { "Face", "SizingMode", "PixelsPerStud", "CanvasSize", "LightInfluence", "Brightness", "AlwaysOnTop", "ClipsDescendants", "ZOffset" },
	TextLabel = { "Size", "Position", "AnchorPoint", "Rotation", "BackgroundTransparency", "BackgroundColor3", "BorderSizePixel", "Text", "TextColor3", "TextTransparency", "TextStrokeTransparency", "TextScaled", "TextSize", "TextWrapped", "TextXAlignment", "TextYAlignment", "FontFace" },
	ProximityPrompt = { "ActionText", "ObjectText", "KeyboardKeyCode", "GamepadKeyCode", "HoldDuration", "MaxActivationDistance", "RequiresLineOfSight", "Enabled", "Style", "Exclusivity", "ClickablePrompt", "UIOffset" },
}
local function propsFor(inst)
	local list = {}
	if inst:IsA("BasePart") then for _, p in ipairs(BASE) do table.insert(list, p) end end
	if inst:IsA("SpotLight") or inst:IsA("SurfaceLight") then for _, p in ipairs(LIGHT) do table.insert(list, p) end end
	local extra = PROPS[inst.ClassName]
	assert(extra, "unhandled class " .. inst.ClassName .. " at " .. inst:GetFullName())
	for _, p in ipairs(extra) do table.insert(list, p) end
	return list
end

local out = {}
local function emit(s) table.insert(out, s) end
local ids, n = {}, 0
local refs = {}

local function walk(inst, parentId)
	n += 1
	local id = n
	ids[inst] = id
	local parts = { `Name={val(inst.Name)}` }
	for _, p in ipairs(propsFor(inst)) do
		table.insert(parts, `{p}={val((inst :: any)[p])}`)
	end
	emit(`I[{id}]=N({val(inst.ClassName)},{parentId and ("I[" .. parentId .. "]") or "nil"},\{{table.concat(parts, ",")}})`)
	for k, v in pairs(inst:GetAttributes()) do emit(`I[{id}]:SetAttribute({val(k)},{val(v)})`) end
	for _, t in ipairs(CS:GetTags(inst)) do emit(`CS:AddTag(I[{id}],{val(t)})`) end
	if inst:IsA("Model") and inst.PrimaryPart then table.insert(refs, { id, "PrimaryPart", inst.PrimaryPart }) end
	if inst:IsA("SurfaceGui") and inst.Adornee then table.insert(refs, { id, "Adornee", inst.Adornee }) end
	for _, c in ipairs(inst:GetChildren()) do walk(c, id) end
end

emit("--!nocheck")
emit("-- UNSEALED M2 facility rebuild script. GENERATED read-only from the live Studio session on 2026-12-07")
emit("-- (placeId 123215732655467). Not Rojo-managed; never sync it into the place.")
emit("-- Use: restore the place from places/UNSEALED_M2_BEFORE.rbxl, then run this whole file once in Studio Edit mode")
emit("-- (Command Bar, or MCP execute_luau). It refuses to run if Workspace.Facility exists.")
emit("-- It creates Workspace.Facility and applies the M2 Lighting baseline (Sky untouched).")
emit("-- It does NOT delete the pre-M2 Workspace.SpawnLocation or Workspace.M1TestArea; delete those by hand afterwards")
emit("-- (PlayerSpawn and SecurityTerminal are recreated inside Facility.Markers / SecurityAntechamber.Props).")
emit("assert(not workspace:FindFirstChild(\"Facility\"), \"Workspace.Facility already exists; aborting\")")
emit("local CS = game:GetService(\"CollectionService\")")
emit("local V, C, CF = Vector3.new, Color3.new, CFrame.new")
emit("local I = {}")
emit("local function N(class, parent, props)")
emit("\tlocal o = Instance.new(class)")
emit("\tfor k, v in pairs(props) do")
emit("\t\to[k] = v")
emit("\tend")
emit("\tif parent then")
emit("\t\to.Parent = parent")
emit("\tend")
emit("\treturn o")
emit("end")
walk(workspace.Facility, nil)
for _, r in ipairs(refs) do
	assert(ids[r[3]], "ref outside Facility: " .. r[3]:GetFullName())
	emit(`I[{r[1]}].{r[2]}=I[{ids[r[3]]}]`)
end
emit("I[1].Parent = workspace")
emit("-- Lighting baseline")
local LP = { "LightingStyle", "PrioritizeLightingQuality", "Ambient", "OutdoorAmbient", "Brightness", "ClockTime", "GeographicLatitude", "EnvironmentDiffuseScale", "EnvironmentSpecularScale", "ExposureCompensation", "GlobalShadows", "ShadowSoftness", "ColorShift_Top", "ColorShift_Bottom", "FogColor", "FogStart", "FogEnd" }
emit("local Lt = game:GetService(\"Lighting\")")
for _, p in ipairs(LP) do emit(`Lt.{p}={val((L :: any)[p])}`) end
local EFFECTS = {
	SunRaysEffect = { "Enabled", "Intensity", "Spread" },
	Atmosphere = { "Density", "Offset", "Color", "Decay", "Glare", "Haze" },
	BloomEffect = { "Enabled", "Intensity", "Size", "Threshold" },
	DepthOfFieldEffect = { "Enabled", "FarIntensity", "FocusDistance", "InFocusRadius", "NearIntensity" },
	ColorCorrectionEffect = { "Enabled", "Brightness", "Contrast", "Saturation", "TintColor" },
}
for _, e in ipairs(L:GetChildren()) do
	local list = EFFECTS[e.ClassName]
	if list then
		emit(`do`)
		emit(`\tlocal e = Lt:FindFirstChild({val(e.Name)}) or N({val(e.ClassName)}, Lt, \{Name={val(e.Name)}})`)
		for _, p in ipairs(list) do emit(`\te.{p}={val((e :: any)[p])}`) end
		emit("end")
	end
end
emit(`print("[UNSEALED] M2 facility rebuilt: {n} instances")`)

local text = table.concat(out, "\n") .. "\n"
return "<<BEGIN>>" .. text .. "<<END " .. #text .. ">>"
```

Result: output too large for the MCP response (100,015 characters, 370 lines); it was read from a temporary local file that is not kept.

## 23

```lua
-- READ-ONLY: serializes Workspace.Facility + Lighting into a rebuild script. Slice 1.
local SLICE, SIZE = 1, 90000
local CS = game:GetService("CollectionService")
local L = game:GetService("Lighting")

local function num(n) return string.format("%.9g", n) end
local function val(v)
	local t = typeof(v)
	if t == "number" then return num(v)
	elseif t == "boolean" then return tostring(v)
	elseif t == "string" then return string.format("%q", v)
	elseif t == "Vector3" then return `V({num(v.X)},{num(v.Y)},{num(v.Z)})`
	elseif t == "Vector2" then return `Vector2.new({num(v.X)},{num(v.Y)})`
	elseif t == "Color3" then return `C({num(v.R)},{num(v.G)},{num(v.B)})`
	elseif t == "CFrame" then
		local c = { v:GetComponents() }
		for i, x in ipairs(c) do c[i] = num(x) end
		return `CF({table.concat(c, ",")})`
	elseif t == "EnumItem" then return tostring(v)
	elseif t == "UDim2" then return `UDim2.new({num(v.X.Scale)},{num(v.X.Offset)},{num(v.Y.Scale)},{num(v.Y.Offset)})`
	elseif t == "Font" then return `Font.new({string.format("%q", v.Family)},{tostring(v.Weight)},{tostring(v.Style)})`
	end
	error("unhandled type " .. t)
end

local BASE = { "Size", "CFrame", "Color", "Material", "Transparency", "Reflectance", "Anchored", "CanCollide", "CanQuery", "CanTouch", "CastShadow" }
local LIGHT = { "Brightness", "Range", "Color", "Shadows", "Enabled" }
local PROPS = {
	Part = { "Shape" },
	WedgePart = {},
	SpawnLocation = { "Neutral", "Duration", "Enabled", "AllowTeamChangeOnTouch" },
	Model = { "WorldPivot" },
	Folder = {},
	Attachment = { "CFrame" },
	PointLight = LIGHT,
	SpotLight = { "Angle", "Face" },
	SurfaceLight = { "Angle", "Face" },
	SurfaceGui = { "Face", "SizingMode", "PixelsPerStud", "CanvasSize", "LightInfluence", "Brightness", "AlwaysOnTop", "ClipsDescendants", "ZOffset" },
	TextLabel = { "Size", "Position", "AnchorPoint", "Rotation", "BackgroundTransparency", "BackgroundColor3", "BorderSizePixel", "Text", "TextColor3", "TextTransparency", "TextStrokeTransparency", "TextScaled", "TextSize", "TextWrapped", "TextXAlignment", "TextYAlignment", "FontFace" },
	ProximityPrompt = { "ActionText", "ObjectText", "KeyboardKeyCode", "GamepadKeyCode", "HoldDuration", "MaxActivationDistance", "RequiresLineOfSight", "Enabled", "Style", "Exclusivity", "ClickablePrompt", "UIOffset" },
}
local function propsFor(inst)
	local list = {}
	if inst:IsA("BasePart") then for _, p in ipairs(BASE) do table.insert(list, p) end end
	if inst:IsA("SpotLight") or inst:IsA("SurfaceLight") then for _, p in ipairs(LIGHT) do table.insert(list, p) end end
	local extra = PROPS[inst.ClassName]
	assert(extra, "unhandled class " .. inst.ClassName .. " at " .. inst:GetFullName())
	for _, p in ipairs(extra) do table.insert(list, p) end
	return list
end

local out = {}
local function emit(s) table.insert(out, s) end
local ids, n = {}, 0
local refs = {}

local function walk(inst, parentId)
	n += 1
	local id = n
	ids[inst] = id
	local parts = { `Name={val(inst.Name)}` }
	for _, p in ipairs(propsFor(inst)) do
		table.insert(parts, `{p}={val((inst :: any)[p])}`)
	end
	emit(`I[{id}]=N({val(inst.ClassName)},{parentId and ("I[" .. parentId .. "]") or "nil"},\{{table.concat(parts, ",")}})`)
	for k, v in pairs(inst:GetAttributes()) do emit(`I[{id}]:SetAttribute({val(k)},{val(v)})`) end
	for _, t in ipairs(CS:GetTags(inst)) do emit(`CS:AddTag(I[{id}],{val(t)})`) end
	if inst:IsA("Model") and inst.PrimaryPart then table.insert(refs, { id, "PrimaryPart", inst.PrimaryPart }) end
	if inst:IsA("SurfaceGui") and inst.Adornee then table.insert(refs, { id, "Adornee", inst.Adornee }) end
	for _, c in ipairs(inst:GetChildren()) do walk(c, id) end
end

emit("--!nocheck")
emit("-- UNSEALED M2 facility rebuild script. GENERATED read-only from the live Studio session on 2026-12-07")
emit("-- (placeId 123215732655467). Not Rojo-managed; never sync it into the place.")
emit("-- Use: restore the place from places/UNSEALED_M2_BEFORE.rbxl, then run this whole file once in Studio Edit mode")
emit("-- (Command Bar, or MCP execute_luau). It refuses to run if Workspace.Facility exists.")
emit("-- It creates Workspace.Facility and applies the M2 Lighting baseline (Sky untouched).")
emit("-- It does NOT delete the pre-M2 Workspace.SpawnLocation or Workspace.M1TestArea; delete those by hand afterwards")
emit("-- (PlayerSpawn and SecurityTerminal are recreated inside Facility.Markers / SecurityAntechamber.Props).")
emit("assert(not workspace:FindFirstChild(\"Facility\"), \"Workspace.Facility already exists; aborting\")")
emit("local CS = game:GetService(\"CollectionService\")")
emit("local V, C, CF = Vector3.new, Color3.new, CFrame.new")
emit("local I = {}")
emit("local function N(class, parent, props)")
emit("\tlocal o = Instance.new(class)")
emit("\tfor k, v in pairs(props) do")
emit("\t\to[k] = v")
emit("\tend")
emit("\tif parent then")
emit("\t\to.Parent = parent")
emit("\tend")
emit("\treturn o")
emit("end")
walk(workspace.Facility, nil)
for _, r in ipairs(refs) do
	assert(ids[r[3]], "ref outside Facility: " .. r[3]:GetFullName())
	emit(`I[{r[1]}].{r[2]}=I[{ids[r[3]]}]`)
end
emit("I[1].Parent = workspace")
emit("-- Lighting baseline")
local LP = { "LightingStyle", "PrioritizeLightingQuality", "Ambient", "OutdoorAmbient", "Brightness", "ClockTime", "GeographicLatitude", "EnvironmentDiffuseScale", "EnvironmentSpecularScale", "ExposureCompensation", "GlobalShadows", "ShadowSoftness", "ColorShift_Top", "ColorShift_Bottom", "FogColor", "FogStart", "FogEnd" }
emit("local Lt = game:GetService(\"Lighting\")")
for _, p in ipairs(LP) do emit(`Lt.{p}={val((L :: any)[p])}`) end
local EFFECTS = {
	SunRaysEffect = { "Enabled", "Intensity", "Spread" },
	Atmosphere = { "Density", "Offset", "Color", "Decay", "Glare", "Haze" },
	BloomEffect = { "Enabled", "Intensity", "Size", "Threshold" },
	DepthOfFieldEffect = { "Enabled", "FarIntensity", "FocusDistance", "InFocusRadius", "NearIntensity" },
	ColorCorrectionEffect = { "Enabled", "Brightness", "Contrast", "Saturation", "TintColor" },
}
for _, e in ipairs(L:GetChildren()) do
	local list = EFFECTS[e.ClassName]
	if list then
		emit(`do`)
		emit(`\tlocal e = Lt:FindFirstChild({val(e.Name)}) or N({val(e.ClassName)}, Lt, \{Name={val(e.Name)}})`)
		for _, p in ipairs(list) do emit(`\te.{p}={val((e :: any)[p])}`) end
		emit("end")
	end
end
emit(`print("[UNSEALED] M2 facility rebuilt: {n} instances")`)

local text = table.concat(out, "\n") .. "\n"
return "<<BEGIN " .. SLICE .. ">>" .. string.sub(text, (SLICE - 1) * SIZE + 1, SLICE * SIZE) .. "<<END " .. #text .. ">>"
```

Result: output too large for the MCP response (90,025 characters, 331 lines); it was read from a temporary local file that is not kept.

## 24

```lua
-- READ-ONLY: serializes Workspace.Facility + Lighting into a rebuild script. Slice 2.
local SLICE, SIZE = 2, 90000
local CS = game:GetService("CollectionService")
local L = game:GetService("Lighting")

local function num(n) return string.format("%.9g", n) end
local function val(v)
	local t = typeof(v)
	if t == "number" then return num(v)
	elseif t == "boolean" then return tostring(v)
	elseif t == "string" then return string.format("%q", v)
	elseif t == "Vector3" then return `V({num(v.X)},{num(v.Y)},{num(v.Z)})`
	elseif t == "Vector2" then return `Vector2.new({num(v.X)},{num(v.Y)})`
	elseif t == "Color3" then return `C({num(v.R)},{num(v.G)},{num(v.B)})`
	elseif t == "CFrame" then
		local c = { v:GetComponents() }
		for i, x in ipairs(c) do c[i] = num(x) end
		return `CF({table.concat(c, ",")})`
	elseif t == "EnumItem" then return tostring(v)
	elseif t == "UDim2" then return `UDim2.new({num(v.X.Scale)},{num(v.X.Offset)},{num(v.Y.Scale)},{num(v.Y.Offset)})`
	elseif t == "Font" then return `Font.new({string.format("%q", v.Family)},{tostring(v.Weight)},{tostring(v.Style)})`
	end
	error("unhandled type " .. t)
end

local BASE = { "Size", "CFrame", "Color", "Material", "Transparency", "Reflectance", "Anchored", "CanCollide", "CanQuery", "CanTouch", "CastShadow" }
local LIGHT = { "Brightness", "Range", "Color", "Shadows", "Enabled" }
local PROPS = {
	Part = { "Shape" },
	WedgePart = {},
	SpawnLocation = { "Neutral", "Duration", "Enabled", "AllowTeamChangeOnTouch" },
	Model = { "WorldPivot" },
	Folder = {},
	Attachment = { "CFrame" },
	PointLight = LIGHT,
	SpotLight = { "Angle", "Face" },
	SurfaceLight = { "Angle", "Face" },
	SurfaceGui = { "Face", "SizingMode", "PixelsPerStud", "CanvasSize", "LightInfluence", "Brightness", "AlwaysOnTop", "ClipsDescendants", "ZOffset" },
	TextLabel = { "Size", "Position", "AnchorPoint", "Rotation", "BackgroundTransparency", "BackgroundColor3", "BorderSizePixel", "Text", "TextColor3", "TextTransparency", "TextStrokeTransparency", "TextScaled", "TextSize", "TextWrapped", "TextXAlignment", "TextYAlignment", "FontFace" },
	ProximityPrompt = { "ActionText", "ObjectText", "KeyboardKeyCode", "GamepadKeyCode", "HoldDuration", "MaxActivationDistance", "RequiresLineOfSight", "Enabled", "Style", "Exclusivity", "ClickablePrompt", "UIOffset" },
}
local function propsFor(inst)
	local list = {}
	if inst:IsA("BasePart") then for _, p in ipairs(BASE) do table.insert(list, p) end end
	if inst:IsA("SpotLight") or inst:IsA("SurfaceLight") then for _, p in ipairs(LIGHT) do table.insert(list, p) end end
	local extra = PROPS[inst.ClassName]
	assert(extra, "unhandled class " .. inst.ClassName .. " at " .. inst:GetFullName())
	for _, p in ipairs(extra) do table.insert(list, p) end
	return list
end

local out = {}
local function emit(s) table.insert(out, s) end
local ids, n = {}, 0
local refs = {}

local function walk(inst, parentId)
	n += 1
	local id = n
	ids[inst] = id
	local parts = { `Name={val(inst.Name)}` }
	for _, p in ipairs(propsFor(inst)) do
		table.insert(parts, `{p}={val((inst :: any)[p])}`)
	end
	emit(`I[{id}]=N({val(inst.ClassName)},{parentId and ("I[" .. parentId .. "]") or "nil"},\{{table.concat(parts, ",")}})`)
	for k, v in pairs(inst:GetAttributes()) do emit(`I[{id}]:SetAttribute({val(k)},{val(v)})`) end
	for _, t in ipairs(CS:GetTags(inst)) do emit(`CS:AddTag(I[{id}],{val(t)})`) end
	if inst:IsA("Model") and inst.PrimaryPart then table.insert(refs, { id, "PrimaryPart", inst.PrimaryPart }) end
	if inst:IsA("SurfaceGui") and inst.Adornee then table.insert(refs, { id, "Adornee", inst.Adornee }) end
	for _, c in ipairs(inst:GetChildren()) do walk(c, id) end
end

emit("--!nocheck")
emit("-- UNSEALED M2 facility rebuild script. GENERATED read-only from the live Studio session on 2026-12-07")
emit("-- (placeId 123215732655467). Not Rojo-managed; never sync it into the place.")
emit("-- Use: restore the place from places/UNSEALED_M2_BEFORE.rbxl, then run this whole file once in Studio Edit mode")
emit("-- (Command Bar, or MCP execute_luau). It refuses to run if Workspace.Facility exists.")
emit("-- It creates Workspace.Facility and applies the M2 Lighting baseline (Sky untouched).")
emit("-- It does NOT delete the pre-M2 Workspace.SpawnLocation or Workspace.M1TestArea; delete those by hand afterwards")
emit("-- (PlayerSpawn and SecurityTerminal are recreated inside Facility.Markers / SecurityAntechamber.Props).")
emit("assert(not workspace:FindFirstChild(\"Facility\"), \"Workspace.Facility already exists; aborting\")")
emit("local CS = game:GetService(\"CollectionService\")")
emit("local V, C, CF = Vector3.new, Color3.new, CFrame.new")
emit("local I = {}")
emit("local function N(class, parent, props)")
emit("\tlocal o = Instance.new(class)")
emit("\tfor k, v in pairs(props) do")
emit("\t\to[k] = v")
emit("\tend")
emit("\tif parent then")
emit("\t\to.Parent = parent")
emit("\tend")
emit("\treturn o")
emit("end")
walk(workspace.Facility, nil)
for _, r in ipairs(refs) do
	assert(ids[r[3]], "ref outside Facility: " .. r[3]:GetFullName())
	emit(`I[{r[1]}].{r[2]}=I[{ids[r[3]]}]`)
end
emit("I[1].Parent = workspace")
emit("-- Lighting baseline")
local LP = { "LightingStyle", "PrioritizeLightingQuality", "Ambient", "OutdoorAmbient", "Brightness", "ClockTime", "GeographicLatitude", "EnvironmentDiffuseScale", "EnvironmentSpecularScale", "ExposureCompensation", "GlobalShadows", "ShadowSoftness", "ColorShift_Top", "ColorShift_Bottom", "FogColor", "FogStart", "FogEnd" }
emit("local Lt = game:GetService(\"Lighting\")")
for _, p in ipairs(LP) do emit(`Lt.{p}={val((L :: any)[p])}`) end
local EFFECTS = {
	SunRaysEffect = { "Enabled", "Intensity", "Spread" },
	Atmosphere = { "Density", "Offset", "Color", "Decay", "Glare", "Haze" },
	BloomEffect = { "Enabled", "Intensity", "Size", "Threshold" },
	DepthOfFieldEffect = { "Enabled", "FarIntensity", "FocusDistance", "InFocusRadius", "NearIntensity" },
	ColorCorrectionEffect = { "Enabled", "Brightness", "Contrast", "Saturation", "TintColor" },
}
for _, e in ipairs(L:GetChildren()) do
	local list = EFFECTS[e.ClassName]
	if list then
		emit(`do`)
		emit(`\tlocal e = Lt:FindFirstChild({val(e.Name)}) or N({val(e.ClassName)}, Lt, \{Name={val(e.Name)}})`)
		for _, p in ipairs(list) do emit(`\te.{p}={val((e :: any)[p])}`) end
		emit("end")
	end
end
emit(`print("[UNSEALED] M2 facility rebuilt: {n} instances")`)

local text = table.concat(out, "\n") .. "\n"
return "<<BEGIN " .. SLICE .. ">>" .. string.sub(text, (SLICE - 1) * SIZE + 1, SLICE * SIZE) .. "<<END " .. #text .. ">>"
```

Result: output too large for the MCP response (54,874 characters, 259 lines); it was read from a temporary local file that is not kept.
