# Handoff: everything decided in the planning chat (9 Dec 2026)

This file carries the full context of the planning conversation between Arya and Claude (claude.ai) into Claude Code. Read it once at the start of a session that needs background.

---

## 1. How we got here
Arya wanted a **niche Steam horror game** with simple mechanics and strong reviews that **hasn't been copied to Roblox yet**, to port the concept to Roblox and make money.

Ideas looked at, in order:
- **Big well-known horror games** (Exit 8, FNAF, Phasmophobia, Lethal Company...): rejected because they're already copied everywhere on Roblox.
- **Niche single-player ideas:** Dead Letter Dept., Kiosk, Who's at the Door, No Players Online, Dead Plate, SLACKJAW, an eyes-closed mechanic game, and more.
  - **Dead Letter Dept.** (typing horror, Belief Engine, Jan 2025, Overwhelmingly Positive) was researched in depth. No Roblox port was found. Its weakness on Roblox is that typing is bad on mobile and console. It's logged as idea #1 in Arya's Claude Doc "Roblox Horror Game Ideas".
- **Co-op shortlist** (Arya wanted co-op):
  - **The Headliners** (KAFI): photograph monsters in a city, 1–8 players, ~1M copies sold. Kept as a backup idea.
  - **Cursed Companions:** each player has a forbidden word, and the game listens to voice. **Rejected**, because Roblox scripts can't read what people say on voice chat.
  - **Murky Divers (CHOSEN).**

## 2. Murky Divers: the source game
- Developer: Embers (published by Oro Interactive). Built in **Unreal Engine**, not portable code-wise.
- Early Access June 2024, full release 12 Dec 2024. ~$8.99, often ~$4.49 on sale.
- Solo up to 8 players on PC (16 on PS5). Sub size scales with crew (small 1–2, regular 3–4, large 5–8).
- Loop: crew a **blind submarine** (pilot by sonar and stations), dive to PharmaCorp's abandoned underwater labs, **retrieve corpses**, bring them back and **shred them for credits**, avoid abyssal monsters. Procedurally generated wrecks, proximity voice chat.
- Steam stats (late 2026): ~30–120 concurrent players, all-time peak 1,751 (20 Jun 2024), ~5k reviews at ~88% positive, est. ~679k total players (PlayTracker).
- The official **MurkyDiversMod** GitHub repo (EmbersGames) is just a GPL-3.0 modding kit with proxy assets. It has **no game source** and isn't useful for this build.

## 3. Competitor already on Roblox: "Submerged [BETA]" by Ballast Inc.
- Created on Roblox 30 Sep 2026. All-time peak **~1.8K CCU on 14 Nov 2026**. ~270–430 avg CCU, 645K+ visits, 22K+ favourites, ~13 min avg session.
- Its own listed inspirations: UBOAT, Subnautica, Iron Lung, Barotrauma, so it's not a direct Murky Divers port.
- Its loop: a crew shares one sub and splits steering, **hull-leak repair** and **manning guns**. Swim out in a diving suit, fight or flee sea monsters, **dive deeper through layers**, unlock subs, and an **NPC crew** option for solo players.
- **The gap we take:** exploring labs on foot, plus **retrieving and shredding corpses against a quota**, plus physics comedy. Nobody on Roblox was found doing that loop.
- It proves demand: a buggy beta hit 1.8K CCU.

## 4. Key decisions
| Topic | Decision |
|---|---|
| Game | Roblox take on Murky Divers. Concept and mechanics only, no assets or names. |
| Sub travel | **Faked**: the sub is a room, travel is fade + shake + sound. No sub physics. |
| Swimming | **Hybrid**: terrain water in the open ocean, custom swim controller inside labs, slower and sinking while carrying a body. |
| Labs | Procedural prefab rooms (like Doors), themed labs. |
| Monster AI | Start from Midnight Hours' `MonsterBot` (pathfinding) + line-of-sight raycast, then add flashlight and noise reactions. |
| Corpses | Ragdolls (Midnight Hours `RagdollR15` as reference). |
| Black market buyer | **Yes, confirmed by Arya.** |
| Monetisation | Game passes, dev products, **crates + trading** (Arya wants these), private servers, codes. Arya is fine with pay-to-win. Roblox rules still apply: show crate odds, `PolicyService` checks for paid random items and paid-item trading. |
| Build order | Roadmap Steps 0–7 (see `docs/ROADMAP.md`). Money features only after the core loop is fun. |
| Tooling | Rojo + VS Code + Claude Code + private GitHub repo **`submarinegame`**. |

## 5. Rough effort estimate (from the chat; a guess, not measured)
The biggest of the ideas looked at: sub stations, swimming, carrying, procedural rooms, monsters. Roughly 4–7M tokens / ~15–20 Claude Code sessions to a polished version. The MVP (Steps 1–3) is much smaller.

## 6. Code sources and rules
- **Midnight Hours** by rezrift: open-sourced and free to edit or re-upload, credit "rezrift" appreciated. Useful scripts are copied into `reference/midnight-hours/`. All 99 of its scripts were scanned for backdoors and are clean.
- Other places to find code: DevForum (Community Resources / `open-source` tag), GitHub topics `roblox`, `roblox-game` and `rojo`, uncopylocked games, and the Creator Store. Always check licences and scan for backdoors.
- **Never** rip scripts from other Roblox games (it's against the Roblox ToS, and server code can't be reached anyway).

## 7. Current status
- Starter project created (this repo). **Step 1 code is written but not yet tested in Studio.**
- Next: test Step 1 -> tune `Config.luau` -> start Step 2 (corpses, carrying, shredder, quota).
