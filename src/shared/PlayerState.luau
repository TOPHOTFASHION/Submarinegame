--!strict
-- Player state is stored as attributes on the Player so it replicates to every client automatically.
--   Location: "Sub" | "Lab"
--   Oxygen:   number (0..Config.Oxygen.Max)
--   FlashlightOn: boolean
-- Stored on the Character:
--   FlashlightAim: Vector3 (world-space unit direction the flashlight points)
-- Sub state is stored on workspace.Map.Sub:
--   SubState: "Idle" | "Travelling" | "Docked"
--   TravelDirection: "Down" | "Up" (which way the sub is going while Travelling)

local PlayerState = {}

PlayerState.TravelDirection = {
	Down = "Down",
	Up = "Up",
}

PlayerState.Location = {
	Sub = "Sub",
	Lab = "Lab",
}

PlayerState.SubState = {
	Idle = "Idle",
	Travelling = "Travelling",
	Docked = "Docked",
}

function PlayerState.getLocation(player: Player): string
	return player:GetAttribute("Location") or PlayerState.Location.Sub
end

return PlayerState
