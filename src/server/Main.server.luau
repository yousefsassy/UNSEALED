--!strict
-- Server bootstrap: ServerScriptService.Server.Main
-- Add each service ModuleScript (src/server/Services/<Name>.luau) to the list in dependency order.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Boot = require(ReplicatedStorage.Shared.Boot)

Boot("Server", {})
