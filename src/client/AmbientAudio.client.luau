--!strict
-- Background noise so the sea never feels silent.
--   Lab: deep drone + random creaks, bubbles, distant groans, shifting debris.
--   Sub: quiet hum + the odd hull creak.
--   Moving through the airlock or hatch: a splash.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local PlayerState = require(ReplicatedStorage.Shared.PlayerState)
local SoundPlayer = require(script.Parent:WaitForChild("SoundPlayer"))

local player = Players.LocalPlayer
local Audio = Config.Audio

local labDrone = SoundPlayer.loop(Audio.LabDrone)
local subHum = SoundPlayer.loop(Audio.SubHum)
local lastLocation: string? = nil

local function inLab(): boolean
	return PlayerState.getLocation(player) == PlayerState.Location.Lab
end

local function onLocation()
	local location = PlayerState.getLocation(player)
	local lab = location == PlayerState.Location.Lab
	SoundPlayer.fadeTo(labDrone, if lab then Audio.LabDrone.Volume else 0, Audio.LoopFadeTime)
	SoundPlayer.fadeTo(subHum, if lab then 0 else Audio.SubHum.Volume, Audio.LoopFadeTime)
	if lastLocation and lastLocation ~= location then
		SoundPlayer.oneShot(Audio.AirlockSplash, if lab then nil else Audio.AirlockSplash.Pitch * 1.25)
	end
	lastLocation = location
end

player:GetAttributeChangedSignal("Location"):Connect(onLocation)
onLocation()

-- Random one-shots, picked from whichever list fits where you are.
task.spawn(function()
	while true do
		local lab = inLab()
		local gap = if lab then Audio.LabRandomGap else Audio.SubRandomGap
		task.wait(gap.Min + math.random() * (gap.Max - gap.Min))
		if inLab() == lab then
			local list = if lab then Audio.LabRandom else Audio.SubRandom
			SoundPlayer.oneShot(list[math.random(1, #list)])
		end
	end
end)
