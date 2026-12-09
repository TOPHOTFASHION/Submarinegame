--!strict
-- Tiny helper for 2D (non-positional) sounds on this client.
--   SoundPlayer.oneShot(def, pitch?)  plays once, cleans itself up
--   SoundPlayer.loop(def)             returns a looping Sound (volume 0, call fadeTo to hear it)
--   SoundPlayer.fadeTo(sound, volume, time)

local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

export type SoundDef = {
	Id: string,
	Volume: number,
	Pitch: number?,
	PitchMin: number?,
	PitchMax: number?,
}

local SoundPlayer = {}

local function make(def: SoundDef, pitch: number?): Sound
	local sound = Instance.new("Sound")
	sound.SoundId = def.Id
	sound.Volume = def.Volume
	local p = pitch or def.Pitch
	if not p and def.PitchMin and def.PitchMax then
		p = def.PitchMin + math.random() * (def.PitchMax - def.PitchMin)
	end
	sound.PlaybackSpeed = p or 1
	sound.Parent = SoundService
	return sound
end

function SoundPlayer.oneShot(def: SoundDef, pitch: number?): Sound
	local sound = make(def, pitch)
	sound.Ended:Once(function()
		sound:Destroy()
	end)
	sound:Play()
	return sound
end

function SoundPlayer.loop(def: SoundDef): Sound
	local sound = make(def, nil)
	sound.Looped = true
	sound.Volume = 0
	sound:Play()
	return sound
end

function SoundPlayer.fadeTo(sound: Sound, volume: number, time: number)
	TweenService:Create(sound, TweenInfo.new(time), { Volume = volume }):Play()
end

return SoundPlayer
