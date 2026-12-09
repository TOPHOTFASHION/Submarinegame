--!strict
-- Switches the lighting to "deep underwater" when the local player is in the lab,
-- and back to normal in the sub. Lighting changes on the client only affect this player.

local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local PlayerState = require(ReplicatedStorage.Shared.PlayerState)

local player = Players.LocalPlayer

local tint = Instance.new("ColorCorrectionEffect")
tint.Name = "UnderwaterTint"
tint.Enabled = true
tint.Parent = Lighting

local SUB = {
	Ambient = Color3.fromRGB(70, 70, 70),
	OutdoorAmbient = Color3.fromRGB(90, 90, 90),
	FogEnd = 100000,
	FogColor = Color3.fromRGB(190, 190, 190),
	ClockTime = 14,
	TintColor = Color3.new(1, 1, 1),
	Saturation = 0,
	Contrast = 0,
}

local LAB = {
	Ambient = Color3.fromRGB(4, 8, 14),
	OutdoorAmbient = Color3.fromRGB(2, 6, 12),
	FogEnd = 70,
	FogColor = Color3.fromRGB(5, 20, 35),
	ClockTime = 0,
	TintColor = Color3.fromRGB(170, 210, 255),
	Saturation = -0.35,
	Contrast = 0.15,
}

local function apply(preset)
	local info = TweenInfo.new(1.2)
	TweenService:Create(Lighting, info, {
		Ambient = preset.Ambient,
		OutdoorAmbient = preset.OutdoorAmbient,
		FogEnd = preset.FogEnd,
		FogColor = preset.FogColor,
		ClockTime = preset.ClockTime,
	}):Play()
	TweenService:Create(tint, info, {
		TintColor = preset.TintColor,
		Saturation = preset.Saturation,
		Contrast = preset.Contrast,
	}):Play()
end

local function update()
	apply(if PlayerState.getLocation(player) == PlayerState.Location.Lab then LAB else SUB)
end

player:GetAttributeChangedSignal("Location"):Connect(update)
update()
