--!strict
-- Owns the sub's state and moving players between the sub and the lab.
--   Sub Idle      -> DiveConsole: travel to the lab (everyone in the sub gets the fade + shake) -> Docked
--   Sub Docked    -> Airlock: player exits into the lab. ReturnHatch in the lab: player comes back.
--   Sub Docked    -> DiveConsole: surface (only when nobody is still in the lab) -> Idle

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local PlayerState = require(ReplicatedStorage.Shared.PlayerState)

Remotes.init()
local ScreenFade = Remotes.get("ScreenFade")
local Notify = Remotes.get("Notify")
local CameraShake = Remotes.get("CameraShake")

local map = Workspace:WaitForChild("Map")
local sub = map:WaitForChild("Sub") :: Model
local lab = map:WaitForChild("Lab") :: Model

local console = sub:WaitForChild("DiveConsole") :: BasePart
local airlock = sub:WaitForChild("Airlock") :: BasePart
local subSpawn = sub:WaitForChild("SubSpawn") :: BasePart
local labEntry = lab:WaitForChild("LabEntry") :: BasePart
local hatch = lab:WaitForChild("ReturnHatch") :: BasePart

local consolePrompt = console:WaitForChild("ProximityPrompt") :: ProximityPrompt
local airlockPrompt = airlock:WaitForChild("ProximityPrompt") :: ProximityPrompt
local hatchPrompt = hatch:WaitForChild("ProximityPrompt") :: ProximityPrompt

local function getSubState(): string
	return sub:GetAttribute("SubState") or PlayerState.SubState.Idle
end

local function setSubState(state: string)
	sub:SetAttribute("SubState", state)
	consolePrompt.Enabled = state ~= PlayerState.SubState.Travelling
	consolePrompt.ActionText = if state == PlayerState.SubState.Docked then "Surface" else "Dive"
	airlockPrompt.Enabled = state == PlayerState.SubState.Docked
end

local function setLocation(player: Player, location: string)
	player:SetAttribute("Location", location)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.WalkSpeed = if location == PlayerState.Location.Lab
			then Config.Movement.LabWalkSpeed
			else Config.Movement.SubWalkSpeed
	end
end

-- Spread players out a little so they don't spawn inside each other.
local function teleport(player: Player, target: BasePart)
	local character = player.Character
	if not character then
		return
	end
	local offset = Vector3.new(math.random(-2, 2), 3, math.random(-2, 2))
	character:PivotTo(CFrame.new(target.Position + offset))
end

local function playersIn(location: string): { Player }
	local list = {}
	for _, player in Players:GetPlayers() do
		if PlayerState.getLocation(player) == location then
			table.insert(list, player)
		end
	end
	return list
end

local function travel(toState: string, message: string, direction: string)
	sub:SetAttribute("TravelDirection", direction)
	setSubState(PlayerState.SubState.Travelling)
	local crew = playersIn(PlayerState.Location.Sub)
	for _, player in crew do
		Notify:FireClient(player, message)
		CameraShake:FireClient(player, 0.4, Config.Dive.TravelTime)
	end
	task.wait(Config.Dive.TravelTime)
	setSubState(toState)
end

consolePrompt.Triggered:Connect(function(player: Player)
	if PlayerState.getLocation(player) ~= PlayerState.Location.Sub then
		return
	end
	local state = getSubState()
	if state == PlayerState.SubState.Idle then
		travel(PlayerState.SubState.Docked, "Diving...", PlayerState.TravelDirection.Down)
		for _, p in playersIn(PlayerState.Location.Sub) do
			Notify:FireClient(p, "Docked at the lab. Use the airlock.")
		end
	elseif state == PlayerState.SubState.Docked then
		if #playersIn(PlayerState.Location.Lab) > 0 then
			Notify:FireClient(player, "Someone is still in the lab!")
			return
		end
		travel(PlayerState.SubState.Idle, "Surfacing...", PlayerState.TravelDirection.Up)
	end
end)

local busy: { [Player]: boolean } = {}

local function move(player: Player, target: BasePart, location: string)
	if busy[player] then
		return
	end
	busy[player] = true
	ScreenFade:FireClient(player, "out")
	task.wait(Config.Dive.FadeTime)
	teleport(player, target)
	setLocation(player, location)
	ScreenFade:FireClient(player, "in")
	busy[player] = nil
end

airlockPrompt.Triggered:Connect(function(player: Player)
	if getSubState() == PlayerState.SubState.Docked and PlayerState.getLocation(player) == PlayerState.Location.Sub then
		move(player, labEntry, PlayerState.Location.Lab)
	end
end)

hatchPrompt.Triggered:Connect(function(player: Player)
	if PlayerState.getLocation(player) == PlayerState.Location.Lab then
		move(player, subSpawn, PlayerState.Location.Sub)
	end
end)

local function onPlayer(player: Player)
	player.CharacterAdded:Connect(function()
		-- Everyone (re)spawns inside the sub.
		setLocation(player, PlayerState.Location.Sub)
	end)
	setLocation(player, PlayerState.Location.Sub)
end

Players.PlayerAdded:Connect(onPlayer)
for _, player in Players:GetPlayers() do
	onPlayer(player)
end
Players.PlayerRemoving:Connect(function(player)
	busy[player] = nil
end)

setSubState(getSubState())
