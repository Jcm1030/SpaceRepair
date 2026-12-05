# Central Ship Layout Implementation Plan

> **For agentic workers:** Native implementation in this session. Steps use checkbox syntax for tracking.

**Goal:** Build a central corridor and physically separate room scenes for each major ship section.

**Architecture:** Engineering Deck owns the continuous corridor, side bulkheads, and placement of separate PackedScenes. A shared procedural room script creates distinct room shells and system-specific equipment from scene-exported configuration. Existing repair task IDs are assigned to the relevant room station.

**Tech Stack:** Godot 4.7, GDScript, PackedScene, procedural MeshInstance3D and StaticBody3D geometry.

**Spec:** `docs/superpowers/specs/2026-12-05-central-ship-layout-design.md`

## Global Constraints
- Use existing Godot 4.7 APIs and built-in primitives.
- No new dependencies, downloads, or paid assets.
- Keep the project mobile-friendly and use low-cost geometry and lights.
- Preserve current player controls, scanner, story evidence, and repair UI.
- Work directly on main; do not create branches.

## Review Focus
- Room entrance transforms must align with the wall openings after side-wing rotation.
- Corridor wall segments must not leave gaps except at intended doorways.
- Sliding bulkhead panels must clear the full opening when open.
- Life Support repair target metadata must still reach the existing player completion callback.
- Existing Crew Quarters evidence and restricted door must remain intact.

---

### Task 1: Shared procedural room builder

**Files:** Create `scripts/ship_section.gd`; create five section scenes.

- [ ] Build a collision-backed room shell with an entrance opening and centered walkway.
- [ ] Add system-specific equipment for Life Support, Engine, Medical, Communications, and Command.
- [ ] Add a repair/interact console with the existing metadata contract.
- [ ] Configure Life Support with `life_support_pressure`; configure remaining future systems without inventing task IDs.

### Task 2: Central corridor and room placement

**Files:** Modify `scripts/engineering_deck.gd`.

- [ ] Extend corridor from Z=6 to Z=82.
- [ ] Split port/starboard wall collision into segments around room entrances.
- [ ] Add physical bulkheads and adjacent interactable controls.
- [ ] Move Crew Quarters to the port-side wing, preserving its PackedScene.
- [ ] Place Life Support and Medical on starboard; Engine and Communications on port; Command at the corridor end.
- [ ] Remove Life Support and Engine stations from Engineering; keep Electrical only.

### Task 3: Source-contract tests and documentation

**Files:** Create `tests/test_phase18_ship_layout.py`; create phase report.

- [ ] Assert room scenes, placements, repair metadata, doors, and room-specific equipment.
- [ ] Record validation limits honestly: no Godot executable is available in the Debian PRoot environment, so Android Godot parsing/runtime validation remains required.
