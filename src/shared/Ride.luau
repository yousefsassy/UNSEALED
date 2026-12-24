--!strict
-- A lift ride, shared by TransportService (server) and RideController (client). Pure; spec: tests/Ride.spec.luau.
-- Ticket: the Player attribute Ride, written by the server alone. It names the ride (a number that only grows), the
-- server time at which this passenger changes level, and the direction. A client acts on each number once, and only on
-- its own body; it sends nothing back. The server looks where the body is.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Lift = require(ReplicatedStorage.Shared.Config.Lift)

local Ride = {}

export type Level = "Top" | "Bottom"
export type Ticket = { token: number, swapAt: number, up: boolean }

function Ride.Write(ticket: Ticket): string
	return `{ticket.token};{ticket.swapAt};{if ticket.up then 1 else 0}`
end

function Ride.Read(value: any): Ticket?
	if type(value) ~= "string" then
		return nil
	end
	local token, swapAt, up = string.match(value, "^(%d+);([%d%.]+);([01])$")
	local number, at = tonumber(token), tonumber(swapAt)
	return if number and at then { token = number, swapAt = at, up = up == "1" } else nil
end

function Ride.Other(level: Level): Level
	return if level == "Top" then "Bottom" else "Top"
end

-- What a passenger is moved by to reach a level.
function Ride.Shift(to: Level): Vector3
	return Vector3.new(0, if to == "Top" then Lift.Offset else -Lift.Offset, 0)
end

-- In the car of that level.
function Ride.Within(level: Level, position: Vector3): boolean
	local height = position.Y - Lift.Floor[level]
	return math.abs(position.X) <= Lift.HalfWidth
		and position.Z >= Lift.North
		and position.Z <= Lift.South
		and height >= 0
		and height <= Lift.Height
end

-- In the car and clear of its open door: south above, north below.
function Ride.Aboard(level: Level, position: Vector3): boolean
	local gap = if level == "Top" then Lift.South - position.Z else position.Z - Lift.North
	return Ride.Within(level, position) and gap >= Lift.DoorMargin
end

-- A free place in the car for a passenger (1 to 4) who has to be put there.
function Ride.Seat(level: Level, index: number): Vector3
	return Vector3.new(
		if index % 2 == 1 then -4 else 4,
		Lift.Floor[level] + 3.5,
		(Lift.North + Lift.South) / 2 + (if index <= 2 then -3 else 3)
	)
end

return Ride
