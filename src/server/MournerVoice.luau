--!strict
-- When the Mourner speaks (pure: no Instances, no clock of its own; #098). Spec: tests/MournerVoice.spec. Lines and how
-- often: Config/MournerVoice. MournerService tells it what she does; it answers with `line` and `count` (a new number:
-- something new to say, or, with no line, silence). It only watches: nothing here changes what she does, and no line says
-- what she does not know.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Lines = require(ReplicatedStorage.Shared.Config.MournerVoice)

local HEARD = 0.7 -- of a line's reach: beyond that nobody makes out the words

-- near: studs to the closest living player. standing: at an errand's place. looks: she has reached what she came to look
-- at. last: the last beat of a scene. songs: how often she has begun to hum the tune.
export type Seen = {
	state: string,
	errand: string?,
	standing: boolean,
	looks: boolean,
	scene: string?,
	last: boolean,
	guarded: boolean,
	songs: number,
	near: number,
}

local MournerVoice = {}

function MournerVoice.new()
	return {
		line = nil :: string?,
		count = 0,
		victim = nil :: number?, -- UserId, of a catch
		ends = -math.huge,
		at = {} :: { [string]: number }, -- when each was last begun
		hunt = {} :: { [string]: boolean }, -- said since she was last calm
		state = "Return",
		songs = 0,
		hunted = false,
		lost = false, -- searches for somebody she hunted, and has not called them yet
		wrongs = 0, -- answers at the piano
		upset = false, -- on her way to see who played it wrong again
	}
end
export type Voice = typeof(MournerVoice.new())

local function cut(v: Voice, rank: number, now: number)
	if v.line and now < v.ends and Lines[v.line].Rank <= rank then
		v.line, v.victim, v.ends = nil, nil, now
		v.count += 1
	end
end

local function say(v: Voice, name: string, now: number, near: number?): boolean
	local line = Lines[name]
	local last = v.at[name]
	if last and (line.Once or (line.Every and now - last < line.Every)) or (line.PerHunt and v.hunt[name]) then
		return false
	elseif line.Near and (near or math.huge) > line.Reach.Max * HEARD then
		return false
	end
	local current = if v.line and now < v.ends then Lines[v.line].Rank else 0
	if line.Rank < current or (line.Rank == current and current < 4) then
		return false
	end
	v.line, v.victim, v.ends = name, nil, now + line.To
	v.at[name], v.hunt[name] = now, true
	v.count += 1
	return true
end

function MournerVoice.Tick(v: Voice, seen: Seen, now: number)
	local before, state = v.state, seen.state
	v.state = state
	if seen.guarded or seen.songs ~= v.songs then
		v.songs = seen.songs
		cut(v, 4, now) -- never over the tune
		if seen.guarded then
			return
		end
	end
	if state == "Routine" or state == "Return" then
		table.clear(v.hunt)
	end
	if state ~= "Alerted" and state ~= "Approach" then
		v.upset = false
	end
	v.lost = state == "Search" and (v.lost or before == "Hunt")

	if state == "Hunt" and before ~= "Hunt" and before ~= "Closet" then
		v.hunted = true
		cut(v, 2, now) -- in the middle of a word
		say(v, "GetOut", now)
	elseif state == "Closet" and before ~= "Closet" then
		say(v, "Wrong", now)
	elseif v.lost then -- as soon as "Get out" is over
		v.lost = not say(v, "ComeOut", now, seen.near)
	elseif state == "Return" and before == "Search" and v.hunted then
		say(v, "Worse", now, seen.near)
	elseif state == "Routine" and seen.errand == "gate" and seen.standing then
		say(v, "Crazy", now, seen.near)
	elseif seen.scene == "Window" and seen.last then
		say(v, "Where", now, seen.near)
	elseif v.upset and state == "Approach" and seen.looks then
		v.upset = false
		say(v, "Nerves", now, seen.near)
	end
end

-- A wrong answer. The first one keeps its own scene (S2.2, not built).
function MournerVoice.WrongAnswer(v: Voice)
	v.wrongs += 1
	v.upset = v.wrongs > 1
end

-- She has found the body in the closet: the last chance.
function MournerVoice.Found(v: Voice, now: number)
	say(v, "Laugh", now)
end

-- She leaves a closet without having found the one inside.
function MournerVoice.Missed(v: Voice, now: number)
	cut(v, 2, now)
	say(v, "Help", now)
end

function MournerVoice.Catch(v: Voice, victim: number, now: number)
	if not say(v, "CatchFirst", now) then
		say(v, "CatchLater", now)
	end
	v.victim = victim
end

return MournerVoice
