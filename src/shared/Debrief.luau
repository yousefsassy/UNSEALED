--!strict
-- Pure debrief text (M6 P4) from the replicated results record (Workspace Results: the server's frozen
-- Expedition.Snapshot as JSON). No Instances. Spec: tests/Debrief.spec.luau.
-- The evidence is the result; the artifact is optional. Shows only what the record holds: the cargo exists only on
-- Success, so a failed expedition never names loot.
local Debrief = {}

export type View = {
	serial: string,
	success: boolean,
	outcome: string,
	rows: { { string } }, -- { key, value }
	agents: { { string } }, -- { name, status label }
}

-- Status labels. Status and connection are separate in the record: a death stays KIA after a disconnect.
local LABELS = {
	Extracted = "EXTRACTED",
	Dead = "KIA",
	Left = "DISCONNECTED",
	Failed = "NOT DEPLOYED",
}

function Debrief.Serial(epoch: number): string
	return string.format("%04d", epoch)
end

-- mm:ss, whole seconds (minutes keep counting past 59).
function Debrief.Clock(seconds: number): string
	local total = math.max(0, math.floor(seconds))
	return string.format("%02d:%02d", total // 60, total % 60)
end

function Debrief.Status(status: any): string
	return LABELS[status] or "UNACCOUNTED"
end

-- nil when the record is not a results record (missing or malformed).
function Debrief.Build(record: any): View?
	if
		type(record) ~= "table"
		or type(record.epoch) ~= "number"
		or type(record.duration) ~= "number"
		or type(record.agents) ~= "table"
	then
		return nil
	end
	local run = if type(record.run) == "table" then record.run else {}
	local success = record.outcome == "Success" and type(run.carrier) == "number"
	local cargo = if success and type(record.cargo) == "table" then record.cargo else nil
	local agents, recovered, deployed = {}, 0, 0
	local carrier = "UNKNOWN"
	for _, agent in record.agents do
		local name = tostring(agent.name)
		table.insert(agents, { name, Debrief.Status(agent.status) })
		if agent.status ~= "Failed" then
			deployed += 1
		end
		if agent.status == "Extracted" then
			recovered += 1
		end
		if success and agent.userId == run.carrier then
			carrier = name
		end
	end
	local rows = { { "DURATION", Debrief.Clock(record.duration) } }
	if success then
		table.insert(rows, { "EVIDENCE", "RECOVERED" })
		table.insert(rows, { "CARRIER", carrier })
	else
		table.insert(rows, { "EVIDENCE", "NOT RECOVERED" })
	end
	table.insert(rows, {
		"ARTIFACT",
		if cargo
			then `{string.upper(tostring(cargo.name))} · CLASS {string.upper(tostring(cargo.rarity))}`
			else "NOT RECOVERED",
	})
	table.insert(rows, { "PERSONNEL RECOVERED", `{recovered} / {deployed}` })
	if type(run.returns) == "number" then
		table.insert(rows, { "RETURNS USED", tostring(run.returns) })
	end
	return {
		serial = Debrief.Serial(record.epoch),
		success = success,
		outcome = if success then "EXTRACTION COMPLETE" else "EXPEDITION FAILED",
		rows = rows,
		agents = agents,
	}
end

return Debrief
