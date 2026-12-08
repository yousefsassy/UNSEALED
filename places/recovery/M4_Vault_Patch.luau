--!strict
-- M4 Studio edits (vault and artifacts). Run once in Edit mode (command bar or MCP execute_luau) on a place
-- restored from UNSEALED_M3_AFTER.rbxl / UNSEALED_M4_BEFORE.rbxl. Guarded: refuses to run twice.
-- Adds:
--   VaultDoor: Hub.PromptAttachment + ProximityPrompt (Release / VAULT DOOR — NO POWER / E / Hold 1.5 / Max 8 / LOS).
--   VaultChamber.Props: SlideRail (decor track for the rolling door), ContainmentCollar (pedestal), Placard
--     (SurfaceGui with Line1..Line4, written by VaultService at the reveal).
--   VaultChamber.Lights.CellLight: fixture over the pedestal (SpotLight, no shadows, off until the reveal).
--   ServerStorage.Artifacts: six primitive templates. Contract: pivot at bottom centre, front = LookVector (-Z),
--     all parts anchored with CanCollide/CanTouch off; only Base is CanQuery (prompt line of sight); a disabled
--     Take prompt on Base.PromptAttachment; optional PointLight Glow.
local ServerStorage = game:GetService("ServerStorage")

local room = workspace.Facility.Rooms.VaultChamber
local props = room.Props
local door = props.VaultDoor
assert(not door.Hub:FindFirstChild("PromptAttachment"), "M4 patch already applied")
assert(not ServerStorage:FindFirstChild("Artifacts"), "M4 patch already applied (ServerStorage.Artifacts)")

local MONO = Font.fromEnum(Enum.Font.RobotoMono)

local function part(parent: Instance, name: string, values: { [string]: any }): BasePart
	local shape = values.Shape
	local class = values.Class or "Part"
	local p = Instance.new(class) :: BasePart
	p.Name = name
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	if shape then
		(p :: Part).Shape = shape
	end
	for key, value in values do
		if key ~= "Shape" and key ~= "Class" then
			(p :: any)[key] = value
		end
	end
	p.Parent = parent
	return p
end

local function rgb(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end

-- Vault door prompt, on the front of the handwheel hub.
local promptAttachment = Instance.new("Attachment")
promptAttachment.Name = "PromptAttachment"
promptAttachment.Parent = door.Hub
promptAttachment.WorldCFrame = CFrame.new(0, -92, -195.4)
local doorPrompt = Instance.new("ProximityPrompt")
doorPrompt.ActionText = "Release"
doorPrompt.ObjectText = "VAULT DOOR — NO POWER"
doorPrompt.KeyboardKeyCode = Enum.KeyCode.E
doorPrompt.HoldDuration = 1.5
doorPrompt.MaxActivationDistance = 8
doorPrompt.RequiresLineOfSight = true
doorPrompt.Parent = promptAttachment

-- The M2 FrameRing was a solid Ø20 cylinder that would hide the open doorway: replace it with 16 segments
-- (same material and colour, non-collidable) forming a ring of radius 9.1 ± 0.9 around the door axis.
do
	-- fwjelaa-ignore: findfirstchild-chain (asserted on the next line)
	local ring = door:FindFirstChild("FrameRing") :: BasePart?
	assert(ring, "VaultDoor.FrameRing missing")
	local center = Vector3.new(0, -92, -197.7)
	local n, radius, width = 16, 9.1, 1.8
	local length = 2 * (radius + width / 2) * math.tan(math.pi / n) + 0.05
	for i = 0, n - 1 do
		local a = (i + 0.5) * 2 * math.pi / n
		part(door, "FrameSegment", {
			Size = Vector3.new(length, width, 0.6),
			CFrame = CFrame.new(center + Vector3.new(math.cos(a) * radius, math.sin(a) * radius, 0))
				* CFrame.Angles(0, 0, a - math.pi / 2),
			Material = ring.Material,
			Color = ring.Color,
		})
	end
	ring:Destroy()
end

-- Track the door rolls along (east of the doorway, where the door rests when open).
part(props, "SlideRail", {
	Size = Vector3.new(15, 0.3, 0.5),
	CFrame = CFrame.new(12.75, -99.85, -194.9),
	Material = Enum.Material.Metal,
	Color = rgb(64, 52, 46),
})

-- Containment collar under the pedestal top.
part(props, "ContainmentCollar", {
	Shape = Enum.PartType.Cylinder,
	Size = Vector3.new(0.5, 3.9, 3.9),
	CFrame = CFrame.new(0, -96.85, -208) * CFrame.Angles(0, 0, math.rad(90)),
	Material = Enum.Material.Metal,
	Color = rgb(64, 52, 46),
})

-- Placard on the pedestal front, facing the door (+Z world).
local placard = part(props, "Placard", {
	Size = Vector3.new(2.6, 1.7, 0.08),
	-- Top edge (-97.4) sits below the collar (-97.1) so the collar never covers Line1 from standing eye height.
	CFrame = CFrame.lookAt(Vector3.new(0, -98.25, -206.44), Vector3.new(0, -98.25, -200)),
	Material = Enum.Material.Metal,
	Color = rgb(38, 40, 42),
})
local gui = Instance.new("SurfaceGui")
gui.Face = Enum.NormalId.Front
gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
gui.PixelsPerStud = 120
gui.LightInfluence = 0.5 -- legible from the approach while the cell is dark
gui.Parent = placard
local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 4)
layout.SortOrder = Enum.SortOrder.Name
layout.Parent = gui
local padding = Instance.new("UIPadding")
padding.PaddingTop = UDim.new(0, 10)
padding.PaddingBottom = UDim.new(0, 10)
padding.PaddingLeft = UDim.new(0, 12)
padding.PaddingRight = UDim.new(0, 12)
padding.Parent = gui
-- Lines scale down to fit long names and hazards (row heights in px at 120 px/stud).
for i, text in { "CONTAINMENT C-07", "STATUS: SEALED", "", "" } do
	local label = Instance.new("TextLabel")
	label.Name = `Line{i}`
	label.BackgroundTransparency = 1
	label.Size = UDim2.new(1, 0, 0, ({ 36, 28, 52, 52 })[i])
	label.FontFace = MONO
	label.TextScaled = true
	label.TextColor3 = rgb(200, 204, 208)
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.TextYAlignment = Enum.TextYAlignment.Top
	label.TextWrapped = true
	label.Text = text
	local limit = Instance.new("UITextSizeConstraint")
	limit.MaxTextSize = if i == 1 then 28 else 20
	limit.MinTextSize = 10
	limit.Parent = label
	label.Parent = gui
end

-- Cell light: off (dead glass lens) until the reveal.
local fixture = Instance.new("Model")
fixture.Name = "CellLight"
part(fixture, "Housing", {
	Size = Vector3.new(1.6, 0.4, 1.6),
	CFrame = CFrame.new(0, -84.2, -208),
	Material = Enum.Material.Metal,
	Color = rgb(38, 40, 42),
})
local lens = part(fixture, "Lens", {
	Size = Vector3.new(1.2, 0.1, 1.2),
	CFrame = CFrame.new(0, -84.45, -208),
	Material = Enum.Material.Glass,
	Color = rgb(70, 74, 78),
})
local spot = Instance.new("SpotLight")
spot.Face = Enum.NormalId.Bottom
spot.Angle = 70
spot.Range = 16
spot.Brightness = 3
spot.Shadows = false
spot.Enabled = false
spot.Parent = lens
fixture.Parent = room.Lights

-- Artifact templates (primitives), built at the origin: pivot = bottom centre, front = -Z.
local folder = Instance.new("Folder")
folder.Name = "Artifacts"

local function template(name: string, baseProps: { [string]: any }, promptY: number): (Model, BasePart)
	local model = Instance.new("Model")
	model.Name = name
	local base = part(model, "Base", baseProps)
	base.CanQuery = true
	model.PrimaryPart = base
	-- With a PrimaryPart, GetPivot() is Base.CFrame * PivotOffset (WorldPivot is ignored): origin = bottom centre.
	base.PivotOffset = base.CFrame:Inverse()
	local attachment = Instance.new("Attachment")
	attachment.Name = "PromptAttachment"
	attachment.Parent = base
	attachment.WorldPosition = Vector3.new(0, promptY, 0)
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Take"
	prompt.ObjectText = "ARTIFACT"
	prompt.KeyboardKeyCode = Enum.KeyCode.E
	prompt.HoldDuration = 0.75
	prompt.MaxActivationDistance = 6
	prompt.RequiresLineOfSight = true
	prompt.Enabled = false
	prompt.Parent = attachment
	model.Parent = folder
	return model, base
end

-- Emergency Supplies: olive field locker with a red cross and a taped manifest.
do
	local m = template("EmergencySupplies", {
		Size = Vector3.new(1.8, 0.8, 1.1),
		CFrame = CFrame.new(0, 0.4, 0),
		Material = Enum.Material.Metal,
		Color = rgb(74, 78, 52),
	}, 0.9)
	part(m, "Lid", {
		Size = Vector3.new(1.84, 0.14, 1.14),
		CFrame = CFrame.new(0, 0.85, 0),
		Material = Enum.Material.Metal,
		Color = rgb(62, 66, 44),
	})
	for _, x in { -0.55, 0.55 } do
		part(m, "Latch", {
			Size = Vector3.new(0.18, 0.24, 0.06),
			CFrame = CFrame.new(x, 0.74, -0.58),
			Material = Enum.Material.Metal,
			Color = rgb(110, 112, 104),
		})
	end
	part(m, "CrossV", {
		Size = Vector3.new(0.14, 0.42, 0.02),
		CFrame = CFrame.new(0, 0.4, -0.56),
		Material = Enum.Material.SmoothPlastic,
		Color = rgb(160, 30, 26),
	})
	part(m, "CrossH", {
		Size = Vector3.new(0.42, 0.14, 0.02),
		CFrame = CFrame.new(0, 0.4, -0.56),
		Material = Enum.Material.SmoothPlastic,
		Color = rgb(160, 30, 26),
	})
	part(m, "Handle", {
		Size = Vector3.new(0.7, 0.08, 0.12),
		CFrame = CFrame.new(0, 1.0, 0),
		Material = Enum.Material.Metal,
		Color = rgb(40, 42, 40),
	})
	part(m, "Manifest", {
		Size = Vector3.new(0.6, 0.02, 0.45),
		CFrame = CFrame.new(0.45, 0.93, 0.15) * CFrame.Angles(0, math.rad(8), 0),
		Material = Enum.Material.SmoothPlastic,
		Color = rgb(196, 190, 166),
	})
end

-- Whispering Radio (primitive fallback for the Blender pilot): late-80s field radio.
do
	local m = template("WhisperingRadio", {
		Size = Vector3.new(1.6, 1.0, 0.7),
		CFrame = CFrame.new(0, 0.5, 0),
		Material = Enum.Material.Metal,
		Color = rgb(66, 70, 58),
	}, 1.1)
	part(m, "Grille", {
		Size = Vector3.new(0.7, 0.6, 0.02),
		CFrame = CFrame.new(-0.35, 0.5, -0.36),
		Material = Enum.Material.Fabric,
		Color = rgb(28, 28, 28),
	})
	part(m, "DialWindow", {
		Size = Vector3.new(0.5, 0.22, 0.02),
		CFrame = CFrame.new(0.38, 0.7, -0.36),
		Material = Enum.Material.Glass,
		Color = rgb(30, 40, 32),
	})
	part(m, "DialLamp", {
		Size = Vector3.new(0.06, 0.06, 0.02),
		CFrame = CFrame.new(0.58, 0.7, -0.37),
		Material = Enum.Material.Neon,
		Color = rgb(91, 227, 107),
	})
	for i, x in { 0.25, 0.52 } do
		part(m, `Knob{i}`, {
			Shape = Enum.PartType.Cylinder,
			Size = Vector3.new(0.12, 0.2, 0.2),
			CFrame = CFrame.new(x, 0.33, -0.4) * CFrame.Angles(0, math.rad(90), 0),
			Material = Enum.Material.Metal,
			Color = rgb(30, 30, 30),
		})
	end
	part(m, "Antenna", {
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(1.4, 0.05, 0.05),
		CFrame = CFrame.new(0.6, 1.62, 0.2) * CFrame.Angles(0, 0, math.rad(80)),
		Material = Enum.Material.Metal,
		Color = rgb(150, 152, 150),
	})
	part(m, "Handle", {
		Size = Vector3.new(0.9, 0.08, 0.1),
		CFrame = CFrame.new(-0.2, 1.08, 0),
		Material = Enum.Material.Leather,
		Color = rgb(36, 30, 26),
	})
end

-- Blind Eye: a glass eye in a brass cage on a small stand.
do
	local brass = rgb(150, 118, 60)
	local m = template("BlindEye", {
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(0.2, 0.9, 0.9),
		CFrame = CFrame.new(0, 0.1, 0) * CFrame.Angles(0, 0, math.rad(90)),
		Material = Enum.Material.Metal,
		Color = brass,
	}, 0.8)
	part(m, "Stem", {
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(0.3, 0.12, 0.12),
		CFrame = CFrame.new(0, 0.32, 0) * CFrame.Angles(0, 0, math.rad(90)),
		Material = Enum.Material.Metal,
		Color = brass,
	})
	part(m, "Eye", {
		Shape = Enum.PartType.Ball,
		Size = Vector3.new(0.8, 0.8, 0.8),
		CFrame = CFrame.new(0, 0.85, 0),
		Material = Enum.Material.Glass,
		Color = rgb(226, 224, 216),
		Transparency = 0.1,
	})
	part(m, "Iris", {
		Shape = Enum.PartType.Ball,
		Size = Vector3.new(0.34, 0.34, 0.34),
		CFrame = CFrame.new(0.04, 0.88, -0.25),
		Material = Enum.Material.SmoothPlastic,
		Color = rgb(18, 18, 22),
	})
	-- Cage: four thin brass rods around the eye and a cap.
	for i = 1, 4 do
		local angle = math.rad(45 + 90 * i)
		part(m, `Rod{i}`, {
			Size = Vector3.new(0.04, 0.9, 0.04),
			CFrame = CFrame.new(math.cos(angle) * 0.46, 0.85, math.sin(angle) * 0.46),
			Material = Enum.Material.Metal,
			Color = brass,
		})
	end
	part(m, "Cap", {
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(0.06, 1.0, 1.0),
		CFrame = CFrame.new(0, 1.3, 0) * CFrame.Angles(0, 0, math.rad(90)),
		Material = Enum.Material.Metal,
		Color = brass,
	})
end

-- Broken Clock: mantel clock stopped at 03:17, cracked glass.
do
	local m = template("BrokenClock", {
		Size = Vector3.new(1.0, 1.2, 0.5),
		CFrame = CFrame.new(0, 0.6, 0),
		Material = Enum.Material.Wood,
		Color = rgb(60, 40, 28),
	}, 1.3)
	part(m, "Face", {
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(0.04, 0.76, 0.76),
		CFrame = CFrame.new(0, 0.72, -0.26) * CFrame.Angles(0, math.rad(90), 0),
		Material = Enum.Material.SmoothPlastic,
		Color = rgb(214, 206, 186),
	})
	local center = CFrame.new(0, 0.72, -0.29)
	-- Clock angles measured clockwise from 12 as seen from the front (-Z).
	for name, spec in { HourHand = { 98.5, 0.2, 0.05 }, MinuteHand = { 102, 0.3, 0.035 } } do
		local angle = math.rad(spec[1])
		part(m, name, {
			Size = Vector3.new(spec[3], spec[2], 0.01),
			CFrame = center * CFrame.Angles(0, 0, angle) * CFrame.new(0, spec[2] / 2, 0),
			Material = Enum.Material.Metal,
			Color = rgb(20, 20, 20),
		})
	end
	part(m, "Glass", {
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(0.02, 0.8, 0.8),
		CFrame = CFrame.new(0, 0.72, -0.31) * CFrame.Angles(0, math.rad(90), 0),
		Material = Enum.Material.Glass,
		Color = rgb(200, 210, 214),
		Transparency = 0.6,
	})
	part(m, "Crack", {
		Size = Vector3.new(0.6, 0.015, 0.01),
		CFrame = CFrame.new(0.05, 0.8, -0.325) * CFrame.Angles(0, 0, math.rad(-32)),
		Material = Enum.Material.Glass,
		Color = rgb(240, 240, 240),
	})
	for _, x in { -0.4, 0.4 } do
		part(m, "Foot", {
			Size = Vector3.new(0.16, 0.06, 0.46),
			CFrame = CFrame.new(x, 0.03, 0),
			Material = Enum.Material.Metal,
			Color = rgb(120, 96, 52),
		})
	end
end

-- Mirror Heart: a dark core wrapped in mirrored shards, on an iron stand.
do
	local m = template("MirrorHeart", {
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(0.25, 0.8, 0.8),
		CFrame = CFrame.new(0, 0.125, 0) * CFrame.Angles(0, 0, math.rad(90)),
		Material = Enum.Material.Metal,
		Color = rgb(32, 34, 36),
	}, 1.2)
	part(m, "Core", {
		Shape = Enum.PartType.Ball,
		Size = Vector3.new(0.7, 0.7, 0.7),
		CFrame = CFrame.new(0, 0.8, 0),
		Material = Enum.Material.SmoothPlastic,
		Color = rgb(80, 10, 14),
	})
	local rng = Random.new(1987)
	for i = 1, 7 do
		local yaw = (i / 7) * math.pi * 2
		part(m, `Shard{i}`, {
			Class = "WedgePart",
			Size = Vector3.new(0.06, rng:NextNumber(0.45, 0.7), rng:NextNumber(0.2, 0.35)),
			CFrame = CFrame.new(0, 0.8, 0)
				* CFrame.Angles(0, yaw, 0)
				* CFrame.new(0, rng:NextNumber(-0.1, 0.15), -0.32)
				* CFrame.Angles(rng:NextNumber(-0.5, 0.5), 0, rng:NextNumber(-0.4, 0.4)),
			Material = Enum.Material.Glass,
			Color = rgb(200, 205, 210),
			Reflectance = 0.6,
		})
	end
end

-- The First Seal: an upright stone disc with a glowing fracture (forbidden white).
do
	local white = rgb(242, 244, 255)
	local m = template("FirstSeal", {
		Size = Vector3.new(1.2, 0.25, 0.6),
		CFrame = CFrame.new(0, 0.125, 0),
		Material = Enum.Material.Slate,
		Color = rgb(70, 70, 68),
	}, 1.0)
	part(m, "Disc", {
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(0.25, 1.5, 1.5),
		CFrame = CFrame.new(0, 1.0, 0) * CFrame.Angles(0, math.rad(90), 0),
		Material = Enum.Material.Slate,
		Color = rgb(122, 120, 114),
	})
	part(m, "Ring", {
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(0.29, 1.0, 1.0),
		CFrame = CFrame.new(0, 1.0, 0) * CFrame.Angles(0, math.rad(90), 0),
		Material = Enum.Material.Slate,
		Color = rgb(92, 90, 86),
	})
	part(m, "Boss", {
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(0.34, 0.3, 0.3),
		CFrame = CFrame.new(0, 1.0, 0) * CFrame.Angles(0, math.rad(90), 0),
		Material = Enum.Material.Slate,
		Color = rgb(60, 58, 56),
	})
	for i, spec in { { 0.18, 1.2, 0.9, 20 }, { -0.12, 0.82, 0.55, -35 } } do
		part(m, `Fracture{i}`, {
			Size = Vector3.new(0.03, spec[3], 0.02),
			CFrame = CFrame.new(spec[1], spec[2], -0.17) * CFrame.Angles(0, 0, math.rad(spec[4])),
			Material = Enum.Material.Neon,
			Color = white,
		})
	end
	local glow = Instance.new("PointLight")
	glow.Name = "Glow"
	glow.Color = white
	glow.Brightness = 0.6
	glow.Range = 6
	glow.Shadows = false
	glow.Parent = m:FindFirstChild("Disc")
end

folder.Parent = ServerStorage

-- Blender meshes (PROMPT #019 radio, #022 the other four; owner-authorized uploads) replace the primitives, which are
-- kept as fallbacks in ServerStorage.ArtifactFallbacks (outside the folder VaultService reads). The prompt (and the
-- First Seal's Glow light) is copied from the primitive. Mesh ids and specs: assets/README.md.
-- Row: { part, mesh id, position from the bottom-centre origin, material, colour, cast shadow, transparency? }.
do
	local AssetService = game:GetService("AssetService")
	local M = Enum.Material
	local V = Vector3.new
	local meshes: { [string]: { { any } } } = {
		WhisperingRadio = {
			{ "Base", "74475759863634", V(0, 0.45, 0), M.Metal, rgb(64, 68, 52), true },
			{ "Trim", "118867604760239", V(0, 0.5, 0), M.SmoothPlastic, rgb(26, 27, 25), true },
			{ "Dial", "105263989012508", V(-0.335, 0.54, -0.3095), M.SmoothPlastic, rgb(138, 128, 96), false },
			{ "Lamp", "80883754009368", V(-0.56, 0.46, -0.29), M.Neon, rgb(70, 160, 85), false },
		},
		BlindEye = {
			{ "Base", "84492219822371", V(0, 0.48, -0.0041), M.Slate, rgb(34, 33, 38), true },
			{ "Eye", "102791706361152", V(0, 0.59, -0.139), M.Glass, rgb(16, 16, 20), true },
			{ "Glow", "81431157095152", V(0.0248, 0.4045, -0.1793), M.Neon, rgb(44, 70, 86), false },
		},
		BrokenClock = {
			{ "Base", "71952428630004", V(0, 0.6448, 0), M.CorrodedMetal, rgb(124, 100, 60), true },
			{ "Dial", "77440814886974", V(0, 0.5099, -0.0655), M.SmoothPlastic, rgb(168, 158, 132), false },
			{ "Hands", "117909839893864", V(-0.0359, 0.5107, -0.0508), M.Metal, rgb(30, 30, 32), false },
			{ "Glass", "103056456073809", V(-0.0117, 0.7358, -0.0563), M.Glass, rgb(190, 200, 205), false, 0.5 },
		},
		MirrorHeart = {
			{ "Base", "120207484886109", V(0.0147, 0.5602, 0.0121), M.Glass, rgb(16, 16, 20), true },
			{ "Shards", "86119708338163", V(0.0056, 0.5309, -0.0003), M.Metal, rgb(128, 132, 140), true },
			{ "Glint", "86259551650831", V(-0.0077, 0.495, 0.0237), M.Neon, rgb(96, 18, 22), false },
		},
		FirstSeal = {
			{ "Base", "138867150892041", V(0.0036, 0.7384, -0.0457), M.Slate, rgb(36, 36, 40), true },
			{ "Plinth", "127745469099257", V(0, 0.11, 0), M.Basalt, rgb(30, 29, 28), true },
			{ "Staples", "88015891869360", V(0.4691, 0.6897, -0.0125), M.CorrodedMetal, rgb(70, 58, 46), true },
			{ "Glow", "107236979754657", V(0.0558, 0.7373, -0.0591), M.Neon, rgb(150, 154, 168), false },
		},
	}
	local fallbacks = ServerStorage:FindFirstChild("ArtifactFallbacks") or Instance.new("Folder")
	fallbacks.Name = "ArtifactFallbacks"
	for name, rows in meshes do
		if fallbacks:FindFirstChild(name) then
			continue -- already swapped
		end
		-- fwjelaa-ignore: findfirstchild-chain (asserted below)
		local primitive = folder:FindFirstChild(name) :: Model
		-- fwjelaa-ignore: findfirstchild-chain (asserted on the next line)
		local source = primitive:FindFirstChild("PromptAttachment", true) :: Attachment
		assert(source, `{name}: primitive PromptAttachment missing`)
		local model = Instance.new("Model")
		model.Name = name
		for _, row in rows do
			local mesh = AssetService:CreateMeshPartAsync(Content.fromUri(`rbxassetid://{row[2]}`))
			mesh.Name = row[1]
			mesh.CFrame = CFrame.new(row[3])
			mesh.Material = row[4]
			mesh.Color = row[5]
			mesh.CastShadow = row[6]
			mesh.Transparency = row[7] or 0
			mesh.Anchored = true
			mesh.CanCollide = false
			mesh.CanTouch = false
			mesh.CanQuery = row[1] == "Base"
			mesh.CollisionFidelity = Enum.CollisionFidelity.Box
			mesh.Parent = model
		end
		-- fwjelaa-ignore: findfirstchild-chain (every row set above has a Base)
		local base = model:FindFirstChild("Base") :: BasePart
		model.PrimaryPart = base
		base.PivotOffset = base.CFrame:Inverse()
		local attachment = source:Clone()
		attachment.Parent = base
		attachment.WorldCFrame = CFrame.new(source.WorldPosition)
		local light = primitive:FindFirstChildWhichIsA("PointLight", true)
		if light then
			light:Clone().Parent = base
		end
		primitive.Parent = fallbacks
		model.Parent = folder
	end
	fallbacks.Parent = ServerStorage
end
print("[M4 patch] vault prompt, rail, collar, placard, CellLight, 6 artifact templates and 5 mesh artifacts added")
