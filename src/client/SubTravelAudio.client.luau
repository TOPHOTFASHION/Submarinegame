--!strict
-- Sounds for the sub diving and surfacing, heard by players inside the sub:
--   start: splash + engine rumble + bubbles
--   while moving: engine pitch slides down (diving) or up (surfacing)
--   stop: docking clunk

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local PlayerState = require(ReplicatedStorage.Shared.PlayerState)
local SoundPlayer = require(script.Parent:WaitForChild("SoundPlayer"))

local player = Players.LocalPlayer
local sub = Workspace:WaitForChild("Map"):WaitForChild("Sub")
local Audio = Config.Audio

local engine = SoundPlayer.loop(Audio.Engine)
local bubbles = SoundPlayer.loop(Audio.TravelBubbles)
local wasTravelling = false

local function inSub(): boolean
	return PlayerState.getLocation(player) == PlayerState.Location.Sub
end

local function onSubState()
	local travelling = sub:GetAttribute("SubState") == PlayerState.SubState.Travelling
	if travelling and not wasTravelling and inSub() then
		local goingDown = sub:GetAttribute("TravelDirection") ~= PlayerState.TravelDirection.Up
		local pitch = if goingDown then Audio.EngineDivePitch else Audio.EngineSurfacePitch
		SoundPlayer.oneShot(Audio.DiveSplash, if goingDown then nil else Audio.DiveSplash.Pitch * 1.3)
		engine.PlaybackSpeed = pitch.From
		TweenService:Create(engine, TweenInfo.new(Config.Dive.TravelTime), { PlaybackSpeed = pitch.To }):Play()
		SoundPlayer.fadeTo(engine, Audio.Engine.Volume, 0.5)
		SoundPlayer.fadeTo(bubbles, Audio.TravelBubbles.Volume, 0.5)
	elseif not travelling and wasTravelling then
		SoundPlayer.fadeTo(engine, 0, 0.8)
		SoundPlayer.fadeTo(bubbles, 0, 0.8)
		if inSub() then
			SoundPlayer.oneShot(Audio.DockClunk)
		end
	end
	wasTravelling = travelling
end

sub:GetAttributeChangedSignal("SubState"):Connect(onSubState)
onSubState()
