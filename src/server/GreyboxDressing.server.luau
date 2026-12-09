--!strict
-- Adds simple props to the generated greybox so it reads as a sub and a flooded lab:
-- portholes, pipes and benches in the sub; pillars, crates, a tipped desk, kelp and
-- dead ceiling lamps in the lab. Only runs on the generated map (skips hand-built maps).
-- Lamps tagged "Flicker" are made to flicker by LampFlicker.client.luau.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)

local map = Workspace:WaitForChild("Map")
if map:GetAttribute("Greybox") ~= true then
	return
end
local sub = map:WaitForChild("Sub")
local lab = map:WaitForChild("Lab")

local PALETTE = {
	Rust = Color3.fromRGB(105, 62, 45),
	Olive = Color3.fromRGB(78, 84, 66),
	SeaGlass = Color3.fromRGB(8, 32, 58),
	Crate = Color3.fromRGB(92, 80, 60),
	Concrete = Color3.fromRGB(58, 66, 70),
	Kelp = Color3.fromRGB(30, 60, 35),
	DeadLamp = Color3.fromRGB(40, 45, 50),
}

local function block(
	name: string,
	size: Vector3,
	cframe: CFrame,
	color: Color3,
	material: Enum.Material,
	parent: Instance
): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cframe
	p.Color = color
	p.Material = material
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

local function cylinder(name: string, length: number, diameter: number, cframe: CFrame, color: Color3, material: Enum.Material, parent: Instance): Part
	local p = block(name, Vector3.new(length, diameter, diameter), cframe, color, material, parent)
	p.Shape = Enum.PartType.Cylinder -- cylinders run along their X axis
	return p
end

---------------------------------------------------------------- SUB
local subProps = Instance.new("Folder")
subProps.Name = "Props"
subProps.Parent = sub
local s = Config.World.SubOrigin
local FACE_Z = CFrame.Angles(0, math.rad(90), 0) -- turns a cylinder to point along Z

-- Portholes: glowing deep-blue "water outside" discs with a metal rim.
for _, x in { -12, -4, 4, 12 } do
	for _, z in { -9.6, 9.6 } do
		if z > 0 and math.abs(x) < 6 then
			continue -- leave room around the shredder
		end
		local at = CFrame.new(s + Vector3.new(x, 6.5, z)) * FACE_Z
		cylinder("PortholeRim", 0.5, 3.6, at, PALETTE.Rust, Enum.Material.Metal, subProps)
		local glass = cylinder("Porthole", 0.6, 2.8, at, PALETTE.SeaGlass, Enum.Material.Neon, subProps)
		glass.CanCollide = false
	end
end

-- Pipes along the ceiling.
for _, z in { -8, 8 } do
	cylinder("Pipe", 42, 0.8, CFrame.new(s + Vector3.new(0, 10.6, z)), PALETTE.Rust, Enum.Material.Metal, subProps)
end

-- Benches and a floor grate.
for _, x in { -13, 13 } do
	block("Bench", Vector3.new(7, 1.5, 2.5), CFrame.new(s + Vector3.new(x, 1.25, 8.2)), PALETTE.Olive, Enum.Material.Metal, subProps)
end
local grate = block("Grate", Vector3.new(38, 0.1, 4), CFrame.new(s + Vector3.new(0, 0.55, 0)), PALETTE.Olive, Enum.Material.DiamondPlate, subProps)
grate.CanCollide = false

local subLamp = sub:FindFirstChild("Lamp")
if subLamp then
	CollectionService:AddTag(subLamp, "Flicker")
end

---------------------------------------------------------------- LAB
local labProps = Instance.new("Folder")
labProps.Name = "Props"
labProps.Parent = lab
local l = Config.World.LabOrigin

for _, xz in { Vector2.new(-50, 50), Vector2.new(50, 50), Vector2.new(50, 10), Vector2.new(-50, -50), Vector2.new(-25, 10) } do
	block("Pillar", Vector3.new(3, 14, 3), CFrame.new(l + Vector3.new(xz.X, 7, xz.Y)), PALETTE.Concrete, Enum.Material.Concrete, labProps)
end

-- Crates, some stacked, some knocked over.
local crates = {
	CFrame.new(15, 2, 45),
	CFrame.new(19, 2, 43) * CFrame.Angles(0, math.rad(20), 0),
	CFrame.new(16, 6, 44) * CFrame.Angles(0, math.rad(-10), 0),
	CFrame.new(-25, 2, 18) * CFrame.Angles(0, math.rad(35), 0),
	CFrame.new(42, 2, -42),
	CFrame.new(-20, 2, -45) * CFrame.Angles(math.rad(90), 0, math.rad(15)),
}
for _, cf in crates do
	block("Crate", Vector3.new(4, 4, 4), CFrame.new(l) * cf, PALETTE.Crate, Enum.Material.WoodPlanks, labProps)
end

-- A tipped-over desk.
block("Desk", Vector3.new(8, 0.6, 4), CFrame.new(l + Vector3.new(25, 2.2, 15)) * CFrame.Angles(math.rad(70), 0, math.rad(5)), PALETTE.Concrete, Enum.Material.Metal, labProps)

-- Kelp growing through cracks near the entrance.
for i, xz in { Vector2.new(-8, 50), Vector2.new(-10, 47), Vector2.new(9, 48), Vector2.new(-35, 40), Vector2.new(35, 30) } do
	local height = 5 + (i % 3) * 2
	local kelp = block("Kelp", Vector3.new(0.6, height, 0.6), CFrame.new(l + Vector3.new(xz.X, 0.5 + height / 2, xz.Y)) * CFrame.Angles(0, 0, math.rad((i % 2) * 8 - 4)), PALETTE.Kelp, Enum.Material.Grass, labProps)
	kelp.CanCollide = false
end

-- Ceiling lamps: most are dead, one still flickers.
for i, xz in { Vector2.new(0, 40), Vector2.new(-30, 0), Vector2.new(40, 0), Vector2.new(-40, -40), Vector2.new(15, -45) } do
	local lamp = block("CeilingLamp", Vector3.new(4, 0.4, 1.2), CFrame.new(l + Vector3.new(xz.X, 13.3, xz.Y)), PALETTE.DeadLamp, Enum.Material.Glass, labProps)
	if i == 2 then
		lamp.Material = Enum.Material.Neon
		lamp.Color = Color3.fromRGB(170, 210, 220)
		local light = Instance.new("PointLight")
		light.Color = lamp.Color
		light.Range = 22
		light.Brightness = 1.2
		light.Parent = lamp
		CollectionService:AddTag(lamp, "Flicker")
	end
end
