--!strict
-- Makes every part tagged "Flicker" (with a PointLight inside) flicker now and then.
-- Done on the client so it costs no network traffic.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Shared.Config)

local FLICKER_TIME = 0.08

RunService.Heartbeat:Connect(function()
	for _, lamp in CollectionService:GetTagged("Flicker") do
		local light = lamp:FindFirstChildOfClass("PointLight")
		if light and light.Enabled and math.random() < Config.Visuals.LampFlickerChance then
			light.Enabled = false
			task.delay(FLICKER_TIME * math.random(1, 3), function()
				light.Enabled = true
			end)
		end
	end
end)
