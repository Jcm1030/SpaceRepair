# AURORA-7 Scanner Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add a mobile-friendly scanner that diagnoses existing ship systems, reveals authored hidden clues/objectives, and persistently records discoveries.

**Architecture:** Keep the current interaction and repair metadata as the source of truth. Add a focused scanner controller for scan filtering, discovery persistence, and log data; connect it to the existing player HUD and add one authored clue to the procedural engineering deck.

**Tech Stack:** Godot 4.7, GDScript, ConfigFile, existing PhysicsDirectSpaceState3D and Control UI.

**Spec:** `docs/design/aurora7-scanner-design.md`

## Global Constraints

- Work directly on `main`; do not create branches or force-push.
- Preserve the current player interaction, repair, terminal, pause, and POV systems.
- Keep the 1280×720 landscape mobile layout readable.
- Use no new dependencies, paid assets, or generated audio.
- Do not claim runtime validation without testing in the Godot Android editor.

## Review Focus

- Missing or malformed save data: load an empty discovery set without blocking gameplay.
- Duplicate scan IDs: keep one log entry and one discovery state.
- Occluded clues: do not reveal targets behind solid geometry.
- Target outside radius or forward cone: do not reveal it.
- Toolkit not yet collected: scanner controls remain unavailable.

---

### Task 1: Scanner discovery and persistence core

**Files:**
- Create: `scripts/aurora7_scanner.gd`
- Test: Godot editor parse/load check and focused manual checks.

**Interfaces:**
- `scan(origin: Vector3, forward: Vector3, space_state: PhysicsDirectSpaceState3D, candidates: Array[Node]) -> Dictionary`
- `get_discoveries() -> Array[Dictionary]`
- `has_discovery(scan_id: String) -> bool`
- `save_discovery(entry: Dictionary) -> void`

- [ ] Define constants for 10m range, 45-degree half-angle, and save path `user://aurora7_investigation.cfg`.
- [ ] Implement safe ConfigFile load/save and stable-ID deduplication.
- [ ] Implement range, forward-cone, and line-of-sight filtering for nodes in `scan_clue`.
- [ ] Return a structured scan result distinguishing diagnostics, new discoveries, and known clues.
- [ ] Verify malformed/missing save, duplicate IDs, range, cone, and occlusion behavior in the Godot editor.

### Task 2: Player HUD and investigation log integration

**Files:**
- Modify: `scripts/player_controller.gd`

**Interfaces:**
- Instantiate and own the scanner controller.
- Add `_on_scan_pressed()`, `_open_investigation_log()`, and `_close_investigation_log()`.

- [ ] Add SCAN and INVESTIGATION LOG controls without overlapping the POV, pause, interact, or objective HUD.
- [ ] Enable scanner controls only after the existing Repair Toolkit pickup.
- [ ] On scan, diagnose the current aimed repair station using its existing `repair_progress` metadata, then evaluate nearby scan clues.
- [ ] Display concise scan feedback and a persistent discovery count.
- [ ] Add a pausing investigation-log overlay with category, title, and description for each discovered entry.
- [ ] Verify existing interaction, repair, terminal pause, general pause, and POV switching are unchanged.

### Task 3: Engineering-deck scan content

**Files:**
- Modify: `scripts/engineering_deck.gd`

**Interfaces:**
- Add one static scan clue node to group `scan_clue`.
- Required metadata: `scan_id`, `scan_title`, `scan_description`, `scan_category`, `scan_hidden`.

- [ ] Add a lightweight physical signal-trace marker in an exploratory location on the engineering deck.
- [ ] Give it stable ID `eng_deck_signal_trace_01` and narrative text that hints at the unexplained signal without revealing the full mystery.
- [ ] Ensure its collision can occlude scanning where appropriate, but the clue itself is discoverable by a clear scan line.
- [ ] Verify the clue can be discovered once and appears in the log after reload.

### Task 4: Integration verification and documentation

**Files:**
- Modify: `docs/phase-13-aurora7-scanner.md`

- [ ] Check all changed GDScript files for consistent Godot 4 syntax and resource paths.
- [ ] Run any available source-level validation; if Godot CLI is unavailable, state that clearly.
- [ ] Record Android editor checks for scanner availability, diagnostics, clue discovery, persistence, occlusion, and regressions.
- [ ] Commit the completed scanner implementation on `main` only after source checks; do not describe pending device tests as passed.
