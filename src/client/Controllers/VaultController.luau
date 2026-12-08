--!strict
-- Client side of the vault (see VaultService). The opening itself is server-driven (door parts and lights replicate),
-- so this controller only draws text from VaultDoor's replicated attributes:
--   Holder (UserId) changes -> a short caption for everyone ("ARTIFACT RECOVERED" / "ARTIFACT DROPPED"), and a small
--   carry line for the carrier. Identity comes from the Artifact attribute and Config/Artifacts.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config")
local Artifacts = require(Config:WaitForChild("Artifacts"))
local Vault = require(Config:WaitForChild("Vault"))

local player = Players.LocalPlayer

-- VISUAL_DIRECTION palette: shadow plate, stencil grey, sodium amber.
local SHADOW = Color3.fromHex("07090B")
local STENCIL = Color3.fromHex("B8C0C6")
local AMBER = Color3.fromHex("E8A64A")
local MONO_BOLD = Font.new("rbxasset://fonts/families/RobotoMono.json", Enum.FontWeight.Bold)

local VaultController = {}

local caption: TextLabel
local carry: TextLabel
local captionToken = 0

local function find(id: any): Artifacts.Artifact?
	for _, artifact in Artifacts.Catalog do
		if artifact.Id == id then
			return artifact
		end
	end
	return nil
end

local function showCaption(text: string)
	captionToken += 1
	local token = captionToken
	caption.Text = text
	caption.Visible = true
	task.delay(Vault.CaptionTime, function()
		if token == captionToken then
			caption.Visible = false
		end
	end)
end

local function label(name: string, gui: ScreenGui): TextLabel
	local text = Instance.new("TextLabel")
	text.Name = name
	text.BackgroundColor3 = SHADOW
	text.BackgroundTransparency = 0.3
	text.FontFace = MONO_BOLD
	text.TextSize = 16
	text.Visible = false
	text.Parent = gui
	return text
end

local function build()
	local gui = Instance.new("ScreenGui")
	gui.Name = "VaultUI"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = false

	caption = label("Caption", gui)
	caption.AnchorPoint = Vector2.new(0.5, 1)
	caption.Position = UDim2.new(0.5, 0, 1, -136)
	caption.Size = UDim2.fromOffset(560, 32)
	caption.TextSize = 18
	caption.TextColor3 = STENCIL

	carry = label("Carrying", gui)
	carry.AnchorPoint = Vector2.new(0, 1)
	carry.Position = UDim2.new(0, 16, 1, -34) -- clears the Studio noise readout (CharacterController, bottom 26 px)
	carry.Size = UDim2.fromOffset(360, 28)
	carry.TextColor3 = AMBER
	carry.TextXAlignment = Enum.TextXAlignment.Left
	local padding = Instance.new("UIPadding")
	padding.PaddingLeft = UDim.new(0, 10)
	padding.Parent = carry

	gui.Parent = player:WaitForChild("PlayerGui")
end

function VaultController.Start()
	build()
	local door = workspace
		:WaitForChild("Facility")
		:WaitForChild("Rooms")
		:WaitForChild("VaultChamber")
		:WaitForChild("Props")
		:WaitForChild("VaultDoor")
	local lastHolder = 0

	local function onHolder()
		local holderId = door:GetAttribute("Holder")
		local artifact = find(door:GetAttribute("Artifact"))
		local current = if type(holderId) == "number" then holderId else 0
		if current ~= 0 and artifact then
			local carrier = Players:GetPlayerByUserId(current)
			local who = if carrier then carrier.DisplayName else "UNKNOWN"
			showCaption(`ARTIFACT RECOVERED — {string.upper(artifact.Name)} ({who})`)
		elseif lastHolder ~= 0 and artifact then
			showCaption(`ARTIFACT DROPPED — {string.upper(artifact.Name)}`)
		end
		local mine = current == player.UserId and artifact ~= nil
		carry.Visible = mine
		if mine and artifact then
			carry.Text = `CARRYING — {string.upper(artifact.Name)} · {string.upper(artifact.Rarity)}`
		end
		lastHolder = current
	end

	door:GetAttributeChangedSignal("Holder"):Connect(onHolder)
	-- A late joiner sees the carry state without a caption.
	local holderId = door:GetAttribute("Holder")
	lastHolder = if type(holderId) == "number" then holderId else 0
	if lastHolder == player.UserId then
		onHolder()
	end
end

return VaultController
