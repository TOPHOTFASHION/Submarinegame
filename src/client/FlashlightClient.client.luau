--!strict
-- F key, controller R1, or an on-screen button on mobile toggles the flashlight.

local ContextActionService = game:GetService("ContextActionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Remotes = require(ReplicatedStorage.Shared.Remotes)
local ToggleFlashlight = Remotes.get("ToggleFlashlight")

local function onAction(_name: string, state: Enum.UserInputState)
	if state == Enum.UserInputState.Begin then
		ToggleFlashlight:FireServer()
	end
	return Enum.ContextActionResult.Sink
end

ContextActionService:BindAction("Flashlight", onAction, true, Enum.KeyCode.F, Enum.KeyCode.ButtonR1)
ContextActionService:SetTitle("Flashlight", "Light")
ContextActionService:SetPosition("Flashlight", UDim2.new(1, -170, 1, -170))
