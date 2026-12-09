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
}

-- Greybox world layout. The sub sits at the origin, the lab far away so the two never render together.
Config.World = {
	SubOrigin = Vector3.new(0, 0, 0),
	LabOrigin = Vector3.new(2000, 0, 0),
}

return Config
