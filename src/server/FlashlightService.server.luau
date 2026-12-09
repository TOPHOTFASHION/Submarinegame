--!strict
-- Gives every character a head-mounted SpotLight. Toggled through the ToggleFlashlight remote,
-- so other players see your light too (later: monsters will react to it).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Remotes = require(ReplicatedStorage.Shared.Remotes)

Remotes.init()
local ToggleFlashlight = Remotes.get("ToggleFlashlight")

local lastToggle: { [Player]: number } = {}

local function addLight(character: Model)
	local head = character:WaitForChild("Head", 10) :: BasePart?
	if not head then
		return
	end
	local light = Instance.new("SpotLight")
	light.Name = "Flashlight"
	light.Face = Enum.NormalId.Front
	light.Brightness = Config.Flashlight.Brightness
	light.Range = Config.Flashlight.Range
	light.Angle = Config.Flashlight.Angle
	light.Shadows = true
	light.Enabled = false
	light.Parent = head
end

ToggleFlashlight.OnServerEvent:Connect(function(player: Player)
	local now = os.clock()
	if now - (lastToggle[player] or 0) < Config.Flashlight.Cooldown then
		return
	end
	lastToggle[player] = now

	local character = player.Character
	local head = character and character:FindFirstChild("Head")
	local light = head and head:FindFirstChild("Flashlight") :: SpotLight?
	if light then
		light.Enabled = not light.Enabled
		player:SetAttribute("FlashlightOn", light.Enabled)
	end
end)

local function onPlayer(player: Player)
	player.CharacterAdded:Connect(function(character)
		player:SetAttribute("FlashlightOn", false)
		addLight(character)
	end)
	if player.Character then
		addLight(player.Character)
	end
end

Players.PlayerAdded:Connect(onPlayer)
for _, player in Players:GetPlayers() do
	onPlayer(player)
end
Players.PlayerRemoving:Connect(function(player)
	lastToggle[player] = nil
end)
