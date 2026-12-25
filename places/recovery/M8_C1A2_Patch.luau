-- M8-C1a step 2, "The Duet" (#094), S2.0 and S2.1: what the place needs for it. Placeholder shapes, no final art.
--   S2.0  a pane in both parlour windows; the set table in the dining room's north-east corner, its chair on the other side
--   S2.1  M8Chapter.Duet instead of the stand-ins `duet` and `hisCall`: the sender and its repeat switch in the hut; the
--         piano, its score and the receiver with four lamps in the parlour. PianoService runs them. The blockout's notes to
--         ourselves in and before the house are hidden: some give her scenes away.
-- Edit mode, on a UNSEALED_M8_WORKING*.rbxl file only, Rojo disconnected. Run it after M8_Blockout, M8_Perch_Patch,
-- M8_B2_Patch and M8_C1A_Patch, and again after every rerun of one of them (they stay as they are). It may run twice.
-- REVERT = true puts everything back as those four leave it.
local REVERT = false

local blockout, site = workspace:FindFirstChild("M8Blockout"), workspace:FindFirstChild("M8Chapter")
local night = game:GetService("ServerStorage"):FindFirstChild("M8Night")
assert(game.PlaceId == 0 and blockout and site and night, "M8_C1A2: wrong place")
assert(string.find(game.Name, "UNSEALED", 1, true), "M8_C1A2: wrong place") -- Rojo may rename the open place

local V = Vector3.new
local G = -36
local home, chair = blockout.Residence, night.Things.Chair

local function smooth(part)
	part.Anchored, part.CanTouch = true, false
	part.TopSurface, part.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	return part
end

local function prop(parent, name, size, cframe, color)
	local new = smooth(Instance.new("Part"))
	new.Name, new.Size, new.CFrame, new.Color = name, size, cframe, Color3.fromHex(color)
	new.CanCollide, new.CastShadow, new.Material = false, false, Enum.Material.Metal
	new.Parent = parent
	return new
end

-- As M8_B2_Patch's `step`: a plate with a prompt, facing where the player stands.
local function step(parent, name, at, toward, color, action, object, hold)
	local new = prop(parent, name, V(0.9, 0.9, 0.4), CFrame.lookAt(at, V(toward.X, at.Y, toward.Z)), color)
	local point = Instance.new("Attachment")
	point.Position = V(0, 0, -0.25)
	point.Parent = new
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText, prompt.ObjectText, prompt.HoldDuration = action, object, hold
	prompt.MaxActivationDistance, prompt.RequiresLineOfSight = 8, true
	prompt.Parent = point
	return new
end

local function clear(parent, name)
	local old = parent:FindFirstChild(name)
	if old then
		old:Destroy()
	end
end

local function dining(size, at, seat, out, tidy)
	home.SetTable.Size, home.SetTable.CFrame = size, CFrame.new(at)
	chair.Seat.CFrame = CFrame.new(seat)
	chair.Back.CFrame = CFrame.new(seat + V(out * 0.75, 1.4, 0))
	chair.Legs.CFrame = CFrame.new(seat - V(0, 1.07, 0))
	chair:SetAttribute("Tidy", CFrame.new(tidy)) -- under the edge of the table
end

clear(home, "Window1")
clear(home, "Window2")
clear(site, "Duet")
for _, marker in blockout.Markers:GetChildren() do
	local at = marker.Position
	if at.Y > -60 and at.X > -125 and at.X < -47 and at.Z > 74 and at.Z < 152 then
		marker.Transparency = if REVERT then 0 else 1
		marker:FindFirstChildWhichIsA("BillboardGui").Enabled = REVERT
	end
end
blockout.Doors.WorkroomMain:FindFirstChildWhichIsA("BillboardGui").Enabled = REVERT -- "she unlocks it at recognition"

if REVERT then
	dining(V(8, 3, 6), V(-70, G + 1.5, 86), V(-62.9, G + 2, 86), 1, V(-65.4, G + 2, 86))
	for _, name in { "duet", "hisCall" } do
		clear(site.StandIns, name)
	end
	step(site.StandIns, "hisCall", V(-61, -32.5, 28), V(-61, 0, 31.5), "6fb7ff", "Play", "HIS CALL", 1)
	step(site.StandIns, "duet", V(-72, -32.2, 127.4), V(-72, 0, 123.5), "6fb7ff", "Play", "PIANO", 1.5)
	return "reverted"
end

-- S2.0 --------------------------------------------------------------------------------------------------------------------

-- The same pane as every other window of the blockout. Window 2 breaks in S2.3.
for name, box in { Window1 = { V(0.4, 7, 6), V(-56.5, G + 6, 121) }, Window2 = { V(8, 7, 0.4), V(-80.5, G + 6, 131.5) } } do
	local pane = smooth(Instance.new("Part"))
	pane.Name, pane.Size, pane.CFrame = name, box[1], CFrame.new(box[2])
	pane.Material, pane.Color, pane.Transparency = Enum.Material.Glass, Color3.fromHex("cfd8b0"), 0.7
	pane.CastShadow = false
	pane.Parent = home
end
-- x -63 to -57, z 77.5 to 85.5. Her place at the chair: Config/Mourner Notices.ChairStand.
dining(V(6, 3, 8), V(-60, G + 1.5, 81.5), V(-66.1, G + 2, 81.5), -1, V(-63.6, G + 2, 81.5))

-- S2.1 --------------------------------------------------------------------------------------------------------------------

clear(site.StandIns, "duet")
clear(site.StandIns, "hisCall")
local duet = Instance.new("Folder")
duet.Name = "Duet"
local STEP, DARK = "e8a64a", "2b3238"
-- The signals hut: sending also sets the fact `hisCall`, so the part carries its name as every step does.
step(duet, "hisCall", V(-61, -32.5, 28), V(-61, 0, 31.5), STEP, "Send", "HIS CALL", 1)
step(duet, "Repeat", V(-58.6, -32.5, 28), V(-58.6, 0, 31.5), STEP, "Switch on", "REPEAT THE CALL", 0)
-- The parlour.
step(duet, "Piano", V(-72, -32.2, 127.4), V(-72, 0, 123.5), STEP, "Play", "PIANO", 0)
-- High enough that the prompt's plate covers none of its places for whoever stands at the keys.
local score = prop(duet, "Score", V(3.4, 1.7, 0.1), CFrame.lookAt(V(-70, G + 5.1, 129.4), V(-70, G + 5.4, 124)), "c9c2ac")
score.Material = Enum.Material.SmoothPlastic
local gui = Instance.new("SurfaceGui")
gui.Face, gui.SizingMode, gui.PixelsPerStud = Enum.NormalId.Front, Enum.SurfaceGuiSizingMode.PixelsPerStud, 80
local text = Instance.new("TextLabel")
text.Size, text.Position, text.BackgroundTransparency = UDim2.fromScale(0.9, 1), UDim2.fromScale(0.05, 0), 1
text.Font, text.TextScaled, text.TextColor3 = Enum.Font.RobotoMono, true, Color3.fromRGB(30, 28, 24)
text.Text = ""
text.Parent = gui
gui.Parent = score
local receiver = prop(duet, "Receiver", V(3.4, 1.4, 0.6), CFrame.lookAlong(V(-70, G + 7.4, 130.65), V(0, 0, -1)), DARK)
local glow = Instance.new("PointLight")
glow.Name, glow.Color, glow.Brightness, glow.Range = "Glow", Color3.fromHex(STEP), 0.5, 9
glow.Enabled = false
glow.Parent = receiver
for i = 1, 4 do -- left to right for whoever looks at it from the stool
	local lamp = prop(receiver, `Lamp{i}`, V(0.4, 0.4, 0.2), receiver.CFrame * CFrame.new(1.95 - i * 0.78, 0, -0.35), DARK)
	lamp.Material = Enum.Material.SmoothPlastic
end
duet.Parent = site
return "patched"
