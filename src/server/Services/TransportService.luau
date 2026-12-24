--!strict
-- The way down, the way up and the way out. RoundService steps it in its one tick and gives it the reconciled roster.
-- Lift (Config/Lift, src/shared/Ride): two cars that never move, one exactly above the other.
--   Idle --lever, everyone living aboard--> Boarding (stepping out cancels) --> Moving --> Idle on the other level
-- It goes down once (sets `descended`) and up once, with the evidence and its living carrier (sets `surfaced`). In
-- Venting it is dead: `surfaced` is set once everyone living and the case are above ground by the maintenance stair.
-- A ride: both cars are shut. The passengers are who was aboard when it left; each gets a ticket (Player attribute
-- Ride). At the agreed time every passenger's own client moves its own body by the exact offset, because a move by the
-- server alone visibly throws moving players back (prototype, docs/M8_B2_PLAN_083.md section 4.5). A client asks for
-- nothing and reports nothing: the server looks where each body is, and puts every passenger who is not in the other
-- car there itself, once shortly after the change of level and again on arrival. Nobody else is ever moved.
--   A passenger who dies or leaves is struck off. Nobody left alive: the car goes back and the ride never happened.
-- The seal (SiteService) is open only while the upper car stands in it, and the car's floor is solid before that.
-- Gate: whether the team may leave for good. RoundService ends the expedition.
-- Replicated: Workspace Lift = Departing | Moving | Cancelled, LiftEndsAt (server time), LiftReason, LiftMissing (names);
-- Player LiftRefusal (why a pull was refused) and LiftRefusalAt; Player Ride.
-- Studio only: BindableFunction ServerStorage.TransportTest.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local Chapter = require(ReplicatedStorage.Shared.Config.Chapter)
local Lift = require(ReplicatedStorage.Shared.Config.Lift)
local Ride = require(ReplicatedStorage.Shared.Ride)
local Expedition = require(script.Parent.Parent.Expedition)
local RateLimit = require(script.Parent.Parent.RateLimit)
local Within = require(script.Parent.Parent.Within)
local ChapterService = require(script.Parent.ChapterService)
local CharacterService = require(script.Parent.CharacterService)
local EvidenceService = require(script.Parent.EvidenceService)
local InteractionService = require(script.Parent.InteractionService)
local SiteService = require(script.Parent.SiteService)
local VaultService = require(script.Parent.VaultService)

type Entry = Expedition.Entry
type Mode = "Idle" | "Boarding" | "Moving"

local IS_STUDIO = RunService:IsStudio()

local TransportService = {}

local level: Ride.Level = "Top"
local mode: Mode = "Idle"
-- Server time (GetServerTimeNow). Boarding: departure; Moving: arrival; Idle: the lever is armed again.
local endsAt = 0
local checkAt = 0 -- Moving: when the server looks at the passengers (0: done)
local token = 0 -- of the last ride; only grows, over resets too
local passengers: { [number]: Model } = {} -- by user id: the body that was aboard at departure
local pulled: Player? = nil -- a valid pull, answered by the next step
local kept: { [Player]: { root: BasePart, at: number } } = {} -- bodies the server moved and still simulates

local levers: { [string]: BasePart } = {} -- by level
local prompts: { [string]: ProximityPrompt } = {}
local upper: Instance
local lower: Instance
local looks: { [BasePart]: { transparency: number, solid: boolean } } = {} -- as built
local dark: { Light } = {} -- shaft lights that shine into one car only: out during a ride
local stairwell: BasePart
local exit: BasePart
local shown: string? = nil
local leverLimit = RateLimit.new(Lift.LeverRate.Burst, Lift.LeverRate.PerSecond)

local function publish(status: string?, at: number?, reason: string?, names: { string }?)
	workspace:SetAttribute("Lift", status)
	workspace:SetAttribute("LiftEndsAt", at)
	workspace:SetAttribute("LiftReason", reason)
	workspace:SetAttribute("LiftMissing", if names and #names > 0 then table.concat(names, ", ") else nil)
end

local function show(folder: Instance, on: boolean)
	for _, item in folder:GetDescendants() do
		if item:IsA("BasePart") then
			local look = looks[item]
			item.Transparency = if on then look.transparency else 1
			if look.solid and on and item.Name == "Floor" then
				item.CanCollide, item.CanQuery = true, true -- at once: the seal opens right after this
			elseif look.solid then
				SiteService.SetSolid(item, on)
			end
		elseif item:IsA("Light") then
			item.Enabled = on
		end
	end
end

-- The upper car exists while it stands at the top, and during a ride. Runs after every change; does nothing twice.
local function apply()
	local moving = mode == "Moving"
	local above = ChapterService.Has("sealReleased") and (level == "Top" or moving)
	local key = `{above}{moving}{level}`
	if key ~= shown then
		shown = key
		show(upper.Body, above)
		show(upper.Gate, moving)
		show(upper.Shroud, moving)
		show(lower.Gate, moving or level == "Top")
		show(lower.Shroud, moving)
		for _, light in dark do
			light.Enabled = not moving
		end
		SiteService.CarAtTop(above)
	end
	prompts.Top.Enabled = above and mode == "Idle"
	prompts.Bottom.Enabled = level == "Bottom" and mode == "Idle"
end

local function clearTickets()
	for _, player in Players:GetPlayers() do
		player:SetAttribute("Ride", nil)
	end
	table.clear(passengers)
end

local function positionOf(entry: Entry): Vector3?
	if entry.status ~= "Alive" then
		return nil
	end
	local _, _, root = CharacterService.GetAlive(entry.player :: Player)
	return if root then root.Position else nil
end

local function who(roster: Expedition.Roster, there: (Vector3) -> boolean): { [number]: boolean }
	local set = {}
	for userId, entry in roster.entries do
		local position = positionOf(entry)
		set[userId] = position ~= nil and there(position)
	end
	return set
end

-- Why the car on this level does not leave for anybody; nil: it does.
local function locked(): string?
	if level == "Top" then
		return if not ChapterService.Has("sealReleased")
			then "sealed"
			elseif ChapterService.Has("descended") then "finished"
			else nil
	elseif not ChapterService.Has("evidence") then
		return "evidence"
	end
	return if ChapterService.Door("Seal") == "shut" then "dead" else nil -- Venting
end

local function liftExit(roster: Expedition.Roster): Expedition.Exit
	local holder = EvidenceService.Holder()
	return {
		locked = locked(),
		cargo = level == "Bottom",
		carrier = if holder then holder.UserId else nil,
		aboard = who(roster, function(position)
			return Ride.Aboard(level, position)
		end),
	}
end

local function refuse(player: Player, reason: string, names: { string }?)
	workspace:SetAttribute("LiftMissing", if names and #names > 0 then table.concat(names, ", ") else nil)
	player:SetAttribute("LiftRefusal", reason)
	player:SetAttribute("LiftRefusalAt", workspace:GetServerTimeNow())
end

-- A lever only asks; the next step decides. Returns why the pull did not count (tests).
local function onLever(at: Ride.Level, player: Player): string?
	if not leverLimit:Allow(player) then
		return "rate"
	end
	local reachable, why = InteractionService.CanReach(player, levers[at], Lift.LeverSlack)
	if not reachable then
		return why
	elseif at ~= level or mode ~= "Idle" then
		return "state"
	end
	pulled = pulled or player
	return nil
end

local function depart(roster: Expedition.Roster, now: number)
	mode, token = "Moving", token + 1
	endsAt = now + Lift.RideTime
	local swapAt = now + Lift.RideTime / 2
	checkAt = swapAt + Lift.CheckAfter
	local ticket = Ride.Write({ token = token, swapAt = swapAt, up = level == "Bottom" })
	for userId, entry in roster.entries do
		if entry.status == "Alive" then
			local player = entry.player :: Player
			passengers[userId] = entry.character
			player:SetAttribute("Ride", ticket)
		end
	end
	apply()
	publish("Moving", endsAt)
	print(`[Lift] ride {token} leaves {level} with {Expedition.Count(roster, "Alive")}`)
end

-- The ride is over and the car stands at `at`. Things lying in the other car come along.
local function stop(at: Ride.Level)
	level, mode, checkAt = at, "Idle", 0
	clearTickets()
	VaultService.Settle(level)
	apply()
end

-- The server's own move, for a passenger whose client did not do it. It takes the body over first, or the client's next
-- position would undo the move.
local function carryOver(player: Player, character: Model, root: BasePart, seat: number, now: number)
	local to = Ride.Other(level)
	root:SetNetworkOwner(nil)
	if Ride.Within(level, root.Position) then
		character:PivotTo(character:GetPivot() + Ride.Shift(to)) -- keeps the place in the car
	else
		character:PivotTo(CFrame.new(Ride.Seat(to, seat)) * root.CFrame.Rotation)
	end
	root.AssemblyLinearVelocity = Vector3.zero
	kept[player] = { root = root, at = now + Lift.KeepOwnership }
	print(`[Lift] ride {token}: server moved {player.UserId}`)
end

local function ride(roster: Expedition.Roster, now: number)
	local arrived, living = now >= endsAt, 0
	local look = arrived or (checkAt > 0 and now >= checkAt)
	if look then
		checkAt = 0
	end
	for userId, character in passengers do
		local entry = roster.entries[userId]
		local player = entry.player :: Player
		local _, _, root = CharacterService.GetAlive(player)
		if entry.status ~= "Alive" or entry.character ~= character or not root then
			passengers[userId] = nil
			player:SetAttribute("Ride", nil)
			continue
		end
		living += 1
		if look and not Ride.Within(Ride.Other(level), root.Position) then
			carryOver(player, character, root, table.find(roster.order, userId) :: number, now)
		end
	end
	if living == 0 then
		stop(level)
		EvidenceService.Settle()
		endsAt = 0
		publish(nil)
		print(`[Lift] ride {token}: nobody left alive, back to {level}`)
	elseif arrived then
		stop(Ride.Other(level))
		ChapterService.Complete(if level == "Bottom" then "descended" else "surfaced")
		EvidenceService.Settle()
		endsAt = 0
		publish(nil)
		print(`[Lift] ride {token} arrived at {level} with {living}`)
	end
end

-- Venting has no lift: the way up counts once everyone living and the case are out of the stair.
local function climbed(roster: Expedition.Roster)
	if ChapterService.Refusal("surfaced") ~= nil or ChapterService.Door("Seal") ~= "shut" then
		return
	end
	local function outside(position: Vector3): boolean
		return position.Y > Chapter.SurfaceY and not Within(stairwell, position)
	end
	local above = who(roster, outside)
	if
		outside(EvidenceService.Position())
		and Expedition.Count(roster, "Alive") > 0
		and #Expedition.Missing(roster, above) == 0
	then
		ChapterService.Complete("surfaced")
	end
end

-- Gives moved bodies back to their players' clients.
local function release(now: number)
	for player, body in kept do
		if now >= body.at or not body.root.Parent then
			kept[player] = nil
			if player.Parent == Players and body.root.Parent and body.root:CanSetNetworkOwnership() then
				body.root:SetNetworkOwner(player)
			end
		end
	end
end

-- RoundService's tick, during Expedition, right after it reconciled the roster. Never yields.
function TransportService.Step(roster: Expedition.Roster)
	local now = workspace:GetServerTimeNow()
	release(now)
	climbed(roster)
	if mode == "Moving" then
		return ride(roster, now)
	end
	local player = pulled
	pulled = nil
	if mode == "Idle" and endsAt > 0 and now >= endsAt then
		endsAt = 0
		publish(nil)
	end
	if mode == "Idle" and not player then
		return
	end
	local exits = liftExit(roster)
	local refusal = Expedition.Eligibility(roster, exits)
	local names = if refusal == "aboard" then Expedition.Missing(roster, exits.aboard) else nil
	if mode == "Boarding" then
		if refusal then
			mode, endsAt = "Idle", now + Lift.RearmTime
			publish("Cancelled", endsAt, refusal, names)
			apply()
			print(`[Lift] departure cancelled: {refusal}`)
		elseif now >= endsAt then
			depart(roster, now)
		end
	elseif endsAt > 0 then
		refuse(player :: Player, "rearming")
	elseif refusal then
		refuse(player :: Player, refusal, names)
	else
		mode, endsAt = "Boarding", now + Lift.BoardingTime
		publish("Departing", endsAt)
		apply()
		print(`[Lift] leaves {level} in {Lift.BoardingTime} s`)
	end
end

-- No body may be loaded while this is true: it would appear on the level the team is leaving.
function TransportService.Busy(): boolean
	return mode ~= "Idle"
end

-- Whether the team may leave the chapter now: nil, or why not and who is missing.
function TransportService.Gate(roster: Expedition.Roster): (string?, { string })
	local holder = EvidenceService.Holder()
	local onRoad = who(roster, function(position)
		return Within(exit, position)
	end)
	local refusal = Expedition.Eligibility(roster, {
		locked = if ChapterService.Has("broadcastDone") then nil else "closed",
		cargo = true,
		carrier = if holder then holder.UserId else nil,
		aboard = onRoad,
	})
	return refusal, Expedition.Missing(roster, onRoad)
end

-- RoundService, after the chapter's reset. Never yields.
function TransportService.Reset()
	level, mode, endsAt, checkAt, pulled = "Top", "Idle", 0, 0, nil
	table.clear(kept)
	clearTickets()
	publish(nil)
	apply()
end

function TransportService.Init()
	local chapter = workspace:WaitForChild("M8Chapter")
	stairwell, exit = chapter.Stairwell, chapter.Exit
	upper, lower = chapter.Lift.Upper, chapter.Lift.Lower
	local room = workspace:WaitForChild("Facility"):WaitForChild("Rooms"):WaitForChild("FreightElevator")
	levers.Bottom = room:WaitForChild("Props"):WaitForChild("LiftLever") :: BasePart
	levers.Top = upper.Body.Lever
	for _, name in { "BeaconWest", "BeaconEast", "ShaftLight" } do
		table.insert(dark, room.Lights[name]:FindFirstChildWhichIsA("Light", true) :: Light)
	end
	for _, folder in { upper, lower } do
		for _, item in folder:GetDescendants() do
			if item:IsA("BasePart") then
				looks[item] = { transparency = item.Transparency, solid = item.CanCollide }
			end
		end
	end
	for at, lever in levers do
		local prompt = lever:FindFirstChildWhichIsA("ProximityPrompt", true)
		assert(prompt, `TransportService: the {at} lever has no prompt`)
		prompts[at] = prompt
		prompt.Triggered:Connect(function(player: Player)
			onLever(at :: Ride.Level, player)
		end)
	end
	ChapterService.OnChanged(apply)
	Players.PlayerRemoving:Connect(function(player: Player)
		leverLimit:Forget(player)
		kept[player] = nil
	end)
	if IS_STUDIO then
		local hook = Instance.new("BindableFunction")
		hook.Name = "TransportTest"
		hook.OnInvoke = function(command: string?, players: { Player }?, at: Ride.Level?): any
			local answers = {}
			if command == "Lever" then -- every server check applies; all in one frame
				for i, player in players :: { Player } do
					answers[i] = onLever(at or level, player) or "asked"
				end
			end
			local aboard = {}
			for userId in passengers do
				table.insert(aboard, userId)
			end
			local keeping = 0
			for _ in kept do
				keeping += 1
			end
			return {
				Answers = answers,
				Level = level,
				Mode = mode,
				Token = token,
				Passengers = aboard,
				Kept = keeping,
				EndsIn = if endsAt > 0 then endsAt - workspace:GetServerTimeNow() else nil,
			}
		end
		hook.Parent = ServerStorage
	end
end

return TransportService
