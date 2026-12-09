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

-- Soft glow around lights and neon (portholes, lamps). Kept subtle.
local bloom = Instance.new("BloomEffect")
bloom.Name = "UnderwaterBloom"
bloom.Intensity = 0.6
bloom.Size = 30
bloom.Threshold = 1.2
bloom.Parent = Lighting

-- Slight blur at the edge of the fog, like looking through a dirty visor.
local blur = Instance.new("DepthOfFieldEffect")
blur.Name = "VisorBlur"
blur.FarIntensity = 0
blur.FocusDistance = 25
blur.InFocusRadius = 20
blur.NearIntensity = 0
blur.Parent = Lighting

local SUB = {
	Ambient = Color3.fromRGB(70, 70, 70),
	OutdoorAmbient = Color3.fromRGB(90, 90, 90),
	FogEnd = 100000,
	FogColor = Color3.fromRGB(190, 190, 190),
	ClockTime = 14,
	TintColor = Color3.new(1, 1, 1),
	Saturation = 0,
	Contrast = 0,
	FarBlur = 0,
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
	FarBlur = 0.35,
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
	TweenService:Create(blur, info, { FarIntensity = preset.FarBlur }):Play()
end

local function update()
	apply(if PlayerState.getLocation(player) == PlayerState.Location.Lab then LAB else SUB)
end

player:GetAttributeChangedSignal("Location"):Connect(update)
update()
