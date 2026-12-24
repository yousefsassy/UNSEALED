-- B2.0 prototype ride. Driven by ServerStorage.ProtoLift:Invoke(verb, arg).
local Players, RunService, SS = game:GetService("Players"), game:GetService("RunService"), game:GetService("ServerStorage")
local P = workspace:WaitForChild("M8ChapterProto")
local seal = workspace.M8Blockout.Doors.Seal
local OFF = Vector3.new(0, 64, 0)
local BASE = { Bottom = -100, Top = -36 }
local BOARD, RIDE = 5, 8
local items = Instance.new("Folder"); items.Name = "Items"; items.Parent = P
local S = { at = "Top", mode = "Idle", token = 0 }
local log = {}
local function say(s) table.insert(log, ("%.2f %s"):format(workspace:GetServerTimeNow() % 1000, s)) end
local function living(p)
	local c = p.Character
	local h = c and c:FindFirstChildOfClass("Humanoid")
	local r = c and c:FindFirstChild("HumanoidRootPart")
	if h and r and h.Health > 0 then return c, r end
	return nil
end
local function inside(pos, at)
	local y = BASE[at]
	return math.abs(pos.X) <= 9.3 and pos.Z >= 2.7 and pos.Z <= 21.3 and pos.Y > y and pos.Y < y + 15
end
local function show(folder, name, on)
	for _, x in folder:GetDescendants() do
		if x:IsA("BasePart") and x.Name == name then
			x.Transparency = on and x:GetAttribute("T") or 1
			x.CanCollide = on and x:GetAttribute("C") or false
			x.CanQuery = x.CanCollide
		end
	end
end
local function apply()
	local moving = S.mode == "Moving"
	local upper = S.at == "Top" or moving -- the upper car exists while it is up, and for the whole ride
	for _, x in P.Upper:GetDescendants() do
		if x:IsA("BasePart") then
			x.Transparency = upper and x:GetAttribute("T") or 1
			x.CanCollide = upper and x:GetAttribute("C") or false
			x.CanQuery = x.CanCollide
		elseif x:IsA("Light") then x.Enabled = upper end
	end
	for _, x in P.Upper.Shroud:GetChildren() do x.Transparency = moving and 0 or 1 end
	for _, x in P.Lower.Shroud:GetChildren() do x.Transparency = moving and 0 or 1 end
	local topOpen = S.at == "Top" and not moving
	show(P.Upper, "SouthGate", upper and not topOpen)
	show(P.Upper, "SouthGatePanel", upper and not topOpen)
	show(P.Lower, "NorthGate", not (S.at == "Bottom" and not moving))
	seal.Transparency = upper and 1 or 0
	seal.CanCollide, seal.CanQuery = not upper, not upper
	P:SetAttribute("Mode", S.mode); P:SetAttribute("At", S.at)
end
local function connected() local n = {} for _, p in Players:GetPlayers() do if living(p) then table.insert(n, p) end end return n end
local function missing(at)
	local m = {}
	for _, p in connected() do local _, r = living(p); if not inside(r.Position, at) then table.insert(m, p.Name) end end
	return m
end
local function move(p, sign)
	local c, r = living(p)
	if not c then return "dead" end
	if SS:GetAttribute("ProtoMove") == "Root" then r.CFrame += OFF * sign else c:PivotTo(c:GetPivot() + OFF * sign) end
	return "moved"
end
local function step()
	local now = workspace:GetServerTimeNow()
	if S.mode == "Boarding" then
		local m = missing(S.at)
		if #m > 0 then S.mode = "Idle"; say("cancelled: " .. table.concat(m, ",")); apply(); return end
		if now >= S.deadline then
			S.pass = connected(); S.dest = S.at == "Top" and "Bottom" or "Top"
			local ride = SS:GetAttribute("ProtoRide") or RIDE
			S.mode, S.swapAt, S.arriveAt, S.swapped = "Moving", now + ride / 2, now + ride, false
			S.token += 1
			for _, p in S.pass do p:SetAttribute("Ride", S.token) end
			if SS:GetAttribute("ProtoStream") then
				for _, p in S.pass do task.spawn(function() pcall(p.RequestStreamAroundAsync, p, Vector3.new(0, BASE[S.dest] + 4, 12), 4) end) end
			end
			P:SetAttribute("Move", SS:GetAttribute("ProtoMove") or "Hold"); P:SetAttribute("Dir", S.dest == "Top" and 1 or -1); P:SetAttribute("SwapAt", S.swapAt); P:SetAttribute("Token", S.token)
			say(("commit %s -> %s with %d"):format(S.at, S.dest, #S.pass)); apply()
		end
	elseif S.mode == "Moving" then
		-- "Client" mode: each passenger shifts itself at SwapAt; after the grace period the server moves whoever did not
		local grace = SS:GetAttribute("ProtoMove") == "Client" and 1.7 or 0
		if not S.swapped and now >= S.swapAt + grace then
			S.swapped = true
			local sign, alive = S.dest == "Top" and 1 or -1, 0
			for _, p in S.pass do
				if p.Parent and living(p) then
					local _, r = living(p)
					if grace > 0 and inside(r.Position, S.dest) then alive += 1; say(p.Name .. " shifted itself") elseif inside(r.Position, S.at) then alive += 1; say(p.Name .. " by server: " .. move(p, sign)) else say(p.Name .. " NOT INSIDE at swap") end
				else say(p.Name .. " gone at swap") end
			end
			if alive > 0 then
				for _, x in items:GetChildren() do if inside(x.Position, S.at) then x.CFrame += OFF * sign; say("item moved") end end
			end
			if alive == 0 then S.mode = "Idle"; say("no living passenger: back to " .. S.at); apply(); return end
		elseif S.swapped and now >= S.arriveAt then
			local ok, alive = true, 0
			for _, p in S.pass do
				local _, r = living(p)
				if r then alive += 1; if not inside(r.Position, S.dest) then ok = false; say(p.Name .. " OUTSIDE at arrival " .. tostring(r.Position)) end end
			end
			if alive == 0 then say("nobody alive at arrival: back to " .. S.at) else S.at = S.dest; say("arrived " .. S.at .. " alive " .. alive .. " ok " .. tostring(ok)) end
			S.mode = "Idle"; apply()
		end
	end
end
RunService.Heartbeat:Connect(step)
apply()
local f = Instance.new("BindableFunction"); f.Name = "ProtoLift"
f.OnInvoke = function(verb, arg)
	if verb == "Lever" then
		if S.mode ~= "Idle" then return "busy" end
		local m = missing(S.at)
		if #m > 0 then return "refused: " .. table.concat(m, ",") end
		if #connected() == 0 then return "refused: nobody" end
		S.mode, S.deadline = "Boarding", workspace:GetServerTimeNow() + (arg or BOARD); apply(); return "boarding"
	elseif verb == "Set" then S.at, S.mode = arg, "Idle"; apply(); return "set"
	elseif verb == "Case" then -- a visible case welded to a player's back, as the evidence will be worn
		local c, r = living(arg)
		local k = Instance.new("Part"); k.Name, k.Size, k.CanCollide, k.CanQuery, k.Massless, k.Color = "ProtoCase", Vector3.new(1.4, 1, 0.5), false, false, true, Color3.fromHex("b08a3c")
		k.CFrame = r.CFrame * CFrame.new(0, 0, 0.9)
		local w = Instance.new("WeldConstraint"); w.Part0, w.Part1 = r, k; w.Parent = k; k.Parent = c
		return "case on " .. arg.Name
	elseif verb == "Item" then
		local k = Instance.new("Part"); k.Name, k.Anchored, k.Size, k.Position, k.CanCollide = "Dropped", true, Vector3.new(1, 1, 1), arg, false; k.Parent = items
		return "item"
	elseif verb == "Items" then local t = {} for _, x in items:GetChildren() do table.insert(t, tostring(x.Position)) end return table.concat(t, " | ")
	elseif verb == "Refuse" then P:SetAttribute("Refuse", arg); return "refuse " .. tostring(arg)
	elseif verb == "State" then return S.at .. " " .. S.mode
	elseif verb == "Log" then local t = table.concat(log, "\n"); if arg then table.clear(log) end; return t end
	return "?"
end
f.Parent = SS
