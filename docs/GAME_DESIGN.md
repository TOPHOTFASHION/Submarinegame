# Game design: submarinegame

Working title: **submarinegame** (final name TBD).
Genre: co-op underwater horror, 1–8 players (solo supported with an NPC crew later).
Inspired by: *Murky Divers* (Embers, Steam). Copy the concept and mechanics only, never names, assets or text.

## Core loop (one "shift")
1. Crew spawns in the **sub**.
2. Someone uses the **dive console**. The sub travels (fade, shake, engine sounds) and docks at a **lab**.
3. Players exit through the **airlock** into the lab: dark, flooded, with flashlights and oxygen draining.
4. Find **corpses** and drag them back to the sub (ragdoll physics, slow while carrying).
5. **Shred** them in the sub to earn **credits**, or sell rare or intact ones to the **black market buyer** for more.
6. Avoid **sea monsters** that hunt by sight, sound and flashlight.
7. Surface before oxygen or time runs out. Each shift has a **quota**, and if you miss it the crew gets **fired** (run wipe).

## Movement
- **Sub travel is faked:** the sub is a room. Travel is a fade, shake and sound, then the next location. No submarine physics.
- **Swimming (hybrid):**
  - Open ocean between the sub and the lab uses Roblox terrain water (built-in swimming), and oxygen drains faster there.
  - Inside the labs, a custom swim/walk controller: fog, blue tint, bubbles, slow floaty movement, and a mix of flooded and dry rooms.
  - Carrying a body makes you slower and you sink slightly.
- Heavy diving boots in labs: lower walk speed (`Config.Movement.LabWalkSpeed`).

## Labs
- **Procedural:** 15–20 prefab rooms snapped together randomly each dive (the Doors approach).
- **Lab themes**, each with its own monster: cloning lab, fish-hybrid lab, sunken hospital, and more later.
- **Flooding rooms on a timer:** grab what you can and get out.

## Corpses
- Ragdoll bodies you drag. **Heavy bodies need two players.**
- **Fake corpses:** about 1 in every few twitches awake while you drag it (jump scare).
- Body parts / intact bodies are worth different amounts.

## Monsters
- Base AI: pathfinding chase (see `reference/midnight-hours/MonsterBot.lua`) plus line-of-sight raycast.
- States: patrol -> hear noise / see flashlight -> chase -> lose track -> search -> patrol.
- They react to flashlights, noise and players dragging bodies.
- Start with 2–3 monsters and add one per lab theme.

## Personality and events
- **Company boss on the radio:** a sarcastic voice gives orders (like the Lethal Company announcer).
- **Random events:** blackout, a giant shadow passing the window, the sub getting grabbed.
- **Dead players become a small fish:** they can swim around, annoy teammates or lure monsters, so they keep playing.
- **Photo mode:** bonus credits for monster selfies (also free marketing).

## Monetisation (only after the core loop is fun)
- **Game passes:** bigger sub (large friend groups), extra inventory slot, VIP dock.
- **Dev products:** revive, extra oxygen, skip-quota token.
- **Crates (paid random items):** suit skins, helmets, sub decor, shredder effects, plus whatever else the owner wants (owner is fine with pay-to-win). **Must** show odds before purchase and check `PolicyService` (`ArePaidRandomItemsRestricted`).
- **Free crates** from credits and rare lab finds.
- **Trading** of crate items: confirmation screen, trade log, and `IsPaidItemTradingAllowed` check.
- **Black market buyer:** pays more for rare or intact bodies, possibly in exclusive crate keys.
- **Private servers.**
- **Codes** for milestones (1K players, 100K visits...).

## What makes it different from the competitor (Submerged by Ballast Inc)
Submerged is about keeping the sub alive (steering, leaks, guns, diving deeper through layers). We focus on:
1. Exploring labs on foot with flashlights and jump scares.
2. Carrying and shredding bodies against a quota (a clear goal every run).
3. Funny physics moments for TikTok clips (dropped corpses, teammates dragged off).
