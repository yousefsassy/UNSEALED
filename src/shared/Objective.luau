--!strict
-- What the players could do next, from the replicated chapter state (pure; no Instances, no clock). Spec:
-- tests/Objective.spec.luau, and tests/Chapter.spec.luau asks it in every reachable state. Words: Config/Journal.
-- It names goals, never answers, and never something the chapter would refuse.
local Chapter = require(script.Parent.Config.Chapter)
local Journal = require(script.Parent.Config.Journal)

local Objective = {}

export type Lead = { Goal: string, Hint: string, Fact: string? }
type Facts = { [string]: boolean }
-- outside: on the road before the outer gate. underground: this viewer (Shared/Zones). case: the evidence's State.
export type View = { facts: Facts, escape: string?, outside: boolean, underground: boolean, case: string? }

local NOTES = { "clueInscription", "cluePhotograph", "clueSongbook" } -- two of these hold her missing notes

-- B2 only: what the stand-in piano asks for beyond the duet's own needs. The real duet never refuses over an unread clue
-- (owner, #083), so this goes away with the stand-in in C1. StandInService asks it too.
function Objective.Melody(facts: Facts): boolean
	local notes = 0
	for _, clue in NOTES do
		notes += if facts[clue] then 1 else 0
	end
	return notes >= 2 and facts.clueTicket == true
end

local function met(facts: Facts, needs: { string }): boolean
	for _, need in needs do
		if not facts[need] then
			return false
		end
	end
	return true
end

-- The final act has one goal at a time.
local function wayOut(view: View): Lead
	local facts, case = view.facts, view.case
	if facts.broadcastStarted and not facts.broadcastDone then
		return Journal.Sending
	elseif case == "Dropped" then
		return Journal.Recover.Dropped
	elseif case == "Safe" then
		return if facts.broadcastDone then Journal.Recover.Beside else Journal.Recover.Safe
	elseif facts.broadcastDone then
		return Journal.Leave
	elseif facts.surfaced then
		return Journal.Send
	elseif view.escape == "Venting" and not view.underground then
		return Journal.WaitAbove
	end
	return Journal.WayUp[view.escape :: string]
end

-- Everything open now, the headline first. Empty only once the chapter is over.
function Objective.Leads(view: View): { Lead }
	local facts = view.facts
	if facts.escaped then
		return {}
	elseif facts.evidence then
		return { wayOut(view) }
	elseif view.outside then
		return { Journal.Arrival } -- also for whoever returns on the road while the others are inside
	end
	local leads: { Lead } = {}
	for _, lead in Journal.Leads do
		if facts[lead.Fact] or not met(facts, Chapter.Facts[lead.Fact].Needs) then
			continue
		elseif lead.After and not facts[lead.After] then
			continue
		end
		local shown: Lead = if lead.Fact == "duet" and not Objective.Melody(facts) then Journal.Notes else lead
		local last = leads[#leads]
		if not (last and last.Goal == shown.Goal) then
			table.insert(leads, shown)
		end
	end
	return leads
end

return Objective
