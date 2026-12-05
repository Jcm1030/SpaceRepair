# Phase 13 — AURORA-7 Scanner

## Implemented

- Added a scanner controller with a 10 m range, 45-degree forward cone, and physics line-of-sight filtering.
- Existing repair stations are diagnosed from the player's current interaction target; repair progress remains owned by the station metadata.
- Authored a hidden signal trace in the engineering deck with stable ID `eng_deck_signal_trace_01`.
- Added mobile SCAN and LOG controls. They remain hidden until the Repair Toolkit is collected.
- Added a pausing investigation-log overlay. Discoveries are saved to `user://aurora7_investigation.cfg` and deduplicated by stable ID.
- The scanner does not repair systems, complete objectives, or detect through solid walls.

## Verification status

The source files have been reviewed for API wiring, toolkit gating, persistence, clue metadata, scan filtering, and UI integration. No automated GDScript test was run: the available Debian environment does not have the Godot CLI, and the Android Godot editor has not yet been used to parse or run this phase.

## Required Android Godot editor checks

These checks are still pending and must be performed on the device before this phase is considered runtime-verified:

1. Open the project and confirm there are no GDScript parse or resource-load errors.
2. Start the engineering mission. Confirm SCAN and LOG are unavailable before collecting the Repair Toolkit.
3. Collect the toolkit. Confirm both controls appear.
4. Aim directly at Electrical, Life Support, and Engine Control; scan and confirm each diagnostic reports the current integrity.
5. Scan toward the hidden signal trace from the engineering deck walkway. Confirm the first scan reports a new discovery and the log contains one entry.
6. Scan the same trace again. Confirm it reports an existing record and does not add a duplicate.
7. Close and restart the mission. Confirm the discovery remains in the log.
8. Verify that a clue behind a solid wall and a clue outside the range or forward cone are not revealed.
9. Confirm ordinary interaction, repairs, terminal pause/close, general pause, and POV switching still work.

## Known limitations

- The first authored clue is a subtle visual marker rather than a detailed 3D evidence prop.
- Scanner feedback is HUD text; this phase does not add a handheld scanner model or audio effects.
- Source-level checks do not substitute for running the project in the Android Godot editor.
