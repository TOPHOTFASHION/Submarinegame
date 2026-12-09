--!strict
-- All tunable numbers live here so they can be balanced without hunting through scripts.

local Config = {}

Config.Oxygen = {
	Max = 100,
	DrainPerSecond = 1.5, -- in the lab: ~66 seconds of air from full
	RefillPerSecond = 25, -- inside the sub
	LowWarning = 25, -- bar turns red below this
}

Config.Movement = {
	SubWalkSpeed = 16,
	LabWalkSpeed = 11, -- heavy diving boots
}

Config.Dive = {
	FadeTime = 0.8,
	TravelTime = 4, -- seconds of "the sub is moving" before arriving
}

Config.Flashlight = {
	Brightness = 3,
	Range = 60,
	Angle = 55,
	Cooldown = 0.2,
	-- Aiming: the light points where your camera looks.
	AimSendInterval = 0.1, -- seconds between aim updates sent to the server
	AimMinAngle = 2, -- degrees the aim must change before we send a new one
	AimServerMinInterval = 0.05, -- server ignores aim updates faster than this
	AimSmoothing = 12, -- how fast other players' lights swing to their new aim
	MinForward = 0.2, -- 0..1, stops the light pointing backwards through your own head
	MountOffset = Vector3.new(0, 0.3, -0.6), -- where the lamp sits on the head (head space)
}

-- Sounds. These use Roblox's built-in sounds (free, always available), re-pitched to sound
-- underwater. To swap in better ones later, paste a Creator Store id like "rbxassetid://123".
Config.Audio = {
	-- Sub travel
	DiveSplash = { Id = "rbxasset://sounds/impact_water.mp3", Volume = 0.8, Pitch = 0.6 },
	Engine = { Id = "rbxasset://sounds/action_falling.mp3", Volume = 0.6, Pitch = 0.35 },
	EngineDivePitch = { From = 0.45, To = 0.25 }, -- pitch falls as you sink
	EngineSurfacePitch = { From = 0.25, To = 0.5 }, -- pitch rises as you go up
	TravelBubbles = { Id = "rbxasset://sounds/action_swim.mp3", Volume = 0.7, Pitch = 0.7 },
	DockClunk = { Id = "rbxasset://sounds/action_jump_land.mp3", Volume = 1, Pitch = 0.3 },
	-- Moving through the airlock / hatch
	AirlockSplash = { Id = "rbxasset://sounds/impact_water.mp3", Volume = 0.6, Pitch = 0.8 },
	-- Background loops
	LabDrone = { Id = "rbxasset://sounds/action_falling.mp3", Volume = 0.35, Pitch = 0.18 },
	SubHum = { Id = "rbxasset://sounds/action_falling.mp3", Volume = 0.12, Pitch = 0.5 },
	LoopFadeTime = 1.5,
	-- Random one-shots in the lab: picked every MinGap..MaxGap seconds
	LabRandom = {
		{ Id = "rbxasset://sounds/action_jump_land.mp3", Volume = 0.6, PitchMin = 0.2, PitchMax = 0.4 }, -- metal creak
		{ Id = "rbxasset://sounds/action_swim.mp3", Volume = 0.4, PitchMin = 0.5, PitchMax = 0.8 }, -- bubbles
		{ Id = "rbxasset://sounds/uuhhh.mp3", Volume = 0.25, PitchMin = 0.15, PitchMax = 0.25 }, -- distant groan
		{ Id = "rbxasset://sounds/action_get_up.mp3", Volume = 0.35, PitchMin = 0.25, PitchMax = 0.4 }, -- shifting debris
	},
	LabRandomGap = { Min = 6, Max = 16 },
	SubRandom = {
		{ Id = "rbxasset://sounds/action_jump_land.mp3", Volume = 0.25, PitchMin = 0.3, PitchMax = 0.45 }, -- hull creak
	},
	SubRandomGap = { Min = 15, Max = 35 },
}

Config.Visuals = {
	MarineSnowRate = 25, -- floating specks per second around you in the lab
	MarineSnowRadius = 30,
	LampFlickerChance = 0.02, -- per frame, chance a "Flicker" lamp blinks off
}

-- Greybox world layout. The sub sits at the origin, the lab far away so the two never render together.
Config.World = {
	SubOrigin = Vector3.new(0, 0, 0),
	LabOrigin = Vector3.new(2000, 0, 0),
}

return Config
