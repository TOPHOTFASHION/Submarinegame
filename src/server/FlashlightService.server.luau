--!strict
-- Gives every character a head-mounted SpotLight. Toggled through the ToggleFlashlight remote,
-- so other players see your light too (later: monsters will react to it).
-- Aim: clients send where their camera looks; the server checks it and stores it in the
-- character's "FlashlightAim" attribute. Every client then turns the lamp to match
-- (see FlashlightAim.client.luau), so the beam follows each player's view.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Remotes = require(ReplicatedStorage.Shared.Remotes)

Remotes.init()
local ToggleFlashlight = Remotes.get("ToggleFlashlight")
local AimFlashlight = Remotes.get("AimFlashlight")

local lastToggle: { [Player]: number } = {}
local lastAim: { [Player]: number } = {}

local function addLight(character: Model)
	local head = character:WaitForChild("Head", 10) :: BasePart?
	if not head then
		return
	end
	-- The light hangs off an attachment so it can be rotated without turning the head.
	local mount = Instance.new("Attachment")
	mount.Name = "FlashlightMount"
	mount.CFrame = CFrame.new(Config.Flashlight.MountOffset)
	mount.Parent = head

	local light = Instance.new("SpotLight")
	light.Name = "Flashlight"
	light.Face = Enum.NormalId.Front
	light.Brightness = Config.Flashlight.Brightness
	light.Range = Config.Flashlight.Range
	light.Angle = Config.Flashlight.Angle
	light.Shadows = true
	light.Enabled = false
	light.Parent = mount
end

local function getLight(player: Player): SpotLight?
	local character = player.Character
	local head = character and character:FindFirstChild("Head")
	local mount = head and head:FindFirstChild("FlashlightMount")
	return mount and mount:FindFirstChild("Flashlight") :: SpotLight?
end

ToggleFlashlight.OnServerEvent:Connect(function(player: Player)
	local now = os.clock()
	if now - (lastToggle[player] or 0) < Config.Flashlight.Cooldown then
		return
	end
	lastToggle[player] = now

	local light = getLight(player)
	if light then
		light.Enabled = not light.Enabled
		player:SetAttribute("FlashlightOn", light.Enabled)
	end
end)

AimFlashlight.OnServerEvent:Connect(function(player: Player, direction: unknown)
	-- Never trust the client: must be a sane Vector3, and not spammed.
	if typeof(direction) ~= "Vector3" then
		return
	end
	local dir = direction :: Vector3
	local magnitude = dir.Magnitude
	if magnitude ~= magnitude or magnitude < 0.5 or magnitude > 1.5 then -- NaN or not a direction
		return
	end
	local now = os.clock()
	if now - (lastAim[player] or 0) < Config.Flashlight.AimServerMinInterval then
		return
	end
	lastAim[player] = now

	local character = player.Character
	if character then
		character:SetAttribute("FlashlightAim", dir.Unit)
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
	lastAim[player] = nil
end)
