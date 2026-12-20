--!strict
-- Keeps the spectator camera out of visual-only environment art (M7 #075A), used by SpectatorView.
-- Why it exists: that art has CanCollide and CanQuery off, so no workspace cast can see it, whatever its RaycastParams.
-- It stays that way: with queries on, the art would block the server's prompt sight check (InteractionService).
-- How: this client mirrors the art into a WorldModel outside the workspace. Only Settle asks that world, so nothing
-- else can hit a copy, and copies are never drawn, simulated or replicated.
-- Policy: every anchored, visible (Transparency < 1) part with CanCollide off under the mirrored root. No tag, attribute
-- or list, so a new room is covered as built. Colliding parts are the camera's own workspace sweep.
-- shortcut: a MeshPart with CollisionFidelity Box counts as its bounding box, so the camera may stop early beside a
-- bent or tapered mesh; import that mesh with a finer fidelity if it ever shows.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared").Config.SpectatorView)

local RADIUS = Config.Camera.DecorRadius
local SKIN = 0.01 -- rest this far short of contact, so the next frame starts clear
local PASSES = 4 -- stepping out of one piece can land in another

local CameraOccluders = {}

type Entry = { changed: RBXScriptConnection, copy: BasePart? }
local entries: { [BasePart]: Entry } = {}

local world = Instance.new("WorldModel")
world.Name = "CameraOccluders"
world.Parent = ReplicatedStorage -- casts need it in the DataModel

local overlap = OverlapParams.new()
local entry = RaycastParams.new()
entry.FilterType = Enum.RaycastFilterType.Include

local function sync(part: BasePart, state: Entry)
	local copy = state.copy
	if part.CanCollide or not part.Anchored or part.Transparency >= 1 then
		if copy then
			copy:Destroy()
			state.copy = nil
		end
	elseif copy then
		copy.Size, copy.CFrame = part.Size, part.CFrame
	else
		local created = Instance.fromExisting(part) :: BasePart -- the part alone: no lights, prompts or decals
		created.CanQuery = true
		created.Parent = world
		state.copy = created
	end
end

local function add(item: Instance)
	if item:IsA("BasePart") and not entries[item] then
		local state: Entry = {
			changed = item.Changed:Connect(function()
				sync(item, entries[item])
			end),
			copy = nil,
		}
		entries[item] = state
		sync(item, state)
	end
end

local function remove(item: Instance)
	local state = entries[item :: BasePart]
	if state then
		state.changed:Disconnect()
		if state.copy then
			state.copy:Destroy()
		end
		entries[item :: BasePart] = nil
	end
end

-- Mirrors the art under `root` from now on: parts that stream in or out, move, or change visibility or collision.
function CameraOccluders.Mirror(root: Instance)
	root.DescendantAdded:Connect(add)
	root.DescendantRemoving:Connect(remove)
	for _, item in root:GetDescendants() do
		add(item)
	end
end

-- The longest distance up to `length` from `origin` along the unit vector `direction` where the camera rests clear of
-- the art, and whether it does. Art it only passes does not shorten it. Art that already surrounds `origin` cannot be
-- backed out of, so a camera that would rest in it gets false.
function CameraOccluders.Settle(origin: Vector3, direction: Vector3, length: number): (number, boolean)
	for _ = 1, PASSES do
		local touching = world:GetPartBoundsInRadius(origin + direction * length, RADIUS, overlap)
		if #touching == 0 then
			return length, true
		end
		entry.FilterDescendantsInstances = touching
		local hit = world:Spherecast(origin, RADIUS, direction * length, entry)
		if not hit then
			break
		end
		length = math.max(hit.Distance - SKIN, 0)
	end
	return length, false
end

return CameraOccluders
