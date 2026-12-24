--!strict
-- The replicated chapter state (Workspace Chapter, one JSON snapshot written by ChapterService), with sets for lookups.
local HttpService = game:GetService("HttpService")

export type View = {
	facts: { [string]: boolean },
	circuits: { [string]: boolean },
	escape: string?,
	checkpoint: string?,
	since: number, -- server time of the last new fact
}

local source: any = nil
local view: View = { facts = {}, circuits = {}, since = 0 }

local function set(list: any): { [string]: boolean }
	local names = {}
	for _, name in list or {} do
		names[name] = true
	end
	return names
end

return function(): View
	local json = workspace:GetAttribute("Chapter")
	if json ~= source and type(json) == "string" then
		source = json
		local raw = HttpService:JSONDecode(json)
		view = {
			facts = set(raw.facts),
			circuits = set(raw.circuits),
			escape = raw.escape,
			checkpoint = raw.checkpoint,
			since = raw.since or 0,
		}
	end
	return view
end
