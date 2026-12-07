--!strict
-- Titles and places a ContextActionService touch button (bound with createTouchButton = true) beside the jump button.
-- CAS creates touch buttons asynchronously with its own layout (a SetPosition made right after BindAction is lost),
-- and its button frame changes shape with orientation (both seen in the M1 device-simulator test). So the button is
-- placed from the jump button's live rectangle and placed again whenever the viewport resizes.
-- slot: offset of the button centre from the jump-button centre, in jump-button widths.
local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local WAIT_LIMIT = 10 -- seconds to wait for CAS and the touch controls to exist
local RELAYOUT_DELAY = 0.1 -- seconds for the GUI to lay out after a viewport change

local function findJump(): GuiObject?
	local playerGui = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	local touchGui = playerGui and playerGui:FindFirstChild("TouchGui")
	local jump = touchGui and touchGui:FindFirstChild("JumpButton", true)
	return if jump and jump:IsA("GuiObject") then jump else nil
end

local function place(action: string, slot: Vector2)
	local button = ContextActionService:GetButton(action)
	local frame = button and button.Parent
	local jump = findJump()
	if not button or not jump or not frame or not frame:IsA("GuiObject") then
		return
	end
	local center = jump.AbsolutePosition + jump.AbsoluteSize / 2 + slot * jump.AbsoluteSize.X
	local topLeft = center - button.AbsoluteSize / 2 - frame.AbsolutePosition
	ContextActionService:SetPosition(action, UDim2.fromOffset(topLeft.X, topLeft.Y))
end

return function(action: string, title: string, slot: Vector2)
	ContextActionService:SetTitle(action, title)
	if not UserInputService.TouchEnabled then
		return
	end
	task.spawn(function()
		local waited = 0
		while not (ContextActionService:GetButton(action) and findJump()) and waited < WAIT_LIMIT do
			waited += task.wait(0.25)
		end
		place(action, slot)
		workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
			task.delay(RELAYOUT_DELAY, place, action, slot)
		end)
	end)
end
