--!strict
-- When a cue to one player may turn into harm (pure; time is explicit). Spec: tests/Warnings.spec. Values: Config/Mourner
-- Cues and Allowance. Contract: docs/m8_c1a/ACCEPTANCE_NOTES_088B.md section 2.
-- The client answers once a cue is on its screen. An answer is a claim by that client, not proof that a person saw
-- anything. It moves the deadline; its absence only delays it, so silence is never immunity:
--   answered within Wait   -> due Lead after the answer
--   answered later         -> due Lead after the answer, paid from the player's allowance for the expedition
--   not answered           -> due Wait + Lead after sending, and Confirmed stays false: such a death is allowed by the rules
--                             but never counts as a fair one in a test
-- Never sooner than Least after sending.
local Warnings = {}

export type Rule = { Lead: number, Wait: number, Least: number }
export type Entry = {
	id: number,
	kind: string,
	player: any,
	sentAt: number,
	answeredAt: number?,
	due: number,
}
export type Warnings = {
	rules: { [string]: Rule },
	allowance: number,
	spent: { [any]: number },
	open: { [number]: Entry },
	seq: number,
}

function Warnings.new(rules: { [string]: Rule }, allowance: number): Warnings
	return { rules = rules, allowance = allowance, spent = {}, open = {}, seq = 0 }
end

function Warnings.Send(w: Warnings, kind: string, player: any, now: number): Entry
	local rule = w.rules[kind]
	w.seq += 1
	local entry = {
		id = w.seq,
		kind = kind,
		player = player,
		sentAt = now,
		answeredAt = nil,
		due = now + math.max(rule.Wait + rule.Lead, rule.Least),
	}
	w.open[entry.id] = entry
	return entry
end

-- The player's client says cue `id` is on screen. Returns why that is refused, or nil.
function Warnings.Answer(w: Warnings, player: any, id: number, now: number): string?
	local entry = w.open[id]
	if not entry then
		return "unknown"
	elseif entry.player ~= player then
		return "notyours"
	elseif entry.answeredAt then
		return "twice"
	elseif now >= entry.due then
		return "late"
	end
	local rule = w.rules[entry.kind]
	local due = math.max(now + rule.Lead, entry.sentAt + rule.Least)
	if due > entry.due then
		local left = w.allowance - (w.spent[player] or 0)
		local extra = math.min(due - entry.due, left)
		w.spent[player] = (w.spent[player] or 0) + extra
		due = entry.due + extra
	end
	entry.answeredAt, entry.due = now, due
	return nil
end

-- Whether the full lead has passed since the client's answer.
function Warnings.Confirmed(w: Warnings, entry: Entry, now: number): boolean
	return entry.answeredAt ~= nil and now - entry.answeredAt >= w.rules[entry.kind].Lead
end

function Warnings.Close(w: Warnings, entry: Entry?)
	if entry then
		w.open[entry.id] = nil
	end
end

function Warnings.Forget(w: Warnings, player: any)
	for id, entry in w.open do
		if entry.player == player then
			w.open[id] = nil
		end
	end
end

return Warnings
