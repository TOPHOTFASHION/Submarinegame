--!strict
-- Single place that creates (server) or finds (client) every RemoteEvent.
-- Usage: local Remotes = require(ReplicatedStorage.Shared.Remotes); Remotes.get("Notify")

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local NAMES = {
	"ToggleFlashlight", -- client -> server: player pressed the flashlight key/button
	"AimFlashlight", -- client -> server: (lookDirection: Vector3) where the camera points
	"ScreenFade", -- server -> client: ("out" | "in", optionalText)
	"Notify", -- server -> client: (text)
	"CameraShake", -- server -> client: (intensity, duration)
}

local FOLDER_NAME = "Remotes"

local Remotes = {}

local function getFolder(): Folder
	if RunService:IsServer() then
		local folder = ReplicatedStorage:FindFirstChild(FOLDER_NAME)
		if not folder then
			folder = Instance.new("Folder")
			folder.Name = FOLDER_NAME
			folder.Parent = ReplicatedStorage
		end
		for _, name in NAMES do
			if not folder:FindFirstChild(name) then
				local remote = Instance.new("RemoteEvent")
				remote.Name = name
				remote.Parent = folder
			end
		end
		return folder :: Folder
	end
	return ReplicatedStorage:WaitForChild(FOLDER_NAME) :: Folder
end

function Remotes.get(name: string): RemoteEvent
	assert(table.find(NAMES, name), `Unknown remote "{name}" - add it to NAMES in Remotes.luau`)
	return getFolder():WaitForChild(name) :: RemoteEvent
end

-- Server calls this once at startup so remotes exist before any client asks.
function Remotes.init()
	getFolder()
end

return Remotes
