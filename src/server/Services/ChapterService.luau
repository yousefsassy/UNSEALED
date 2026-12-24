--!strict
-- The expedition's chapter state: the only writer of facts, circuits, the escape state and the secured checkpoint.
-- Rules: src/server/Chapter.luau. It touches no parts, players or phases; others read it or subscribe (OnChanged).
-- Complete is the whole contract for a puzzle or scene: C1, C2 and C3a replace B2's stand-ins and call the same function.
-- The caller checks reach; this checks the round, the player and the rules, and changes state with no yield in between.
-- Replicated (server-written): Workspace Chapter = one JSON snapshot { facts, circuits, escape, checkpoint, since }. since:
-- server time of the last new fact, for the objective's hints after a long stall.
-- RoundService: Reset() prepares a new expedition, Begin() when it starts.
-- Studio only: ServerStorage attribute EscapeState (Blackout | Lockdown | Venting) and BindableFunction
-- ServerStorage.ChapterTest. Neither has any effect outside Studio.
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local Chapter = require(script.Parent.Parent.Chapter)
local Config = require(ReplicatedStorage.Shared.Config.Chapter)
local RoundState = require(script.Parent.Parent.RoundState)

local IS_STUDIO = RunService:IsStudio()

local ChapterService = {}

local state = Chapter.New()
local since = 0
local listeners: { () -> () } = {}

local function keys(set: { [string]: any }): { string }
	local list = {}
	for name in set do
		table.insert(list, name)
	end
	table.sort(list)
	return list
end

local function changed()
	workspace:SetAttribute(
		"Chapter",
		HttpService:JSONEncode({
			facts = keys(state.facts),
			circuits = keys(state.circuits),
			escape = state.escape,
			checkpoint = state.checkpoint,
			since = since,
		})
	)
	for _, listener in listeners do
		listener()
	end
end

local function escapeState(): string
	local override = if IS_STUDIO then ServerStorage:GetAttribute("EscapeState") else nil
	if type(override) == "string" and table.find(Config.Escape.States, override) then
		return override
	end
	return Config.Escape.Default
end

local function blocked(player: Player?): string?
	if not RoundState.Active() then
		return "phase"
	elseif player and not RoundState.CanAct(player) then
		return "inactive"
	end
	return nil
end

-- Sets a fact. nil: done. Otherwise why not ("done" when it already was).
function ChapterService.Complete(fact: string, player: Player?): string?
	local refusal = blocked(player) or Chapter.Complete(state, fact, escapeState())
	if refusal then
		return refusal
	end
	since = workspace:GetServerTimeNow()
	print(`[Chapter] {fact}{if fact == "evidence" then ` ({state.escape})` else ""}`)
	changed()
	return nil
end

function ChapterService.SetCircuit(name: string, on: boolean, player: Player?): string?
	local refusal = blocked(player) or Chapter.SetCircuit(state, name, on)
	if refusal then
		return refusal
	end
	print(`[Chapter] circuit {name} {if on then "on" else "off"}`)
	changed()
	return nil
end

function ChapterService.Secure(checkpoint: string): string?
	local refusal = blocked() or Chapter.Secure(state, checkpoint)
	if refusal then
		return refusal
	end
	print(`[Chapter] checkpoint {checkpoint}`)
	changed()
	return nil
end

-- Why the fact cannot be set now, by the chapter's rules alone; nil: it can.
function ChapterService.Refusal(fact: string): string?
	return Chapter.Refusal(state, fact)
end

function ChapterService.Has(fact: string): boolean
	return state.facts[fact] == true
end

-- Read only.
function ChapterService.Facts(): { [string]: boolean }
	return state.facts
end

function ChapterService.Checkpoint(): string
	return state.checkpoint
end

function ChapterService.Door(door: string): Chapter.Door
	return Chapter.Door(state, door)
end

function ChapterService.Lit(): boolean
	return Chapter.Lit(state)
end

function ChapterService.ReturnPad(near: { [string]: boolean }?): string?
	return Chapter.ReturnPad(state, near)
end

-- For the results.
function ChapterService.Summary(): ({ string }, string?)
	return keys(state.facts), state.escape
end

-- Runs synchronously after every change and after a reset. A listener must not yield or change the chapter.
function ChapterService.OnChanged(listener: () -> ())
	table.insert(listeners, listener)
end

function ChapterService.Reset()
	state = Chapter.New()
	changed()
end

function ChapterService.Begin()
	since = workspace:GetServerTimeNow()
	changed()
end

function ChapterService.Init()
	if IS_STUDIO then
		local hook = Instance.new("BindableFunction")
		hook.Name = "ChapterTest"
		hook.OnInvoke = function(command: string?, a: any, b: any): any
			local refusal
			if command == "Complete" then
				refusal = ChapterService.Complete(a, b)
			elseif command == "Circuit" then
				refusal = ChapterService.SetCircuit(a, b)
			elseif command == "Secure" then
				refusal = ChapterService.Secure(a)
			end
			local doors = {}
			for door in Config.Doors do
				doors[door] = Chapter.Door(state, door)
			end
			return {
				Refusal = refusal,
				Facts = keys(state.facts),
				Circuits = keys(state.circuits),
				Escape = state.escape,
				Checkpoint = state.checkpoint,
				Column = Chapter.Column(state),
				Doors = doors,
				Pad = Chapter.ReturnPad(state),
				Lit = Chapter.Lit(state),
			}
		end
		hook.Parent = ServerStorage
	end
end

return ChapterService
