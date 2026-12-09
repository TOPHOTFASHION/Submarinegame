--!strict
-- Player state is stored as attributes on the Player so it replicates to every client automatically.
--   Location: "Sub" | "Lab"
--   Oxygen:   number (0..Config.Oxygen.Max)
-- Sub state is stored on workspace.Map.Sub:
--   SubState: "Idle" | "Travelling" | "Docked"

local PlayerState = {}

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
