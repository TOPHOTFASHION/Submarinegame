--!strict
-- Oxygen bar, full-screen fade and notification text. Built in code so Rojo owns it.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Config = require(ReplicatedStorage.Shared.Config)
local Remotes = require(ReplicatedStorage.Shared.Remotes)

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local gui = Instance.new("ScreenGui")
gui.Name = "HUD"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.Parent = playerGui

---------------------------------------------------------------- oxygen bar
local barBack = Instance.new("Frame")
barBack.Name = "OxygenBar"
barBack.AnchorPoint = Vector2.new(0, 1)
barBack.Position = UDim2.new(0, 24, 1, -24)
barBack.Size = UDim2.fromOffset(260, 22)
barBack.BackgroundColor3 = Color3.fromRGB(15, 20, 30)
barBack.BackgroundTransparency = 0.3
barBack.BorderSizePixel = 0
barBack.Parent = gui
Instance.new("UICorner", barBack).CornerRadius = UDim.new(0, 6)

local fill = Instance.new("Frame")
fill.Name = "Fill"
fill.Size = UDim2.fromScale(1, 1)
fill.BackgroundColor3 = Color3.fromRGB(80, 190, 255)
fill.BorderSizePixel = 0
fill.Parent = barBack
Instance.new("UICorner", fill).CornerRadius = UDim.new(0, 6)

local label = Instance.new("TextLabel")
label.BackgroundTransparency = 1
label.Size = UDim2.fromScale(1, 1)
label.Font = Enum.Font.GothamBold
label.TextSize = 14
label.TextColor3 = Color3.new(1, 1, 1)
label.Text = "O2"
label.ZIndex = 2
label.Parent = barBack

local function updateOxygen()
	local oxygen: number = player:GetAttribute("Oxygen") or Config.Oxygen.Max
	local ratio = oxygen / Config.Oxygen.Max
	fill.Size = UDim2.fromScale(ratio, 1)
	fill.BackgroundColor3 = if oxygen < Config.Oxygen.LowWarning
		then Color3.fromRGB(255, 70, 60)
		else Color3.fromRGB(80, 190, 255)
	label.Text = `O2  {math.floor(oxygen)}%`
end
player:GetAttributeChangedSignal("Oxygen"):Connect(updateOxygen)
updateOxygen()

---------------------------------------------------------------- fade
local fade = Instance.new("Frame")
fade.Name = "Fade"
fade.Size = UDim2.fromScale(1, 1)
fade.BackgroundColor3 = Color3.new(0, 0, 0)
fade.BackgroundTransparency = 1
fade.BorderSizePixel = 0
fade.ZIndex = 10
fade.Parent = gui

Remotes.get("ScreenFade").OnClientEvent:Connect(function(direction: string)
	local target = if direction == "out" then 0 else 1
	TweenService:Create(fade, TweenInfo.new(Config.Dive.FadeTime), { BackgroundTransparency = target }):Play()
end)

---------------------------------------------------------------- notifications
local notice = Instance.new("TextLabel")
notice.Name = "Notice"
notice.AnchorPoint = Vector2.new(0.5, 0)
notice.Position = UDim2.new(0.5, 0, 0, 60)
notice.Size = UDim2.fromOffset(600, 40)
notice.BackgroundTransparency = 1
notice.Font = Enum.Font.GothamBold
notice.TextSize = 24
notice.TextColor3 = Color3.new(1, 1, 1)
notice.TextStrokeTransparency = 0.4
notice.TextTransparency = 1
notice.ZIndex = 11
notice.Parent = gui

local noticeToken = 0
Remotes.get("Notify").OnClientEvent:Connect(function(text: string)
	noticeToken += 1
	local myToken = noticeToken
	notice.Text = text
	notice.TextTransparency = 0
	task.delay(3, function()
		if myToken == noticeToken then
			TweenService:Create(notice, TweenInfo.new(0.5), { TextTransparency = 1 }):Play()
		end
	end)
end)
