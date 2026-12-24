-- B2.0 prototype recorder: every rendered frame, then a summary around each 64-stud step.
local Players, RunService, RS = game:GetService("Players"), game:GetService("RunService"), game:GetService("ReplicatedStorage")
local me = Players.LocalPlayer
local rows, on = {}, false
local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Exclude
local drive, jumps = "Still", 0
local done, held = 0, 0
RunService:BindToRenderStep("ProtoShift", Enum.RenderPriority.Camera.Value - 1, function()
	local P = workspace:FindFirstChild("M8ChapterProto")
	local token = P and P:GetAttribute("Token")
	if not token or token == done or me:GetAttribute("Ride") ~= token or P:GetAttribute("Refuse") == me.Name then return end
	if P:GetAttribute("Move") ~= "Client" or workspace:GetServerTimeNow() < P:GetAttribute("SwapAt") then return end
	done = token
	local c = me.Character; local h = c and c:FindFirstChildOfClass("Humanoid"); local r = c and c:FindFirstChild("HumanoidRootPart")
	if h and r and h.Health > 0 then r.CFrame += Vector3.new(0, 64 * P:GetAttribute("Dir"), 0) end
end)
-- Co-passengers shift at the same instant on their own machines, but their update arrives later. Until then draw them on
-- the level they are on. Display only: the next network update overwrites it.
local BASE, rel, fixed = { [-1] = -100, [1] = -36 }, {}, 0
RunService:BindToRenderStep("ProtoMates", Enum.RenderPriority.Camera.Value - 1, function()
	local P = workspace:FindFirstChild("M8ChapterProto")
	local token = P and P:GetAttribute("Token")
	local mine = me.Character and me.Character:FindFirstChild("HumanoidRootPart")
	if not token or not mine then return end
	local late = workspace:GetServerTimeNow() - P:GetAttribute("SwapAt")
	local dir = P:GetAttribute("Dir")
	for _, p in Players:GetPlayers() do
		local r = p ~= me and p:GetAttribute("Ride") == token and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
		if not r then continue end
		local y = r.Position.Y - BASE[dir]
		if late < 0 or done ~= token then
			rel[p] = nil
		elseif late < 3 and (y < -2 or y > 16) then
			local from = r.Position.Y - BASE[-dir]
			if from > -2 and from < 16 then r.CFrame += Vector3.new(0, 64 * dir, 0) elseif rel[p] then r.CFrame = rel[p] end
			fixed += 1
		end
		if done == token then rel[p] = r.CFrame end
	end
end)
RunService:BindToRenderStep("ProtoDrive", Enum.RenderPriority.Last.Value, function()
	local c = me.Character; local h = c and c:FindFirstChildOfClass("Humanoid")
	if not h then return end
	local a = os.clock() * 1.4
	if drive == "Walk" or drive == "Jump" then h:Move(Vector3.new(math.cos(a), 0, math.sin(a)), false) end
	if drive == "Jump" then h.Jump = true end
	-- "Hold": the lift jolts. No new jump shortly before the move, no steps right before it, until the move has arrived
	local P = workspace:FindFirstChild("M8ChapterProto")
	local token = P and P:GetAttribute("Token")
	if token and me:GetAttribute("Ride") == token and P:GetAttribute("Move") == "Hold" then
		local left, y = P:GetAttribute("SwapAt") - workspace:GetServerTimeNow(), c.PrimaryPart and c.PrimaryPart.Position.Y or 0
		local arrived = (y > -60) == (P:GetAttribute("Dir") > 0)
		if left < 1.5 and left > -2 and not arrived then
			h.Jump = false
			if left < 0.6 then h:Move(Vector3.zero, false); held += 1 end
		end
	end
	if drive ~= "Still" then local cam = workspace.CurrentCamera; cam.CFrame *= CFrame.Angles(0, 0.02, 0) end
end)
local function watch(c) local h = c:WaitForChild("Humanoid"); h.StateChanged:Connect(function(_, s) if s == Enum.HumanoidStateType.Jumping then jumps += 1 end end) end
if me.Character then watch(me.Character) end
me.CharacterAdded:Connect(watch)
RunService:BindToRenderStep("ProtoRec", Enum.RenderPriority.Last.Value + 10, function(dt)
	if not on then return end
	local c = me.Character; local r = c and c:FindFirstChild("HumanoidRootPart")
	if not r then table.insert(rows, { dt = dt }) return end
	local mate
	local ex = { c }
	for _, p in Players:GetPlayers() do
		if p ~= me and p.Character then
			table.insert(ex, p.Character)
			local q = p.Character:FindFirstChild("HumanoidRootPart"); if q then mate = q.Position end
		end
	end
	rp.FilterDescendantsInstances = ex
	local cam = workspace.CurrentCamera.CFrame
	local hit = workspace:Raycast(r.Position, Vector3.new(0, -12, 0), rp)
	local prop = c:FindFirstChild("ProtoCase")
	table.insert(rows, { dt = dt, p = r.Position, look = cam.LookVector, body = r.CFrame.LookVector, cam = cam.Position, mate = mate, floor = hit and hit.Distance or -1,
		v = r.AssemblyLinearVelocity, prop = prop and (prop.Position - r.Position) or nil })
end)
local function v3(v) return ("%.2f,%.2f,%.2f"):format(v.X, v.Y, v.Z) end
local f = Instance.new("BindableFunction"); f.Name = "ProtoRec"
f.OnInvoke = function(verb, arg)
	if verb == "Drive" then drive = arg; jumps = 0; return arg end
	if verb == "Start" then table.clear(rows); on = true; return "on" end
	on = false
	local out, n = {}, #rows
	local tot, worst = 0, 0
	for _, x in rows do tot += x.dt; worst = math.max(worst, x.dt) end
	table.insert(out, ("frames %d mean %.1f ms worst %.1f ms"):format(n, tot / math.max(n, 1) * 1000, worst * 1000))
	local up = workspace:FindFirstChild("M8ChapterProto") and workspace.M8ChapterProto:FindFirstChild("Upper")
	table.insert(out, ("jumps %d, frames held %d, co-passenger frames corrected %d"):format(jumps, held, fixed)); held = 0; fixed = 0
	table.insert(out, ("upper car parts on client %d"):format(up and #up:GetDescendants() or 0))
	for i = 2, n do
		local a, b = rows[i - 1], rows[i]
		if a.p and b.p and math.abs(b.p.Y - a.p.Y) > 30 then
			local s = Vector3.new(0, b.p.Y > a.p.Y and 64 or -64, 0)
			local camLag = -1
			for k = 0, 10 do local q = rows[i + k]; if q and q.cam and math.abs(q.cam.Y - a.cam.Y) > 30 then camLag = k break end end
			local deg = math.deg(math.acos(math.clamp(a.look:Dot(b.look), -1, 1)))
			local bodyDeg = math.deg(math.acos(math.clamp(a.body:Dot(b.body), -1, 1)))
			local maxDrift, nofloor, mateMax, mateFrames, after = 0, 0, 0, 0, 0
			local rel = a.mate and (a.mate - a.p)
			for k = i - 5, math.min(n, i + 90) do
				local q = rows[k]
				if q and q.p then
					if q.floor < 0 or q.floor > 11 then nofloor += 1; if nofloor == 1 then table.insert(out, ("  first frame without floor: %+d at %s dist %.1f"):format(k - i, v3(q.p), q.floor)) end end
					if k >= i then after = math.max(after, math.abs((q.p.Y - s.Y) - a.p.Y)) end
					if rel and q.mate then local d = ((q.mate - q.p) - rel).Y; if math.abs(d) > 20 then mateFrames += q.dt * 1000 end; mateMax = math.max(mateMax, math.abs(d)) end
				end
			end
			table.insert(out, ("STEP frame %d dt %.1f ms: residual %s | camera %d frames later, residual %s, turn %.3f deg | body turn %.3f deg"):format(i, b.dt * 1000, v3(b.p - a.p - s), camLag, v3((rows[i + math.max(camLag, 0)].cam - a.cam) - s), deg, bodyDeg))
			table.insert(out, ("  velocity before %s after %s | max height change next 90 frames %.2f | frames without floor %d | mate on the other level for %d ms, max %.1f"):format(v3(a.v), v3(b.v), after, nofloor, mateFrames, mateMax))
			if a.prop then table.insert(out, "  carried prop offset before " .. v3(a.prop) .. " after " .. (b.prop and v3(b.prop) or "gone")) end
		end
	end
	return table.concat(out, "\n")
end
f.Parent = RS
