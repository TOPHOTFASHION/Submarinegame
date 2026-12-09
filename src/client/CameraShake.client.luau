--!strict
-- Simple camera shake used while the sub travels (and later for monster scares).
-- For fancier shakes see reference/midnight-hours/CameraShaker (EZ Camera Shake).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Remotes = require(ReplicatedStorage.Shared.Remotes)

local player = Players.LocalPlayer
local shakeUntil = 0
local intensity = 0

Remotes.get("CameraShake").OnClientEvent:Connect(function(newIntensity: number, duration: number)
	intensity = newIntensity
	shakeUntil = os.clock() + duration
end)

RunService.RenderStepped:Connect(function()
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		return
	end
	if os.clock() < shakeUntil then
		humanoid.CameraOffset = Vector3.new(
			(math.random() - 0.5) * intensity,
			(math.random() - 0.5) * intensity,
			(math.random() - 0.5) * intensity
		)
	elseif humanoid.CameraOffset ~= Vector3.zero then
		humanoid.CameraOffset = Vector3.zero
	end
end)
