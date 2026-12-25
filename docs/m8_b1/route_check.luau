-- M8-B1 checks for the blockout. Studio MCP execute_luau, Edit mode, Studio window NOT minimised. Read-only except door
-- states and temporary "TmpBlock" parts. Paste SETUP first, then ONE check per call, one call at a time: checks change the
-- doors, so two running together give invalid results (that happened on 2026-12-23). About 30 paths per second at best;
-- keep a call under about 90 s.
-- #080 layout. For #079 the points dining, bedroom, memory, landingUp, gallery, galleryE and serviceFoot do not apply.
-- The navigation mesh gets unreliable after many rebuilds in one session (false failures): use a fresh Studio session, build
-- once, wait 4 s. The copy must be named UNSEALED_M8_WORKING*, or the build script refuses to run.

-- SETUP ----------------------------------------------------------------------------------------------------------------
local PS = game:GetService("PathfindingService")
_G.S = { -- floor points {x, floorY, z}
	road = { 0, -36, 226 }, forecourt = { 0, -36, 176 }, gate = { -10, -36, 150 }, locker = { 12, -36, 157 },
	yard = { 0, -36, 120 }, yardE = { 36, -36, 90 }, alley = { -34, -36, 104 }, shed = { 5, -36, 99 },
	genHall = { 70, -36, 86 }, genN = { 62, -36, 71 }, cabin = { 95, -27, 70 }, workshop = { 76, -36, 98 },
	fuel = { 60, -36, 95 }, head = { 0, -36, 30 }, hut = { -58, -36, 38 }, relay = { -74, -36, 38 },
	hall = { -70, -36, 103 }, parlour = { -76, -36, 121 }, kitchen = { -104, -36, 90 }, dining = { -78, -36, 90 },
	passage = { -89, -36, 92 }, bedroom = { -70, -24, 90 }, memory = { -72, -24, 121 }, landingUp = { -89, -24, 92 },
	gallery = { -72, -24, 106.5 }, galleryE = { -60.5, -24, 104 }, garden = { -100, -36, 146 }, serviceFoot = { -64, -36, 72 },
	workroom = { -106, -36, 127 }, cellar = { -104, -48, 90 }, store = { -90, -48, 90 },
	ringW = { -125, -36, 120 }, ringS = { -80, -36, 136 }, terrace = { -60, -28, -50 }, terraceW = { -140, -28, -30 },
	behindWall = { -76, -28, -88 }, stairTop = { -97, -28, -44 }, lane = { 61, -36, 45 }, culvert = { 50, -48, 150 },
	landing = { 0, -100, -8 }, cage = { 4, -100, 12 }, corridor = { 0, -100, -42 }, junction = { -8, -100, -84 },
	ante = { 0, -100, -130 }, power = { -50, -100, -85 }, tunnel = { -57, -100, -118 }, horn = { -108, -100, -98 },
	catwalk = { -127, -90, -130 }, silent = { -99, -100, -73 }, link = { -116, -100, -80 }, lobby = { -107, -100, -61 },
	work = { -60, -100, -48 }, alcove = { -73, -100, -43 }, pass = { -30, -100, -20 }, archive = { 45, -100, -55 },
	stairLow = { -97, -100, -48 },
}
_G.setState = function(column) -- same rule as the walk guide's Command Bar line; "Broadcast" goes on top of an escape state
	for _, d in workspace.M8Blockout.Doors:GetChildren() do
		local v = d:GetAttribute(column)
		if v then
			local solid = (v == "shut") ~= (d:GetAttribute("Invert") == true)
			d.Transparency, d.CanCollide, d.CanQuery = solid and 0 or 0.8, solid, solid
		end
	end
	task.wait(2.5) -- navigation mesh
end
_G.force = function(names, shut)
	for _, n in names do
		workspace.M8Blockout.Doors[n].CanCollide = shut
	end
	task.wait(2)
end
_G.path = function(a, b, agent) -- agent "player" or "monster" (Listener size; Mourner stand-in)
	local m = agent == "monster"
	local P = PS:CreatePath({ AgentRadius = m and 2.5 or 1.5, AgentHeight = m and 9 or 5, AgentCanJump = false })
	local function at(p) return Vector3.new(p[1], p[2] + 2, p[3]) end
	local ok = pcall(function() P:ComputeAsync(at(_G.S[a]), at(_G.S[b])) end)
	return ok and P.Status == Enum.PathStatus.Success, P
end
_G.missed = function(agent, from, wantSurface, wantUnder) -- names NOT reached
	local no = {}
	for k, p in _G.S do
		local under = p[2] < -80
		if k ~= from and ((under and wantUnder) or (not under and wantSurface)) and not _G.path(from, k, agent) then
			table.insert(no, k)
		end
	end
	table.sort(no)
	return #no == 0 and "none missed" or table.concat(no, ",")
end

-- _G.fp() fingerprint; _G.scan() surface tops; _G.climb(H, starts, seconds) climbing search; _G.sum(result) what it reached.
_G.fp=function()
 local rows={}
 for _,x in workspace:GetDescendants() do if x~=workspace.Terrain and not x:IsA("Camera") then
  local s=x:GetFullName()..x.ClassName
  if x:IsA("BasePart") then s..=tostring(x.CFrame)..tostring(x.Size)..x.Transparency..tostring(x.CanCollide)..tostring(x.CanQuery)..tostring(x.CanTouch)..tostring(x.Color)..x.Material.Name..tostring(x.CastShadow) end
  if x:IsA("SpawnLocation") then s..=tostring(x.Enabled) end
  if x:IsA("Light") then s..=x.Brightness..x.Range..tostring(x.Enabled)..tostring(x.Color) end
  local at={} for k,v in x:GetAttributes() do table.insert(at,k..tostring(v)) end table.sort(at)
  table.insert(rows,s..table.concat(at)) end end
 table.sort(rows) local str=table.concat(rows,"\n") local a,b=1,0
 for i=1,#str do a=(a+string.byte(str,i))%65521 b=(b+a)%65521 end
 return #rows.." "..string.format("%04x%04x",b,a) end
_G.scan=function()
 _G.setState("Exploration")
 local rp=RaycastParams.new() rp.FilterType=Enum.RaycastFilterType.Include rp.FilterDescendantsInstances={workspace.M8Blockout} rp.RespectCanCollide=true
 local op=OverlapParams.new() op.FilterType=Enum.RaycastFilterType.Include op.FilterDescendantsInstances={workspace.M8Blockout} op.RespectCanCollide=true
 local N,cols,n={}, {},0
 for x=-152,105 do for z=-94,247 do
  local y=40 local px,pz=x+.5,z+.5
  for _=1,10 do
   local r=workspace:Raycast(Vector3.new(px,y,pz),Vector3.new(0,-60-y,0),rp)
   if not r or r.Position.Y<-50 then break end
   local top=r.Position.Y
   if r.Normal.Y>0.6 and not workspace:Raycast(Vector3.new(px,top+.05,pz),Vector3.new(0,4.5,0),rp) then n+=1 N[n]={px,top,pz,r.Instance.Name} local k=x*1000+z cols[k]=cols[k] or {} table.insert(cols[k],n) end
   local found
   for d=1,50 do if #workspace:GetPartBoundsInBox(CFrame.new(px,top-d,pz),Vector3.new(.05,.05,.05),op)==0 then found=top-d break end end
   if not found or found<-48 then break end y=found
  end end if x%6==0 then task.wait() end end
 _G.N,_G.cols=N,cols
 _G.st={} _G.gy={}
 for i,p in N do if p[3]>165 and p[3]<189 and math.abs(p[2]+36)<.1 and math.abs(p[1])<49 then table.insert(_G.st,i) end
  if p[3]>100 and p[3]<103 and math.abs(p[1]+15)<3 and math.abs(p[2]+36)<.1 then table.insert(_G.gy,i) end end
 return n end
_G.climb=function(H, starts, budget)
 local N,cols=_G.N,_G.cols
 local rp=RaycastParams.new() rp.FilterType=Enum.RaycastFilterType.Include rp.FilterDescendantsInstances={workspace.M8Blockout} rp.RespectCanCollide=true
 local g=196.2 local maxR=24
 local offs={} for dx=-maxR,maxR do for dz=-maxR,maxR do local d=math.sqrt(dx*dx+dz*dz) if d>0 and d<=maxR then table.insert(offs,{dx*1000+dz,d}) end end end
 table.sort(offs,function(a,b) return a[2]<b[2] end)
 local from={} local q={} for _,i in starts do from[i]=0 table.insert(q,i) end
 local V=Vector3.new
 local function clear(A,B,h)
  local a,b=V(A[1],h,A[3]),V(B[1],h,B[3])
  return not workspace:Raycast(a,b-a,rp) and not workspace:Raycast(a+V(0,4.2,0),b-a,rp) and not workspace:Raycast(V(A[1],A[2]+.1,A[3]),V(0,h+4.2-A[2],0),rp) and not workspace:Raycast(b,V(0,B[2]+.15-h,0),rp)
 end
 local head=1 local t0=os.clock() local last=t0
 while head<=#q do
  local i=q[head] head+=1 local A=N[i] local base=(math.floor(A[1]))*1000+math.floor(A[3])
  for _,o in offs do
   local c=cols[base+o[1]]
   if c then for _,j in c do if not from[j] then local B=N[j]
     local rise=B[2]-A[2]
     if rise<=H then
      local R=20*(.271+math.sqrt(2*(H-rise)/g))+1
      if o[2]<=R and (clear(A,B,math.max(A[2],B[2])+.6) or clear(A,B,A[2]+H+.1)) then from[j]=i table.insert(q,j) end
     end end end end
  end
  if os.clock()-last>.2 then task.wait() last=os.clock() end
  if os.clock()-t0>budget then return from,#q,"TIMEOUT "..head end
 end
 return from,#q,"done"
end
_G.sum=function(f)
 local o={road=0,lipFence=0,overForecourt=0,workroom=0,stairHouse=0,lane=0,culvert=0,loft=0,houseRoof=0,towerTop=0,terrace=0,outside=0} local ex={}
 for i in f do local p=_G.N[i] local x,y,z=p[1],p[2],p[3] local function a(k) o[k]+=1 if not ex[k] then ex[k]=i end end
  if z>194 then a"road" elseif z>=190 then a"lipFence" elseif z>165 and y>-30 then a"overForecourt" end
  if x>-119 and x<-94 and z>112 and z<131 and y<-30 then a"workroom" end
  if x>-120 and x<-94 and z>-54 and z<-34 and y<-26 then a"stairHouse" end
  if x>19 and x<66 and z>10 and z<61 and y<-34 and (z<20 or x>56) then a"lane" end
  if y<-40 and x>22 then a"culvert" end
  if x>-94 and x<-84 and z>111 and z<131 and y>-25 and y<-15 then a"loft" end
  if x>-121 and x<-54 and z>66 and z<133 and y>-24 and p[4]~="Floor" and p[4]~="Landing" then a"houseRoof" end
  if y>-5 and math.abs(x)<10 then a"towerTop" end
  if y<-20 and x>-64 and x<-52 and z>143 and z<163 then a"outside" end
  if y<-26 and y>-29 and z<-10 then a"terrace" end
 end
 for k,i in ex do local ch={} while i and i~=0 and #ch<12 do local p=_G.N[i] table.insert(ch,("%s %.0f,%.0f,%.0f"):format(p[4],p[1],p[2]+36,p[3])) i=f[i] end if k=="road" or k=="lipFence" or k=="workroom" or k=="loft" or k=="stairHouse" or k=="overForecourt" or k=="outside" then o[k.."Chain"]=table.concat(ch," < ") end end
 return o end
return "ready"

-- CHECK example: _G.setState("Exploration") return _G.missed("player", "gate", true, true)

-- CHOKE POINTS: put an anchored 8-high part named TmpBlock over one room, wait 1.2 s, _G.path(...), destroy it. ------------

-- FINGERPRINT of Workspace (before the build: 1435 rows, 0cda4880). After REVERT it must match again. ----------------------
-- rows = for every descendant except Terrain and Camera: GetFullName()..ClassName, and
--   BasePart: ..tostring(CFrame)..tostring(Size)..Transparency..tostring(CanCollide)..tostring(CanQuery)..tostring(CanTouch)
--     ..tostring(Color)..Material.Name..tostring(CastShadow); SpawnLocation: ..tostring(Enabled);
--   Light: ..Brightness..Range..tostring(Enabled)..tostring(Color); then the sorted attributes key..tostring(value) joined.
-- table.sort(rows), join with "\n", then: a, b = 1, 0; per byte a = (a + byte) % 65521, b = (b + a) % 65521; "%04x%04x" of b, a.

-- VAULT in Edit mode: the game code owns the door, so open it for escape checks and close it again afterwards. ------------
-- local d = workspace.Facility.Rooms.VaultChamber.Props.VaultDoor; d.Disc.CanCollide = false; d.Plug.CanCollide = false
-- Extra points: vault = { 0, -100, -200 }.

-- CLIMBING SEARCH: _G.scan(), then local f, n, s = _G.climb(22.8, _G.gy, 60) return _G.sum(f), s. One height per call. ------
-- Nodes: every surface top with 4.5 headroom on a 1-stud grid. Starts: _G.gy yard, _G.st forecourt. Edge from A to B if the
-- rise is <= H, the distance <= 20 * (0.271 + sqrt(2 * (H - rise) / 196.2)) + 1, and feet and head rays are clear at landing or
-- apex height. H = 7.2, 12.4, 17.6, 22.8 for one to four stacked players (measured in C1a.6: really 10.5, 14.6, 18.7, 22.8, so
-- only the last of these four checks counts, and it covers all of them). road, lipFence, outside, loft, stairHouse must be 0;
-- workroom must be 0 in Exploration. scan() sets Exploration: do NOT switch to Test before climb(), the outer gate is open there.
-- Known false reading: ResidenceRoof.Ceiling at H 17.6, through a gap about 0.1 high (rays have no width).
-- Rerun it after any change to roofs, outer walls, fence, snowbank or tall furniture.
