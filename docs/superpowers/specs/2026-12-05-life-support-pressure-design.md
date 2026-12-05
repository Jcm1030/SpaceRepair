# Phase 17 — Life Support Pressure Regulation Design

**Status:** Approved by user — pressure-control mechanic.

## Goal
Turn the Engineering Deck Life Support station into a hands-on pressure restoration task, adding a different interaction mechanic to the shared repair panel rather than repeating electrical wire matching.

## Gameplay
The player diagnoses unstable oxygen pressure and manually rotates four valves, confirming each setting in the required order:
1. Bypass isolation — CLOSED
2. Oxygen intake — OPEN
3. Pressure regulator — HALF
4. Distribution — OPEN

Each valve has three positions: CLOSED, HALF, OPEN. Every valve starts in a deliberately incorrect position. The player taps a large rotate control to cycle positions and confirms the setting. Incorrect settings show a pressure warning and can be corrected without losing previously locked valves. Correct steps persist when the panel is closed and reopened during the scene session.

## Integration
- Add a task configuration `life_support_pressure` to the shared repair panel.
- Reuse its task heading, instructions, status, progress, pause behavior, and completion signal.
- Show the valve sequence controls only for the valve task; preserve the existing electrical wiring UI.
- Register the Life Support Station with the new task ID.
- On completion, set its repair progress to 100%, update its description, turn its station glow green, and refresh the existing HUD.

## Constraints
Godot 4.7, built-in UI, mobile touch controls, no paid assets/dependencies, no branch creation, and direct commits to `main`.

## Acceptance criteria
1. Life Support opens the pressure-control task rather than the generic repair increment.
2. The four valves must be configured in the specified order and positions.
3. Wrong positions are rejected without losing completed valve steps.
4. Closing/reopening the panel preserves progress during the current scene session.
5. Completing all steps restores Life Support and updates its visible station status/HUD.
6. Electrical wiring behavior remains available and unchanged.
7. Static source-contract tests pass; Godot runtime validation remains required on Android.
