--!strict
-- Validated client-to-server RemoteEvents (Listen) and server-to-client ones (Send), created as ReplicatedStorage.Remotes.<name>.
-- Every request passes, in order: per-player rate limit -> exact argument count -> one validator per argument
-- -> handler (state, target and distance checks). The handler returns nil to accept or a short reason to reject.
-- Rejections are warned at most once per second per remote; in Studio the remote also counts Accepted/Rejected
-- and keeps LastRejection as attributes, so tests can read them. An unreliable remote (cosmetic streams only) is
-- checked the same way but never warns: late and reordered packets are normal there.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local RateLimit = require(script.Parent.RateLimit)

export type Validator = (value: any) -> boolean
export type Rate = { Burst: number, PerSecond: number }

local IS_STUDIO = RunService:IsStudio()

local Remote = {}

local folder: Folder? = nil

local function getFolder(): Folder
	if not folder then
		local created = Instance.new("Folder")
		created.Name = "Remotes"
		created.Parent = ReplicatedStorage
		folder = created
		return created
	end
	return folder
end

local function count(remote: RemoteEvent, attribute: string)
	remote:SetAttribute(attribute, ((remote:GetAttribute(attribute) :: number?) or 0) + 1)
end

-- A server-to-client RemoteEvent (ReplicatedStorage.Remotes.<name>). It has no OnServerEvent handler, so nothing a
-- client fires at it reaches the server. Callers send only server-built, per-player payloads.
function Remote.Send(name: string): RemoteEvent
	local remote = Instance.new("RemoteEvent")
	remote.Name = name
	remote.Parent = getFolder()
	return remote
end

function Remote.Listen(
	name: string,
	rate: Rate,
	validators: { Validator },
	handler: (Player, ...any) -> string?,
	unreliable: boolean?
): RemoteEvent
	-- Both classes share the API used here.
	local remote = Instance.new(if unreliable then "UnreliableRemoteEvent" else "RemoteEvent") :: RemoteEvent
	remote.Name = name
	remote.Parent = getFolder()

	local limiter = RateLimit.new(rate.Burst, rate.PerSecond)
	local lastWarn = -math.huge

	local function reject(player: Player, reason: string)
		if IS_STUDIO then
			count(remote, "Rejected")
			remote:SetAttribute("LastRejection", reason)
		end
		local now = os.clock()
		if not unreliable and now - lastWarn >= 1 then
			lastWarn = now
			warn(`[Remote] {name} rejected from {player.UserId}: {reason}`)
		end
	end

	remote.OnServerEvent:Connect(function(player: Player, ...: any)
		if not limiter:Allow(player) then
			return reject(player, "rate")
		end
		if select("#", ...) ~= #validators then
			return reject(player, "argcount")
		end
		for i, validate in validators do
			if not validate((select(i, ...))) then
				return reject(player, `arg{i}`)
			end
		end
		local reason = handler(player, ...)
		if reason then
			return reject(player, reason)
		end
		if IS_STUDIO then
			count(remote, "Accepted")
		end
		return
	end)

	Players.PlayerRemoving:Connect(function(player: Player)
		limiter:Forget(player)
	end)

	return remote
end

return Remote
