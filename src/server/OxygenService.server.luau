--!strict
-- Server-authoritative oxygen. Drains in the lab, refills in the sub, drowns you at zero.
-- The value lives in the player's "Oxygen" attribute so the HUD can read it.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local PlayerState = require(ReplicatedStorage.Shared.PlayerState)

local TICK = 0.25

local function reset(player: Player)
	player:SetAttribute("Oxygen", Config.Oxygen.Max)
end

Players.PlayerAdded:Connect(function(player)
	reset(player)
	player.CharacterAdded:Connect(function()
		reset(player)
	end)
end)
for _, player in Players:GetPlayers() do
	reset(player)
end

while true do
	task.wait(TICK)
	for _, player in Players:GetPlayers() do
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if not humanoid or humanoid.Health <= 0 then
			continue
		end

		local oxygen: number = player:GetAttribute("Oxygen") or Config.Oxygen.Max
		if PlayerState.getLocation(player) == PlayerState.Location.Lab then
			oxygen -= Config.Oxygen.DrainPerSecond * TICK
		else
			oxygen += Config.Oxygen.RefillPerSecond * TICK
		end
		oxygen = math.clamp(oxygen, 0, Config.Oxygen.Max)
		player:SetAttribute("Oxygen", oxygen)

		if oxygen <= 0 then
			humanoid.Health = 0
		end
	end
end
