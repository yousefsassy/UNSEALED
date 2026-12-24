--!strict
-- One player's flashlight and batteries (pure rules; no Instances, no clock). Spec: tests/Gear.spec.luau. Values:
-- Config/Flashlight.Battery. Owner: EquipmentService.
-- Every supply spot gives each player one thing per expedition, so nobody can empty the station for the others.
-- Spares stay where their owner dies; the flashlight and the battery in it do not.
-- Every change returns nil, or why it was refused.
local Gear = {}

export type Config = { Life: number, Start: number, MaxSpares: number }
export type Gear = { light: boolean, charge: number, spares: number, taken: { [string]: boolean } }

function Gear.New(): Gear
	return { light = false, charge = 0, spares = 0, taken = {} }
end

-- A supply spot: the flashlight, or one battery.
function Gear.Take(gear: Gear, spot: string, config: Config): string?
	if gear.taken[spot] then
		return "taken"
	elseif spot == "Flashlight" then
		gear.light, gear.charge = true, config.Start
	elseif Gear.Add(gear, 1, config) == 0 then
		return "full"
	end
	gear.taken[spot] = true
	return nil
end

-- Spares found on the ground. Returns how many fitted.
function Gear.Add(gear: Gear, count: number, config: Config): number
	local fits = math.min(count, config.MaxSpares - gear.spares)
	gear.spares += fits
	return fits
end

-- Lighting it with an empty battery loads a spare.
function Gear.Light(gear: Gear, config: Config): string?
	if not gear.light then
		return "nolight"
	elseif gear.charge <= 0 then
		if gear.spares == 0 then
			return "flat"
		end
		gear.spares -= 1
		gear.charge = config.Life
	end
	return nil
end

-- Seconds of light used. True: it has just gone out.
function Gear.Drain(gear: Gear, seconds: number): boolean
	local before = gear.charge
	gear.charge = math.max(0, before - seconds)
	return before > 0 and gear.charge == 0
end

-- Death: how many spares stay behind.
function Gear.Drop(gear: Gear): number
	local count = gear.spares
	gear.spares = 0
	return count
end

return Gear
