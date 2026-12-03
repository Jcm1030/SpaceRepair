# Phase 5 — Repair Gameplay Loop

## Included

- Repair stations are registered as gameplay objectives.
- Each station starts at 0% restored integrity.
- The player must collect the Repair Toolkit from the tool cabinet before repairing systems.
- The interaction button changes to **REPAIR** when targeting a repair station.
- Each repair interaction restores 25% integrity by default; four successful interactions complete a station.
- Completed stations show 100% integrity and cannot be repaired again.
- The HUD tracks completed systems and whether the toolkit has been collected.
- The HUD displays **DECK SECURED** after all three systems are restored.

## Android Godot test

1. Pull the `feature/phase-5-repair-gameplay` branch into a separate test copy.
2. Open the project in Godot 4.7 and run the main scene in landscape.
3. Confirm the HUD starts at `SYSTEMS: 0/3 | TOOLS: 0`.
4. Approach the tool cabinet, aim at it, and tap **INTERACT**.
5. Confirm the HUD changes to show one tool and the prompt confirms toolkit acquisition.
6. Approach each of the three repair stations: Electrical, Life Support, and Engine Control.
7. Before collecting the toolkit, confirm a station refuses repair and points the player toward the tool cabinet.
8. With the toolkit, tap **REPAIR** four times at one station; confirm integrity advances by 25% to 100%.
9. Confirm the HUD completed-system count increments and the station's interaction becomes disabled at 100%.
10. Repeat for all three stations and confirm the HUD displays **DECK SECURED**.
11. Check the Godot debugger and output panel for script, scene, or physics errors.

## Notes

- The project remains landscape at 1280×720 and targets Godot 4.7.
- This branch builds on `feature/phase-4-camera-system`; it does not modify `main`.
- Repair progress is currently runtime-only and resets when the scene is restarted. Save/load persistence is a later phase.
- Run the project in the Android Godot editor before merging this branch into `main`.
