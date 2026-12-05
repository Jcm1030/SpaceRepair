# Phase 14 — Maintenance Corridor

## Implemented on main

- Extended the Engineering Deck's positive-Z doorway into a 20 m procedural maintenance corridor.
- Added floor, wall, ceiling, industrial lighting, floor guides, and maintenance wall/floor panels.
- Added a two-panel entrance bulkhead that starts open and can be toggled from an interactable wall control.
- Added a solid far bulkhead that reports access denied when interacted with.
- Integrated `door_control` and `locked_door` with the existing player interaction raycast and INTERACT action.
- Preserved the existing player spawn, repair stations, toolkit, terminal, scanner, and scene flow.
- No external assets, dependencies, or paid services were added.

## Changed files

- `scripts/sliding_bulkhead.gd` — sliding panel controller.
- `scripts/engineering_deck.gd` — corridor and procedural bulkhead geometry.
- `scripts/player_controller.gd` — door interaction dispatch.

## Verification status

Static source review was performed for the corridor call, door node paths, panel parenting, interaction metadata, and player dispatch. A Godot runtime parse/build could not be run in this environment because the Godot CLI is unavailable. Android editor verification is still required.

## Android editor test checklist

1. Pull `origin/main` and open the project in Godot 4.7.
2. Run the mission and walk forward through the Engineering Deck opening.
3. Confirm the corridor floor is level with the deck and the walls/ceiling enclose the passage.
4. Aim at the entrance wall control and press INTERACT; confirm both panels slide closed, then open again.
5. Walk to the far end and confirm the sealed bulkhead blocks passage.
6. Aim at the far bulkhead and press INTERACT; confirm the access-denied message appears.
7. Return to Engineering and verify the toolkit, terminal, repair stations, scanner, and mobile controls still work.

Report any parser error from Godot's Debugger or any visual/collision issue before moving on to the next ship section.
