--!strict
-- The replicated chapter state (Workspace Chapter, one JSON snapshot written by ChapterService), with sets for lookups,
-- and what was read at the places of the duet (Workspace Clues, by PianoService).
local HttpService = game:GetService("HttpService")

export type View = {
	facts: { [string]: boolean },
	circuits: { [string]: boolean },
	escape: string?,
	checkpoint: string?,
	since: number, -- server time of the last new fact
	clues: { [string]: string }, -- by fact
}

local source: any, read: any = nil, nil
local view: View = { facts = {}, circuits = {}, since = 0, clues = {} }

local function set(list: any): { [string]: boolean }
	local names = {}
	for _, name in list or {} do
		names[name] = true
	end
	return names
end

return function(): View
	local json, clues = workspace:GetAttribute("Chapter"), workspace:GetAttribute("Clues")
	if (json ~= source or clues ~= read) and type(json) == "string" then
		source, read = json, clues
		local raw = HttpService:JSONDecode(json)
		view = {
			facts = set(raw.facts),
			circuits = set(raw.circuits),
			escape = raw.escape,
			checkpoint = raw.checkpoint,
			since = raw.since or 0,
			clues = if type(clues) == "string" then HttpService:JSONDecode(clues) else {},
		}
	end
	return view
end
