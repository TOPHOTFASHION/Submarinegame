--!strict
-- Builds a grey-block sub and lab so the game is playable straight away.
-- If you build your own map in Studio, name it "Map" in Workspace with children "Sub" and "Lab"
-- (keeping the same part names: SubSpawn, DiveConsole, Airlock, LabEntry, ReturnHatch) and this script skips building.

local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local PlayerState = require(ReplicatedStorage.Shared.PlayerState)

if Workspace:FindFirstChild("Map") then
	return
end

local GREY = Color3.fromRGB(120, 124, 130)
local DARK = Color3.fromRGB(45, 48, 55)
local RUST = Color3.fromRGB(110, 70, 50)

local function part(name: string, size: Vector3, position: Vector3, color: Color3, parent: Instance): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.Position = position
	p.Anchored = true
	p.Color = color
	p.Material = Enum.Material.Metal
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

local function prompt(parent: BasePart, actionText: string, objectText: string): ProximityPrompt
	local pp = Instance.new("ProximityPrompt")
	pp.ActionText = actionText
	pp.ObjectText = objectText
	pp.HoldDuration = 0.5
	pp.MaxActivationDistance = 10
	pp.RequiresLineOfSight = false
	pp.Parent = parent
	return pp
end

-- A closed box room: floor, ceiling and four walls. Returns the folder.
local function room(name: string, origin: Vector3, size: Vector3, color: Color3, parent: Instance): Folder
	local folder = Instance.new("Folder")
	folder.Name = name
	folder.Parent = parent
	local t = 1 -- wall thickness
	part("Floor", Vector3.new(size.X, t, size.Z), origin, color, folder)
	part("Ceiling", Vector3.new(size.X, t, size.Z), origin + Vector3.new(0, size.Y, 0), color, folder)
	part("WallN", Vector3.new(size.X, size.Y, t), origin + Vector3.new(0, size.Y / 2, -size.Z / 2), color, folder)
	part("WallS", Vector3.new(size.X, size.Y, t), origin + Vector3.new(0, size.Y / 2, size.Z / 2), color, folder)
	part("WallW", Vector3.new(t, size.Y, size.Z), origin + Vector3.new(-size.X / 2, size.Y / 2, 0), color, folder)
	part("WallE", Vector3.new(t, size.Y, size.Z), origin + Vector3.new(size.X / 2, size.Y / 2, 0), color, folder)
	return folder
end

local map = Instance.new("Folder")
map.Name = "Map"
map:SetAttribute("Greybox", true) -- tells GreyboxDressing it may add props

---------------------------------------------------------------- SUB
local subOrigin = Config.World.SubOrigin
local sub = Instance.new("Model")
sub.Name = "Sub"
sub:SetAttribute("SubState", PlayerState.SubState.Idle)
sub.Parent = map

room("Hull", subOrigin, Vector3.new(44, 12, 20), GREY, sub)

local spawn = Instance.new("SpawnLocation")
spawn.Name = "SubSpawn"
spawn.Size = Vector3.new(6, 1, 6)
spawn.Position = subOrigin + Vector3.new(0, 0.6, 0)
spawn.Anchored = true
spawn.Neutral = true
spawn.Transparency = 1
spawn.CanCollide = false
spawn.Duration = 0 -- no forcefield
spawn.Parent = sub

local console = part("DiveConsole", Vector3.new(3, 4, 2), subOrigin + Vector3.new(-19, 2.5, 0), DARK, sub)
prompt(console, "Dive", "Sub controls")

local airlock = part("Airlock", Vector3.new(1, 8, 6), subOrigin + Vector3.new(21, 4.5, 0), RUST, sub)
prompt(airlock, "Exit sub", "Airlock")

-- Placeholder for Step 2 (body shredder). No behaviour yet.
part("Shredder", Vector3.new(4, 4, 4), subOrigin + Vector3.new(0, 2.5, 7), Color3.fromRGB(90, 30, 30), sub)

local lamp = part("Lamp", Vector3.new(2, 0.4, 2), subOrigin + Vector3.new(0, 11.3, 0), Color3.new(1, 1, 0.85), sub)
lamp.Material = Enum.Material.Neon
local light = Instance.new("PointLight")
light.Range = 40
light.Brightness = 1.5
light.Color = Color3.fromRGB(255, 240, 210)
light.Parent = lamp

---------------------------------------------------------------- LAB
local labOrigin = Config.World.LabOrigin
local lab = Instance.new("Model")
lab.Name = "Lab"
lab.Parent = map

room("Shell", labOrigin, Vector3.new(120, 14, 120), DARK, lab)

-- Interior walls with gaps to make a few rooms and corridors.
local interior = Instance.new("Folder")
interior.Name = "Interior"
interior.Parent = lab
local walls = {
	{ Vector3.new(50, 14, 1), Vector3.new(-35, 7, -20) },
	{ Vector3.new(40, 14, 1), Vector3.new(40, 7, -20) },
	{ Vector3.new(1, 14, 40), Vector3.new(0, 7, 20) },
	{ Vector3.new(30, 14, 1), Vector3.new(-30, 7, 30) },
	{ Vector3.new(1, 14, 30), Vector3.new(30, 7, -45) },
}
for i, w in walls do
	part(`Wall{i}`, w[1], labOrigin + w[2], DARK, interior)
end

local entry = part("LabEntry", Vector3.new(6, 1, 6), labOrigin + Vector3.new(0, 0.6, 52), DARK, lab)
entry.Transparency = 1
entry.CanCollide = false

local hatch = part("ReturnHatch", Vector3.new(6, 8, 1), labOrigin + Vector3.new(0, 4.5, 59), RUST, lab)
prompt(hatch, "Return to sub", "Hatch")

-- One red emergency light so the lab isn't pitch black.
local emergency = part("EmergencyLight", Vector3.new(1, 1, 1), labOrigin + Vector3.new(-40, 13, -40), Color3.fromRGB(255, 40, 40), lab)
emergency.Material = Enum.Material.Neon
local red = Instance.new("PointLight")
red.Color = Color3.fromRGB(255, 40, 40)
red.Range = 30
red.Brightness = 2
red.Parent = emergency

map.Parent = Workspace
