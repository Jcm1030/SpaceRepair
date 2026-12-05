# Phase 15 — Abandoned Crew Quarters

**Status:** Implemented; static acceptance checks passed. Godot Android runtime verification is pending.

## Delivered

- Added `scenes/crew_quarters.tscn` and `scripts/crew_quarters.gd` as a self-contained procedural residential area.
- Built a central common room, side sleeping cabins, lockers, bunks, scattered belongings, an overturned chair, dropped datapad/medical kit, damaged fixture, and subdued emergency lighting.
- Connected the room directly beyond the maintenance corridor. The room floor overlaps the corridor floor by 0.6 m at the same height; the entrance remains a continuous walkable route.
- Replaced the far sealed barrier with a two-panel sliding bulkhead. It starts closed and retracts far enough to clear the 4.4 m corridor opening. The nearby side-wall control uses the existing interaction system.
- Added a crew/security terminal that displays a recovered crew log through the existing terminal overlay and close behavior. The engineering archive record list was left unchanged.
- Added scanner clue `crew_quarters_disturbance_01` using the existing `scan_clue` metadata contract and persistence system.
- Added a visible restricted-section door that remains locked and uses the existing access-denied interaction.

## Static verification

The final source-level acceptance run passed **13/13 checks**:

1. Crew Quarters scene root and script attachment.
2. Floor, perimeter walls, entrance header, and ceiling collision.
3. 4.4 m entrance alignment and central walkway.
4. Scene instance placement and corridor-floor overlap.
5. Two-panel bulkhead, closed initial state, and opening travel.
6. Door-control interaction metadata and controller reference.
7. Crew terminal metadata and player interaction branch.
8. Reused terminal overlay and close/unpause behavior.
9. Engineering archive records unchanged against the implementation base.
10. Existing tool, terminal, door-control, locked-door, and station interaction branches preserved.
11. Scanner clue metadata and existing investigation save path preserved.
12. Restricted section remains locked.
13. No new dependencies, imported assets, or external asset references.

These are source-level checks, not a Godot parse or gameplay test.

## Runtime verification still required

Godot CLI is not available in the current Debian environment, so the project has **not** been parsed or launched here. Please verify in the Godot 4.7 Android editor:

1. Pull the latest `main` and open the project. Confirm there are no parse errors.
2. Walk from Engineering Deck through the maintenance corridor.
3. Use the new side-wall control to open the far bulkhead; confirm both panels retract and the 4.4 m route is clear.
4. Walk into the common room and cabins; check the floor seam, collision, and mobile performance.
5. Interact with the crew terminal, read the log, close it, and confirm gameplay resumes.
6. Use the scanner on the signal residue in the common room; confirm the new discovery appears in the investigation log.
7. Interact with the restricted door and confirm it remains sealed.
8. Recheck the engineering terminal, repair stations, and existing scanner clue.

## Implementation notes

- Built with Godot primitives and materials only; no paid assets, new dependencies, or external downloads.
- The approved design and implementation plan are saved under `docs/superpowers/`.
- Runtime behavior remains unverified until the Android editor checklist above is completed.
