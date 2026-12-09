# CLAUDE.md: submarinegame

Co-op underwater horror game for **Roblox**, inspired by the Steam game *Murky Divers*.
Crews dive in a submarine to abandoned underwater labs, drag corpses back to the sub, shred them for credits and hit a quota, all while sea monsters hunt them.

**Read these before doing anything substantial:**
- `docs/HANDOFF.md`: the full context from the planning conversation (research, competitor, every decision made and why).
- `docs/GAME_DESIGN.md`: what the game is (loop, features, monetisation).
- `docs/ROADMAP.md`: build order with checkboxes. Work on the current step only.

## Tech setup
- Language: **Luau** (`--!strict` at the top of every file).
- Sync: **Rojo**. `default.project.json` maps:
  - `src/shared` -> `ReplicatedStorage.Shared` (ModuleScripts)
  - `src/server` -> `ServerScriptService.Server`
  - `src/client` -> `StarterPlayer.StarterPlayerScripts.Client`
- File suffixes: `.server.luau` = Script, `.client.luau` = LocalScript, `.luau` = ModuleScript.
- Run: `rojo serve`, then press Connect in the Rojo plugin in Studio.
- Multiplayer testing: Studio -> Test -> Clients and Servers -> 2+ players.

## Rules
1. **Server-authoritative.** The server owns oxygen, credits, quota, inventory and damage. Clients only send intent (e.g. "toggle flashlight") through RemoteEvents, and the server validates everything (distance, cooldowns, state).
2. **All RemoteEvents go through `src/shared/Remotes.luau`.** Add new names to its `NAMES` list. Don't create remotes anywhere else.
3. **All tunable numbers go in `src/shared/Config.luau`.** No magic numbers in scripts.
4. **Replicated state uses attributes** (see `src/shared/PlayerState.luau`): `Location`, `Oxygen` and `FlashlightOn` on the Player, and `SubState` on `workspace.Map.Sub`.
5. **Mobile and console must work.** Every action needs a touch button (ContextActionService) or a ProximityPrompt, not just a keyboard key.
6. **Follow the roadmap order.** Don't build monetisation (shop, crates, trading) before the core loop is fun (roadmap Steps 1 to 4).
7. **Third-party code:** check the licence first (MIT is fine, GPL forces open-sourcing, no licence means read-only). Never copy code ripped from other Roblox games. Scan any free model or script for `require(<number>)`, `getfenv`, `setfenv` and `loadstring` before use, because these are common backdoors.
8. **Paid random items (crates):** odds must be shown before purchase, and paid crates must be hidden when `PolicyService:GetPolicyInfoForPlayerAsync(player).ArePaidRandomItemsRestricted` is true. Trading of Robux-bought items must respect `IsPaidItemTradingAllowed`.
9. Keep files small and focused: one service per file, one responsibility each.
10. After changing anything, explain how to test it in Studio.

## Reference code
`reference/midnight-hours/` holds scripts from **Midnight Hours** by rezrift (open-sourced and free to edit or re-upload; credit "rezrift" in the game description). It is **not synced by Rojo**, so read it for ideas and adapt it into `src/`:
- `MonsterBot.lua`: pathfinding chase class (base for sea monsters)
- `MonsterLineOfSightAI.lua`: raycast line-of-sight chase
- `SimplePath.lua`: pathfinding wrapper module
- `RagdollR15.lua` and its README: ragdolls (for draggable corpses)
- `ProductPurchases.lua` / `GamepassCheck.lua`: monetisation handlers
- `*CameraShaker*`: EZ Camera Shake module (jump scares)
These were scanned and are free of backdoors. The only hit was a comment in DataStore2.

## Owner preferences
- The owner (Arya) talks casually and wants hands-on help, so do the work rather than writing long explanations.
- Monetisation: the owner is fine with pay-to-win items. Still follow Rule 8, because it's Roblox policy.
