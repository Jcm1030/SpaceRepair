# Crew Quarters Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [x]`) syntax for tracking.

**Goal:** Build a seamless, abandoned Crew Quarters beyond the maintenance corridor with an operable bulkhead, environmental clues, a recovered crew log, and a sealed restricted area.

**Architecture:** Keep the existing Engineering Deck responsible for corridor geometry and instantiate a dedicated `CrewQuarters` scene at the far corridor endpoint. The new scene owns its residential geometry, props, emergency lighting, crew terminal, and scanner clue; the existing player interaction UI and scanner persistence are reused with narrowly scoped additions.

**Tech Stack:** Godot 4.7, GDScript, built-in 3D nodes and materials, existing player interaction and scanner systems.

**Spec:** `docs/superpowers/specs/2026-12-05-crew-quarters-design.md`

## Global Constraints

- Target Godot 4.7 and the current Android landscape/mobile renderer.
- Use GDScript and built-in 3D nodes/materials only.
- No new dependencies, paid assets, or external asset downloads.
- Preserve existing Engineering Deck interactions, scanner discoveries, player controls, and HUD.
- Keep geometry lightweight and avoid excessive dynamic lights/shadows for mobile performance.
- No enemies, combat, jump scares, or scripted monster encounters.
- Runtime verification must be completed in the user's Godot Android editor; no Godot CLI is available in the current Debian environment.

## Review Focus

- Corridor-to-room seam: scene placement and floor height must not create a gap, lip, or collision overlap that blocks the player.
- Bulkhead collision: two sliding panels must fully clear the 4.4 m corridor opening when open and seal it when closed.
- Interaction reach: bulkhead control and crew terminal must be targetable within the existing 3.2 m interaction distance.
- Scanner visibility: clue must be in the existing 10 m / 45-degree scan cone and have clear line of sight from a reachable position.
- Mobile readability/performance: terminal text and emergency lighting must remain legible without excessive lights or shadows.

---

### Task 1: Create the self-contained Crew Quarters scene builder

**Files:**
- Create: `scripts/crew_quarters.gd`
- Create: `scenes/crew_quarters.tscn`

**Interfaces:**
- Produces: a `Node3D` scene named `CrewQuarters`; script builds all internal geometry in `_ready()`.
- Produces: interactable `StaticBody3D` named `CrewTerminal` with metadata `interaction_kind = "crew_terminal"`.
- Produces: scanner clue in group `scan_clue` with `scan_id = "crew_quarters_disturbance_01"`, title, description, category, and `scan_hidden = true`.
- Produces: interactable restricted door body with `interaction_kind = "locked_door"`.

- [x] **Step 1: Define the scene contract and verify it statically**
  - Check the new scene root is `Node3D` and attaches `scripts/crew_quarters.gd`.
  - Check all interactables use the existing `interactable` group and metadata names consumed by `player_controller.gd`.
  - Check the scanner clue uses a unique non-empty ID and all required scanner metadata.

- [x] **Step 2: Implement the room shell and walkable layout**
  - Add floor, side walls, ceiling, and far wall with collision.
  - Align the entrance opening to a 4.4 m width and the corridor's 3.3 m clear height; keep floor at local Y=0.
  - Build a central common room with side sleeping cabins and an obvious clear central route.

- [x] **Step 3: Add restrained abandoned environmental details**
  - Add cabin bunks, lockers, open storage, scattered personal effects, a dropped medical kit/datapad, and one or two displaced/overturned objects.
  - Use visual-only geometry for small props; add collision only to large props that can obstruct movement.
  - Add subdued emergency light fixtures, a small number of low-energy lights, and failed/dark fixtures.

- [x] **Step 4: Add crew terminal, clue, and restricted section**
  - Add a terminal console body with the `crew_terminal` interaction kind.
  - Add the scanner clue `crew_quarters_disturbance_01` with concise evidence that the crew heard the signal and were instructed to stay clear of a restricted section.
  - Add a visible sealed restricted door and interactable access-denied body.
  - Statically verify room bounds, object placement, collision intent, interaction metadata, and clue uniqueness.

- [x] **Step 5: Commit the self-contained scene**
  - Commit `scripts/crew_quarters.gd` and `scenes/crew_quarters.tscn` as `feat: add abandoned crew quarters scene`.

### Task 2: Extend the corridor bulkhead and connect the new scene

**Files:**
- Modify: `scripts/engineering_deck.gd`
- Modify: `scripts/sliding_bulkhead.gd` only if the existing controller cannot safely serve the far door.

**Interfaces:**
- Consumes: `scenes/crew_quarters.tscn` from Task 1.
- Produces: a far corridor bulkhead with two physical sliding panels and a nearby `door_control` body.
- Produces: an instance of `CrewQuarters` centered at local `(0, 0, 26.0)` or a statically verified adjusted transform that aligns the entrance with the existing far bulkhead at Z=25.55.

- [x] **Step 1: Verify the existing far-door boundary and placement**
  - Assert the corridor floor spans Z=6 through Z=26 and the far bulkhead currently sits at Z=25.55.
  - Derive the Crew Quarters entrance transform so its floor overlaps the corridor floor slightly and its entrance aligns with the 4.4 m corridor width.

- [x] **Step 2: Replace the permanent far barrier with a two-panel sliding bulkhead**
  - Use two `StaticBody3D` panels and the existing sliding controller pattern.
  - Start closed; open/retract far enough to clear the central route without leaving the corridor unsealed when closed.
  - Place the control on a side wall reachable from the corridor and mark it `interactable` / `door_control` with the controller reference.

- [x] **Step 3: Instance the Crew Quarters scene beyond the bulkhead**
  - Preload `res://scenes/crew_quarters.tscn` and add one instance from `_build_maintenance_corridor()`.
  - Keep the room entrance open behind the far bulkhead; do not add a loading screen or scene transition.
  - Verify static placement, doorway width, floor continuity, and no duplicate parenting.

- [x] **Step 4: Commit the connection**
  - Commit as `feat: connect crew quarters beyond maintenance corridor`.

### Task 3: Integrate the crew terminal into the existing player interaction UI

**Files:**
- Modify: `scripts/player_controller.gd`

**Interfaces:**
- Consumes: `interaction_kind = "crew_terminal"` and terminal metadata from Task 1.
- Produces: `_terminal_records()` remains unchanged for the engineering archive; crew terminal opens a dedicated crew-log display using the existing terminal overlay and close behavior.

- [x] **Step 1: Add a focused interaction test/check for the new kind**
  - Verify `_interact()` has a `crew_terminal` branch that does not change the behavior of existing `terminal`, `station`, `tool`, `door_control`, or `locked_door` branches.
  - Verify the crew log overlay can be closed through the existing close control and unpauses the game.

- [x] **Step 2: Implement the crew terminal record content**
  - Add one short recovered log entry, attributed to a crew member, about the signal response and an instruction to remain clear of a restricted section.
  - Keep the text ambiguous and avoid revealing ORPHEUS's full role or the final mystery.
  - Set the terminal heading/body and show the existing terminal overlay; do not add a second overlay system.

- [x] **Step 3: Statically verify interaction compatibility**
  - Check the target is still a `StaticBody3D` accepted by the existing raycast.
  - Check the crew terminal is reachable within 3.2 m from the clear route and its interaction metadata matches the new branch.

- [x] **Step 4: Commit the interaction integration**
  - Commit as `feat: add recoverable crew quarters log`.

### Task 4: Static verification and phase report

**Files:**
- Create: `docs/phase-15-crew-quarters.md`

- [x] **Step 1: Run static acceptance checks**
  - Verify the room scene and script paths exist and are referenced by the deck.
  - Verify the far bulkhead has two panels, controller, reachable control, and closed initial state.
  - Verify floor/wall/ceiling collision and the room-to-corridor seam dimensions.
  - Verify terminal and locked-door interaction metadata.
  - Verify scanner clue group, stable unique ID, title, description, and category.
  - Verify existing scanner and engineering interactions remain present.
  - Verify no project dependencies or paid/external assets were added.

- [x] **Step 2: Record limitations and Android runtime checklist**
  - Document static checks and explicitly state that Godot parsing/runtime was not executed in this environment.
  - Ask the user to test walking from Engineering Deck through the corridor, opening the far bulkhead, navigating the common room/cabins, reading the crew log, scanning the clue, and confirming restricted access remains sealed.

- [x] **Step 3: Commit the report**
  - Commit as `docs: record phase 15 crew quarters implementation`.