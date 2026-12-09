--!strict
-- Floating specks ("marine snow") drifting around you in the lab, so the water feels thick.
-- An invisible box follows the camera and emits particles only while you are in the lab.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local PlayerState = require(ReplicatedStorage.Shared.PlayerState)

local player = Players.LocalPlayer
local radius = Config.Visuals.MarineSnowRadius

local box = Instance.new("Part")
box.Name = "MarineSnow"
box.Anchored = true
box.CanCollide = false
box.CanQuery = false
box.CanTouch = false
box.Transparency = 1
box.Size = Vector3.new(radius * 2, radius, radius * 2)
box.Parent = Workspace

local emitter = Instance.new("ParticleEmitter")
emitter.Shape = Enum.ParticleEmitterShape.Box
emitter.ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward
emitter.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
emitter.Color = ColorSequence.new(Color3.fromRGB(190, 215, 225))
emitter.LightEmission = 0.2
emitter.LightInfluence = 1 -- only visible where light (your flashlight) hits it
emitter.Size = NumberSequence.new(0.08, 0.12)
emitter.Transparency = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 1),
	NumberSequenceKeypoint.new(0.2, 0.3),
	NumberSequenceKeypoint.new(0.8, 0.3),
	NumberSequenceKeypoint.new(1, 1),
})
emitter.Lifetime = NumberRange.new(6, 10)
emitter.Speed = NumberRange.new(0.2, 0.6)
emitter.SpreadAngle = Vector2.new(180, 180)
emitter.Acceleration = Vector3.new(0, -0.15, 0)
emitter.Rate = 0
emitter.Parent = box

local function onLocation()
	local inLab = PlayerState.getLocation(player) == PlayerState.Location.Lab
	emitter.Rate = if inLab then Config.Visuals.MarineSnowRate else 0
	if not inLab then
		emitter:Clear()
	end
end
player:GetAttributeChangedSignal("Location"):Connect(onLocation)
onLocation()

RunService.RenderStepped:Connect(function()
	local camera = Workspace.CurrentCamera
	if camera then
		box.CFrame = CFrame.new(camera.CFrame.Position)
	end
end)
