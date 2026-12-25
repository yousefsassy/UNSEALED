--!strict
-- Server bootstrap: ServerScriptService.Server.Main
-- Add each service ModuleScript (src/server/Services/<Name>.luau) to the list in dependency order.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Boot = require(ReplicatedStorage.Shared.Boot)

Boot("Server", {
	script.Parent.Services.CharacterService,
	script.Parent.Services.NoiseService,
	script.Parent.Services.ChapterService,
	script.Parent.Services.InteractionService,
	script.Parent.Services.SiteService,
	script.Parent.Services.VaultService,
	script.Parent.Services.TaskService,
	script.Parent.Services.StandInService,
	script.Parent.Services.EvidenceService,
	script.Parent.Services.EquipmentService,
	script.Parent.Services.TransportService,
	script.Parent.Services.ListenerService,
	script.Parent.Services.HouseService,
	script.Parent.Services.HidingService,
	script.Parent.Services.PhotographService,
	script.Parent.Services.MournerService,
	script.Parent.Services.PianoService,
	script.Parent.Services.NightTestService, -- horror test
	script.Parent.Services.RoundService,
	script.Parent.Services.SpectatorService,
})
