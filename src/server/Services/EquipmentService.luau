--!strict
-- Personal gear, by user id, so it survives leaving and coming back: the flashlight, its battery and the spares (rules:
-- src/server/Gear.luau). It owns the character attribute Flashlight (lit), which only a validated request or the server
-- changes, and drains the battery while it is lit during the expedition.
-- Supplies: Workspace.M8Chapter.Gear, one part per spot (places/recovery/M8_B2_Patch.luau). A spot gives each player one
-- thing and stays for the others; the client hides what its own player has already taken.
-- Death leaves the spares as a pile on the last good ground, for anyone. No good ground, on a lift ride or inside a
-- closet (behind its shut door): they are kept.
-- Replicated (server-written): Player attributes Light (owns one), Charge (0 to 1 in steps, 0 only when empty), Spares,
-- GearTaken (names of the spots, comma-separated).
-- Studio only: BindableFunction ServerStorage.EquipmentTest.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local Flashlight = require(ReplicatedStorage.Shared.Config.Flashlight)
local DropSpot = require(script.Parent.Parent.DropSpot)
local Gear = require(script.Parent.Parent.Gear)
local RateLimit = require(script.Parent.Parent.RateLimit)
local Remote = require(script.Parent.Parent.Remote)
local RoundState = require(script.Parent.Parent.RoundState)
local Tell = require(script.Parent.Parent.Tell)
local CharacterService = require(script.Parent.CharacterService)
local InteractionService = require(script.Parent.InteractionService)

local TICK = 0.5
local STEP = 0.05 -- the replicated charge moves in these steps
local BATTERY = Flashlight.Battery

local EquipmentService = {}

local gears: { [number]: Gear.Gear } = {}
local piles: { [BasePart]: number } = {} -- spares on the ground
local rooms: Instance
local graybox: { Instance }
local supplies: Instance
local pickUpLimit = RateLimit.new(Flashlight.PickUpRate.Burst, Flashlight.PickUpRate.PerSecond)

local function gearOf(player: Player): Gear.Gear
	local gear = gears[player.UserId] or Gear.New()
	gears[player.UserId] = gear
	return gear
end

local function publish(player: Player)
	local gear = gearOf(player)
	local taken = {}
	for spot in gear.taken do
		table.insert(taken, spot)
	end
	table.sort(taken)
	player:SetAttribute("Light", gear.light)
	player:SetAttribute("Charge", math.ceil(gear.charge / BATTERY.Life / STEP) * STEP)
	player:SetAttribute("Spares", gear.spares)
	player:SetAttribute("GearTaken", table.concat(taken, ","))
end

-- take: changes the gear, or says why not.
local function pickUp(player: Player, part: BasePart, take: (Gear.Gear) -> string?): string?
	if not pickUpLimit:Allow(player) then
		return "rate"
	end
	local reachable, why = InteractionService.CanReach(player, part, Flashlight.PickUpSlack)
	if not reachable then
		return why
	end
	local refusal = take(gearOf(player))
	if refusal then
		Tell(player, refusal)
		return refusal
	end
	publish(player)
	return nil
end

local function onSupply(player: Player, part: BasePart): string?
	return pickUp(player, part, function(gear)
		return Gear.Take(gear, part.Name, BATTERY)
	end)
end

local function setPile(part: BasePart, count: number)
	piles[part] = count
	local prompt = part:FindFirstChildWhichIsA("ProximityPrompt", true) :: ProximityPrompt
	prompt.ObjectText = `SPARE BATTERIES ({count})`
end

local function onPile(player: Player, part: BasePart): string?
	return pickUp(player, part, function(gear)
		local left = piles[part]
		if not left then
			return "taken" -- a teammate was faster
		end
		local fitted = Gear.Add(gear, left, BATTERY)
		if fitted == 0 then
			return "full"
		elseif fitted == left then
			piles[part] = nil
			part:Destroy()
		else
			setPile(part, left - fitted)
		end
		return nil
	end)
end

local function onToggle(player: Player, on: boolean): string?
	local character = CharacterService.GetAlive(player)
	if not character or not RoundState.CanAct(player) then
		return "inactive"
	end
	if on then
		if player:GetAttribute("Closet") then
			return "hiding"
		end
		local refusal = Gear.Light(gearOf(player), BATTERY)
		if refusal then
			return refusal -- the client says why without asking (FlashlightController)
		end
		publish(player)
	end
	character:SetAttribute("Flashlight", on)
	return nil
end

-- HidingService: nobody holds a burning light in a closet.
function EquipmentService.PutOut(player: Player)
	local character = CharacterService.GetAlive(player)
	if character then
		character:SetAttribute("Flashlight", false)
	end
end

-- RoundService: this body died, or its player left as dead. Never yields.
function EquipmentService.Drop(player: Player, character: Model)
	local root = character:FindFirstChild("HumanoidRootPart")
	local gear = gearOf(player)
	local shutIn = player:GetAttribute("Ride") or player:GetAttribute("Closet")
	if gear.spares == 0 or shutIn or not root or not root:IsA("BasePart") then
		return
	end
	local at = DropSpot(rooms, root.Position, graybox)
	if not at then
		return
	end
	local pile = supplies:FindFirstChild("Pile"):Clone() :: BasePart
	pile.Name = "Dropped"
	pile.CFrame = at * CFrame.new(0, pile.Size.Y / 2, 0)
	pile.Transparency = 0
	local prompt = pile:FindFirstChildWhichIsA("ProximityPrompt", true) :: ProximityPrompt
	prompt.Enabled = true
	prompt.Triggered:Connect(function(by: Player)
		onPile(by, pile)
	end)
	setPile(pile, Gear.Drop(gear))
	pile.Parent = supplies
	publish(player)
end

-- RoundService, a new expedition: everybody arrives without gear. Never yields.
function EquipmentService.Reset()
	table.clear(gears)
	for part in piles do
		part:Destroy()
	end
	table.clear(piles)
	for _, player in Players:GetPlayers() do
		publish(player)
	end
end

function EquipmentService.Init()
	rooms = workspace:WaitForChild("Facility"):WaitForChild("Rooms")
	local chapter = workspace:WaitForChild("M8Chapter")
	graybox = { workspace:WaitForChild("M8Blockout"), chapter:WaitForChild("Lift") }
	supplies = chapter:WaitForChild("Gear")
	assert(supplies:FindFirstChild("Pile"), "EquipmentService: run places/recovery/M8_B2_Patch.luau")
	for _, part in supplies:GetChildren() do
		local prompt = part:FindFirstChildWhichIsA("ProximityPrompt", true)
		if prompt and part.Name ~= "Pile" then
			prompt.Triggered:Connect(function(player: Player)
				onSupply(player, part :: BasePart)
			end)
		end
	end
	Remote.Listen("SetFlashlight", Flashlight.ToggleRate, {
		function(value: any): boolean
			return type(value) == "boolean"
		end,
	}, onToggle)
	Players.PlayerAdded:Connect(publish)
	Players.PlayerRemoving:Connect(function(player: Player)
		pickUpLimit:Forget(player)
	end)
	if RunService:IsStudio() then
		local hook = Instance.new("BindableFunction")
		hook.Name = "EquipmentTest"
		-- Take: { Player }, spot name or a pile part (all server checks apply); Charge: { Player }, seconds left.
		hook.OnInvoke = function(command: string?, players: { Player }?, arg: any): any
			local answers = {}
			for i, player in players or {} do -- all in one frame
				if command == "Take" and type(arg) == "string" then
					answers[i] = onSupply(player, supplies:FindFirstChild(arg) :: BasePart) or "accepted"
				elseif command == "Take" then
					answers[i] = onPile(player, arg) or "accepted"
				elseif command == "Charge" then
					gearOf(player).charge = arg
					publish(player)
				end
			end
			local dropped = {}
			for part, count in piles do
				table.insert(dropped, { Part = part, Count = count })
			end
			local all = {}
			for userId, gear in gears do
				all[tostring(userId)] = gear
			end
			return { Answers = answers, Gears = all, Piles = dropped }
		end
		hook.Parent = ServerStorage
	end
end

function EquipmentService.Start()
	local last = os.clock()
	while true do
		task.wait(TICK)
		local now = os.clock()
		for _, player in Players:GetPlayers() do
			local character = player.Character
			if character and character:GetAttribute("Flashlight") == true and RoundState.CanAct(player) then
				if Gear.Drain(gearOf(player), now - last) then
					character:SetAttribute("Flashlight", false)
				end
				publish(player)
			end
		end
		last = now
	end
end

return EquipmentService
