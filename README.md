# submarinegame

Co-op underwater horror for Roblox: dive to abandoned labs, drag corpses back, shred them for cash, don't get eaten.

## First-time setup (Windows or Mac)
1. Install **Roblox Studio**, **VS Code**, **Git** and **Claude Code**.
2. Install **Rokit** (Roblox tool installer): https://github.com/rojo-rbx/rokit
3. Open a terminal in this folder and run:
   ```bash
   rokit init
   rokit add rojo-rbx/rojo
   rojo plugin install
   ```
4. Push to GitHub (repo name `submarinegame`):
   ```bash
   git init
   git add .
   git commit -m "Starter project"
   git branch -M main
   git remote add origin https://github.com/<your-username>/submarinegame.git
   git push -u origin main
   ```

## Every time you work on it
1. In this folder: `rojo serve`
2. Open Roblox Studio with a new **Baseplate** place. Delete the Baseplate part, open the **Rojo** plugin and click **Connect**.
3. Press **Play**. You spawn in the grey sub:
   - Use the **Dive** console. The sub shakes and docks at the lab.
   - Use the **Airlock** to enter the lab (it's dark, oxygen drains, press **F** for the flashlight).
   - Use the **Return hatch** in the lab to get back to the sub (oxygen refills).
   - Use the console again to **Surface** (only when nobody is in the lab).
4. Save the Studio place file somewhere outside this folder. Rojo only owns the code.

## Working with Claude Code
Open this folder in Claude Code. It reads `CLAUDE.md` automatically, which points it to:
- `docs/HANDOFF.md`: everything from the planning chat
- `docs/GAME_DESIGN.md`: the game design
- `docs/ROADMAP.md`: what to build next

A good first prompt:
> Read CLAUDE.md and docs/HANDOFF.md. Then help me test Step 1 in Studio and start Step 2 from docs/ROADMAP.md.

## Credits
Reference code in `reference/midnight-hours/` comes from *Midnight Hours* by **rezrift** (open-sourced). Credit "rezrift" in the game description if any of it ships.
