--!strict
-- Inside a closet (M8-C1a): the view between the coats, and moving along the rail. Contract:
-- docs/m8_c1a/ACCEPTANCE_NOTES_088B.md section 3. The server owns the position (HidingService); this player's screen runs
-- the same steps (Shared/Rail) ahead of it and settles on the server's place whenever the keys are still.
-- Controls are the movement keys: left and right along the rail as this player sees it, slowly; with the sprint control
-- fast; forward leans to the slats (Rail.Wish). A key is on or off, so is the thumbstick here. The closet's prompt leaves.
-- A key keeps the meaning it had when it was pressed, so turning the head never turns the walk.
-- Only this client sees slats and coats: to everybody else the door stays the plain shut door of an empty closet.
-- The coats give a finger's width where the player looks, so somebody hidden can watch her; on this screen only, and it
-- changes nothing she sees.
-- Where am I: the coats differ from end to end, give way to the body, and each step is felt. Does she see me: the strip
-- she looks through is lit, on the floor and on the coats at its edges, and moves with her eye (Rail.Zone). Words name
-- the state while it lasts.
-- Studio only: BindableFunction ReplicatedStorage.HidingInspect.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local CharacterController = require(script.Parent:WaitForChild("CharacterController"))
local ListenerCueTwin = require(script.Parent.Parent:WaitForChild("ListenerCueTwin"))
local Mourner = require(ReplicatedStorage.Shared.Config.Mourner)
local Rail = require(ReplicatedStorage.Shared.Rail)

local Closet = Mourner.Closet
local Coats = Mourner.Coats
local BIND = "UnsealedCloset"
local SEND_GAP = 0.06
local SETTLE = 6 -- per second, towards the server's place
local COAT_DEPTH, COAT_WIDTH, COAT_STEP = 1.15, 0.34, 0.42
local MOON = Color3.fromRGB(150, 170, 190)
-- From the left end to the right one: a pale dress, dark coats, a brown fur. Placeholders to tell the place by.
local CLOTHES = { Color3.fromRGB(84, 90, 104), Color3.fromRGB(34, 31, 32), Color3.fromRGB(88, 58, 36) }
local BRUSH = 0.75 -- studs to either side of a body in which it moves the coats
local CRACK = 0.3 -- half the gap between the coats through which a still player looks out; half of it on the move
local PACE, DIP = 0.8, 0.06 -- studs along the rail from step to step; how far the eye sinks in each
local EYE_BACK = 0.5 -- the engine's closest zoom
local AMBER = Color3.fromHex("E8A64A")
local STENCIL = Color3.fromHex("B8C0C6")

type View = {
	model: Instance,
	inside: BasePart,
	body: Rail.Body,
	humanoid: Humanoid,
	root: BasePart,
	height: number,
	floor: number,
	from: CFrame,
	enteredAt: number,
	props: Folder,
	slats: { { part: BasePart, panel: BasePart, offset: CFrame } },
	coats: { { part: BasePart, u: number, moved: number, lean: number, color: Color3 } },
	strip: BasePart, -- on the floor
	eye: number, -- of hers, along the door
	keys: { strafe: number, forward: number, direction: number, leaning: boolean },
	covers: { BasePart }, -- hidden for this player alone
	prompt: ProximityPrompt?,
}

local player = Players.LocalPlayer

local HidingController = {}

local view: View? = nil
local remote: RemoteEvent
local label: TextLabel
local help: TextLabel
local sent = { direction = 0, fast = false, leaning = false }
local sentAt = 0
local stillSince = 0
local apart = 0 -- largest difference between this screen and the server's place, in this closet

local function prop(parent: Instance, size: Vector3, color: Color3, material: Enum.Material): BasePart
	local part = Instance.new("Part")
	part.Size = size
	part.Anchored = true
	part.CanCollide, part.CanTouch, part.CanQuery = false, false, false
	part.CastShadow = false
	part.Color, part.Material = color, material
	part.Parent = parent
	return part
end

-- A point on the rail's floor line: u along the rail, depth behind the door.
local function point(v: View, u: number, depth: number): Vector3
	local at = v.inside.CFrame * CFrame.new(u, 0, depth - v.inside.Size.Z / 2)
	return Vector3.new(at.X, v.floor, at.Z)
end

local function railFrame(v: View): CFrame
	local at = point(v, v.body.u, Rail.Depth(v.body, Coats))
	return CFrame.new(at + Vector3.new(0, v.height, 0)) * v.inside.CFrame.Rotation
end

local function build(v: View)
	for _, name in { "Left", "Right" } do
		local panel = v.model:FindFirstChild(name) :: BasePart
		table.insert(v.covers, panel)
		for i = 0, 12 do
			local size = Vector3.new(panel.Size.X - 0.1, 0.26, 0.06)
			local part = prop(v.props, size, Color3.fromRGB(58, 47, 38), Enum.Material.Wood)
			local offset = CFrame.new(0, -panel.Size.Y / 2 + 0.35 + i * 0.58, 0) * CFrame.Angles(math.rad(28), 0, 0)
			table.insert(v.slats, { part = part, panel = panel, offset = offset })
		end
		for _, x in { -1, 1 } do
			local size = Vector3.new(0.06, panel.Size.Y, 0.12)
			local part = prop(v.props, size, Color3.fromRGB(50, 40, 32), Enum.Material.Wood)
			local offset = CFrame.new(x * (panel.Size.X / 2 - 0.03), 0, 0)
			table.insert(v.slats, { part = part, panel = panel, offset = offset })
		end
	end
	for _, name in { "Figure", "Face" } do
		table.insert(v.covers, v.model:FindFirstChild(name) :: BasePart)
	end
	-- A dark lining: the blockout's bright walls would light the inside.
	local room, wood = v.inside.Size, Color3.fromRGB(26, 21, 18)
	for _, wall in
		{
			{ Vector3.new(room.X, room.Y, 0.05), CFrame.new(0, 0, room.Z / 2 - 0.03) },
			{ Vector3.new(0.05, room.Y, room.Z), CFrame.new(-room.X / 2 + 0.03, 0, 0) },
			{ Vector3.new(0.05, room.Y, room.Z), CFrame.new(room.X / 2 - 0.03, 0, 0) },
			{ Vector3.new(room.X, 0.05, room.Z), CFrame.new(0, room.Y / 2 - 0.03, 0) },
		}
	do
		prop(v.props, wall[1] :: Vector3, wood, Enum.Material.Wood).CFrame = v.inside.CFrame * wall[2] :: CFrame
	end
	local rng = Random.new(#v.model.Name)
	local reach = v.inside.Size.X / 2 - COAT_WIDTH / 2
	for u = -reach, reach + 0.01, COAT_STEP do
		local color = CLOTHES[math.clamp(math.floor((u / reach + 1) / 2 * #CLOTHES) + 1, 1, #CLOTHES)]
		color = color:Lerp(Color3.new(), rng:NextNumber(0, 0.25))
		local size = Vector3.new(COAT_WIDTH, rng:NextNumber(4.2, 5), 0.16)
		local part = prop(v.props, size, color, Enum.Material.Fabric)
		table.insert(v.coats, { part = part, u = u, moved = u, lean = 0, color = color })
	end
end

-- She looks in now: what she sees at a depth behind the door. Nothing: from = to.
local function lookedAt(v: View, depth: number): (number, number)
	local phase = v.model:GetAttribute("Phase")
	if phase ~= "Look" and phase ~= "Final" then
		return 0, 0
	elseif v.model:GetAttribute("Wide") then
		return -v.inside.Size.X, v.inside.Size.X
	end
	return Rail.Zone(v.eye, depth, v.inside.Size.X, Coats)
end

-- The share of this player's body in her view, by the server's own rule.
local function exposed(v: View): number
	local from, to = lookedAt(v, Coats.Rail)
	if from == to then
		return 0
	elseif v.model:GetAttribute("Wide") then
		return 1
	end
	return Rail.Share(v.eye, v.body.u, v.body.lean, v.inside.Size.X, Coats)
end

local function draw(v: View, now: number, dt: number)
	for _, cover in v.covers do
		cover.LocalTransparencyModifier = 1
	end
	for _, slat in v.slats do
		slat.part.CFrame = slat.panel.CFrame * slat.offset
	end
	local body = v.body
	local hers = v.model:GetAttribute("Eye") :: number? or 0
	v.eye += (hers - v.eye) * (1 - math.exp(-15 * dt)) -- it comes ten times a second
	local from, to = lookedAt(v, COAT_DEPTH)
	local middle = (from + to) / 2
	local edge = v.inside.Size.X / 2 - 0.05
	local swing = math.clamp((body.swingUntil - now) / Coats.Swing, 0, 1)
	local left, right = lookedAt(v, Coats.Rail)
	left, right = math.clamp(left, -edge, edge), math.clamp(right, -edge, edge)
	v.strip.Transparency = if right - left > 0.05 then 0.35 else 1
	v.strip.Size = Vector3.new(math.max(right - left, 0.05), 0.04, v.inside.Size.Z - 0.3)
	v.strip.CFrame = CFrame.new(point(v, (left + right) / 2, v.inside.Size.Z / 2) + Vector3.new(0, 0.33, 0))
		* v.inside.CFrame.Rotation
	-- Where the player's look passes the coats. Leaning to the slats puts the face in front of them.
	local eyeAt = v.inside.CFrame:PointToObjectSpace(workspace.CurrentCamera.CFrame.Position)
	local sight = v.inside.CFrame:VectorToObjectSpace(workspace.CurrentCamera.CFrame.LookVector)
	local far = eyeAt.Z + v.inside.Size.Z / 2 - COAT_DEPTH
	local crack, half = 0, 0
	if far > 0 and sight.Z < -0.2 then
		crack = eyeAt.X - sight.X / sight.Z * far
		half = CRACK * (1 - 0.5 * math.min(1, math.abs(body.velocity) / Closet.Slow))
	end
	for i, coat in v.coats do
		local wanted = coat.u
		if to > from and wanted > from - COAT_WIDTH / 2 and wanted < to + COAT_WIDTH / 2 then
			wanted = if coat.u < middle then from - COAT_WIDTH / 2 else to + COAT_WIDTH / 2
		end
		local beside = half + COAT_WIDTH / 2
		if half > 0 and math.abs(wanted - crack) < beside then
			wanted = if coat.u < crack then crack - beside else crack + beside
		end
		wanted = math.clamp(wanted, -edge, edge)
		local lit = to > from and math.min(math.abs(wanted - from), math.abs(wanted - to)) < COAT_WIDTH
		coat.part.Color = coat.color:Lerp(MOON, if lit then 0.45 else 0)
		coat.moved += (wanted - coat.moved) * (1 - math.exp(-10 * dt))
		-- Close to the body they lean the way it goes: small, and nothing she could notice. Pushed hard they swing.
		local near = math.max(0, 1 - math.abs(coat.u - body.u) / BRUSH)
		local push = math.clamp(body.velocity / Closet.Slow, -1, 1) * near * math.rad(7)
		coat.lean += (push - coat.lean) * (1 - math.exp(-8 * dt))
		local angle = coat.lean + math.sin(now * 9 + i * 0.7) * math.rad(13) * swing
		local top = point(v, coat.moved, COAT_DEPTH) + Vector3.new(0, 6.9, 0)
		coat.part.CFrame = CFrame.new(top)
			* v.inside.CFrame.Rotation
			* CFrame.Angles(0, 0, angle)
			* CFrame.new(0, -coat.part.Size.Y / 2, 0)
	end
end

local function read(v: View): (number, boolean, boolean)
	-- What the player pushes, as the control scripts give it to the body, whatever the device: a direction in the world.
	local world, seen = v.humanoid.MoveDirection, workspace.CurrentCamera.CFrame
	local ahead = Vector3.new(seen.LookVector.X, 0, seen.LookVector.Z).Unit
	local function pushed(value: number): number
		return if math.abs(value) > Coats.DeadZone then math.sign(value) else 0
	end
	local strafe, forward = world:Dot(seen.RightVector), world:Dot(ahead)
	if math.abs(strafe) >= math.abs(forward) * 0.9 then
		forward = 0
	end
	local keys = v.keys
	if pushed(strafe) ~= keys.strafe or pushed(forward) ~= keys.forward then
		local door = v.inside.CFrame
		local yaw = math.atan2(-ahead:Dot(door.RightVector), ahead:Dot(door.LookVector))
		keys.strafe, keys.forward = pushed(strafe), pushed(forward)
		keys.direction, keys.leaning = Rail.Wish(yaw, strafe, forward, Coats)
	end
	return keys.direction, CharacterController.Sprinting(), keys.leaning
end

local function step(dt: number)
	local v = view
	if not v or not v.root.Parent then
		return
	end
	local now = os.clock()
	local body = v.body
	local entering = math.clamp((now - v.enteredAt) / Closet.EntryTime, 0, 1)
	if entering < 1 then
		v.root.CFrame = v.from:Lerp(railFrame(v), entering)
		-- Turning to the door while stepping in. After that the player looks where they like.
		local camera = workspace.CurrentCamera
		local out = CFrame.lookAlong(camera.CFrame.Position, v.inside.CFrame.LookVector)
		camera.CFrame = camera.CFrame:Lerp(out, 1 - math.exp(-12 * dt))
		draw(v, now, dt)
		return
	end
	local direction, fast, leaning = read(v)
	if
		(direction ~= sent.direction or leaning ~= sent.leaning or (fast ~= sent.fast and direction ~= 0))
		and now - sentAt >= SEND_GAP
	then
		sent.direction, sent.fast, sent.leaning, sentAt = direction, fast, leaning, now
		remote:FireServer(direction, fast, leaning)
	end
	body.direction, body.fast, body.leaning = direction, fast, leaning
	Rail.Move(body, Closet, Coats, now, dt)
	-- The server's place is where it put the figure.
	local figure = v.model:FindFirstChild("Figure") :: BasePart
	local server = v.inside.CFrame:PointToObjectSpace(figure.Position).X
	if direction ~= 0 then
		stillSince = now
	end
	if now - v.enteredAt > Closet.EntryTime + 0.5 then
		apart = math.max(apart, math.abs(server - body.u))
		if now - stillSince > 0.3 then
			body.u += (server - body.u) * math.min(1, SETTLE * dt)
		end
	end
	v.root.CFrame = railFrame(v)
	-- First person sits half a stud behind the head; turned sideways the eye would be beside the body she looks for.
	local ahead = workspace.CurrentCamera.CFrame.LookVector * EYE_BACK
	local dip = math.abs(math.sin(body.u / PACE * math.pi)) * DIP * math.min(1, math.abs(body.velocity) / Closet.Slow)
	v.humanoid.CameraOffset = v.root.CFrame:VectorToObjectSpace(ahead) - Vector3.new(0, dip, 0)
	draw(v, now, dt)

	local swinging = body.swingUntil > now
	local share = exposed(v)
	label.Text = if share >= Coats.Clear
		then "YOU ARE IN HER VIEW"
		elseif swinging then "THE COATS ARE SWINGING"
		elseif body.lean > 0.5 then "YOUR FACE IS AT THE SLATS"
		elseif share >= Coats.Glimpse then "SHE SEES A PIECE OF YOU"
		elseif player:GetAttribute("Watched") and not v.model:GetAttribute("Phase") then "SHE SAW YOU HIDE"
		else "BEHIND THE COATS"
	label.TextColor3 = if label.Text == "BEHIND THE COATS" then STENCIL else AMBER
end

local function leave()
	local v = view
	if not v then
		return
	end
	view = nil
	RunService:UnbindFromRenderStep(BIND)
	for _, cover in v.covers do
		cover.LocalTransparencyModifier = 0
	end
	v.props:Destroy()
	if v.prompt then
		v.prompt.ActionText = "HIDE"
	end
	label.Visible, help.Visible = false, false
end

local function enter(name: string)
	leave()
	local night = workspace:FindFirstChild("M8Night")
	local closets = night and night:FindFirstChild("Closets")
	local model = closets and closets:FindFirstChild(name)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = humanoid and humanoid.RootPart
	local inside = model and model:WaitForChild("Inside", 2)
	if not model or not humanoid or not root or not inside or not inside:IsA("BasePart") then
		return
	end
	local props = Instance.new("Folder")
	props.Name = "BetweenTheCoats"
	props.Parent = workspace.CurrentCamera
	local new: View = {
		model = model,
		inside = inside,
		body = Rail.Body(inside.Size.X),
		humanoid = humanoid,
		root = root,
		height = humanoid.HipHeight + root.Size.Y / 2,
		floor = inside.Position.Y - 4,
		from = root.CFrame,
		enteredAt = os.clock(),
		props = props,
		slats = {},
		coats = {},
		strip = prop(props, Vector3.one, MOON, Enum.Material.Neon),
		eye = 0,
		keys = { strafe = 0, forward = 0, direction = 0, leaning = false },
		covers = {},
		prompt = inside:FindFirstChildWhichIsA("ProximityPrompt", true),
	}
	build(new)
	if new.prompt then
		new.prompt.ActionText = "LEAVE"
	end
	sent = { direction = 0, fast = false, leaning = false }
	stillSince, apart = 0, 0
	label.Text, label.Visible = "BEHIND THE COATS", true
	help.Text = if UserInputService.PreferredInput == Enum.PreferredInput.Touch
		then "STICK: MOVE SLOWLY   ·   RUN: FAST   ·   STICK FORWARD: LOOK OUT"
		elseif
			UserInputService.PreferredInput == Enum.PreferredInput.Gamepad
		then "STICK: MOVE SLOWLY   ·   STICK FORWARD: LOOK OUT   ·   X: LEAVE"
		else "A / D: MOVE SLOWLY   ·   + SHIFT: FAST   ·   W: LOOK OUT   ·   E: LEAVE"
	help.Visible = true
	view = new
	-- Before the camera follows the body, after anything the server sent this frame.
	RunService:BindToRenderStep(BIND, Enum.RenderPriority.Camera.Value - 1, step)
end

local function update()
	local name = player:GetAttribute("Closet")
	if type(name) == "string" then
		enter(name)
	else
		leave()
	end
end

function HidingController.Start()
	local gui = Instance.new("ScreenGui")
	gui.Name = "HidingUI"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 5
	label = ListenerCueTwin.Label("State", gui, 18)
	label.Position = UDim2.new(0.5, 0, 1, -96)
	label.Size = UDim2.fromOffset(0, 32)
	help = ListenerCueTwin.Label("Help", gui, 13)
	help.Position = UDim2.new(0.5, 0, 1, -66)
	help.Size = UDim2.fromOffset(0, 22)
	gui.Parent = player:WaitForChild("PlayerGui")

	if RunService:IsStudio() then
		local hook = Instance.new("BindableFunction")
		hook.Name = "HidingInspect"
		hook.OnInvoke = function(): any
			local v = view
			local eye = if v then v.inside.CFrame:PointToObjectSpace(workspace.CurrentCamera.CFrame.Position) else nil
			return {
				apart = apart,
				u = v and v.body.u,
				lean = v and v.body.lean,
				eye = eye and eye.X, -- of the camera, along the rail
				text = label.Visible and label.Text,
				exposed = v and exposed(v),
				hers = v and v.eye,
			}
		end
		hook.Parent = ReplicatedStorage
	end
	local found = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("ClosetMove", 10)
	if not found then
		return -- she is off, and so are the closets
	end
	remote = found :: RemoteEvent
	player:GetAttributeChangedSignal("Closet"):Connect(update)
	update()
end

return HidingController
