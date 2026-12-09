--!strict
-- Points every flashlight where its owner is looking.
--   Your own light follows your camera instantly (no lag).
--   Your aim is sent to the server a few times a second, only while your light is on.
--   Other players' lights smoothly follow the "FlashlightAim" attribute on their character.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local Remotes = require(ReplicatedStorage.Shared.Remotes)

local AimFlashlight = Remotes.get("AimFlashlight")
local localPlayer = Players.LocalPlayer

local MIN_DOT = math.cos(math.rad(Config.Flashlight.AimMinAngle))
local lastSentDir = Vector3.zero
local lastSentAt = 0

-- Turns a world direction into the mount's CFrame (relative to the head),
-- never letting the beam point backwards through the head.
local function mountCFrame(head: BasePart, worldDir: Vector3): CFrame
	local rel = head.CFrame:VectorToObjectSpace(worldDir)
	local forward = -rel.Z -- the head faces -Z
	if forward < Config.Flashlight.MinForward then
		rel = Vector3.new(rel.X, rel.Y, -Config.Flashlight.MinForward)
	end
	if rel.Magnitude < 1e-3 then
		rel = Vector3.new(0, 0, -1)
	end
	return CFrame.new(Config.Flashlight.MountOffset) * CFrame.lookAt(Vector3.zero, rel.Unit)
end

local function getMount(character: Model?): (BasePart?, Attachment?)
	local head = character and character:FindFirstChild("Head") :: BasePart?
	local mount = head and head:FindFirstChild("FlashlightMount") :: Attachment?
	return head, mount
end

local function sendAim(camDir: Vector3)
	if localPlayer:GetAttribute("FlashlightOn") ~= true then
		return
	end
	local now = os.clock()
	if now - lastSentAt < Config.Flashlight.AimSendInterval then
		return
	end
	if camDir:Dot(lastSentDir) > MIN_DOT then
		return
	end
	lastSentAt = now
	lastSentDir = camDir
	AimFlashlight:FireServer(camDir)
end

RunService.RenderStepped:Connect(function(dt: number)
	local camera = Workspace.CurrentCamera
	if not camera then
		return
	end
	local camDir = camera.CFrame.LookVector
	local alpha = math.clamp(dt * Config.Flashlight.AimSmoothing, 0, 1)

	for _, player in Players:GetPlayers() do
		local character = player.Character
		local head, mount = getMount(character)
		if not head or not mount or not character then
			continue
		end
		if player == localPlayer then
			mount.CFrame = mountCFrame(head, camDir)
		else
			local aim = character:GetAttribute("FlashlightAim")
			local worldDir = if typeof(aim) == "Vector3" then aim else head.CFrame.LookVector
			mount.CFrame = mount.CFrame:Lerp(mountCFrame(head, worldDir), alpha)
		end
	end

	sendAim(camDir)
end)
