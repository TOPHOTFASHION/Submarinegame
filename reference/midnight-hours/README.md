# Reference: Midnight Hours (by rezrift)

Source: https://github.com/rezrift/Midnight-Hours (open-sourced; the author offers it free to download, edit and re-upload, credit "rezrift" appreciated).

These scripts were extracted from `MidnightHoursMultiplayer.rbxl` as plain text. They're **not synced by Rojo** and are for reading and adapting only. All were scanned for backdoors (`require(<id>)`, `loadstring`, `getfenv`, `setfenv`) and are clean.

| File | Original location | Use for |
|---|---|---|
| MonsterBot.lua | ReplicatedStorage/Baddie/NewAI/Bot | Pathfinding chase class (sea monster base) |
| MonsterLineOfSightAI.lua | ReplicatedStorage/Baddie/AI | Raycast line-of-sight chase |
| SimplePath.lua | ServerStorage/ServerModules/SimplePath | Pathfinding wrapper module |
| RagdollR15.lua + _README | StarterCharacterScripts/RagdollR15 | Ragdoll corpses (by orange451) |
| ProductPurchases.lua | ServerScriptService/ProductPurchases | Dev product receipt handling |
| GamepassCheck.lua | ServerScriptService/BeMonsterGamepass | Game pass ownership check |
| *CameraShaker* | StarterGui/RemoteHandler/CameraShaker | EZ Camera Shake (jump scares) |

Note: these were written for Midnight Hours' own setup (folder names, animations, attributes), so adapt rather than paste.
