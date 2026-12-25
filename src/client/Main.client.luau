--!strict
-- Client bootstrap: StarterPlayer.StarterPlayerScripts.Client.Main
-- Add each controller ModuleScript (src/client/Controllers/<Name>.luau) to the list in dependency order.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Boot = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Boot"))

Boot("Client", {
	script.Parent:WaitForChild("Controllers"):WaitForChild("CharacterController"),
	script.Parent:WaitForChild("Controllers"):WaitForChild("NightController"),
	script.Parent:WaitForChild("Controllers"):WaitForChild("FlashlightController"),
	script.Parent:WaitForChild("Controllers"):WaitForChild("EquipmentController"),
	script.Parent:WaitForChild("Controllers"):WaitForChild("ChapterController"),
	script.Parent:WaitForChild("Controllers"):WaitForChild("JournalController"),
	script.Parent:WaitForChild("Controllers"):WaitForChild("InteractionController"),
	script.Parent:WaitForChild("Controllers"):WaitForChild("ElectricalTaskController"),
	script.Parent:WaitForChild("Controllers"):WaitForChild("PianoController"),
	script.Parent:WaitForChild("Controllers"):WaitForChild("VaultController"),
	script.Parent:WaitForChild("Controllers"):WaitForChild("EvidenceController"),
	script.Parent:WaitForChild("Controllers"):WaitForChild("RideController"),
	script.Parent:WaitForChild("Controllers"):WaitForChild("MovementAudioController"),
	script.Parent:WaitForChild("Controllers"):WaitForChild("ListenerAudioController"),
	script.Parent:WaitForChild("Controllers"):WaitForChild("MournerController"),
	script.Parent:WaitForChild("Controllers"):WaitForChild("HidingController"),
	script.Parent:WaitForChild("Controllers"):WaitForChild("RoundController"),
})
