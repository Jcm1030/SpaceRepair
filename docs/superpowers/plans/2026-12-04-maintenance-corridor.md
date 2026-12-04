# Maintenance Corridor Implementation Plan

> **For agentic workers:** Native execution in this session. Steps are tracked here.

**Goal:** Extend the Engineering Deck into a continuous walkable maintenance corridor with one operable entrance bulkhead and one locked far bulkhead.

**Architecture:** Keep corridor geometry procedural in `scripts/engineering_deck.gd`. Put sliding panel motion in a small `scripts/sliding_bulkhead.gd` controller, and extend the existing player interaction dispatcher only for door controls and locked doors.

**Tech Stack:** Godot 4.7, GDScript, built-in 3D nodes and materials.

**Spec:** `docs/superpowers/specs/2026-12-04-maintenance-corridor-design.md`

## Global Constraints

- Preserve the existing Engineering Deck, player spawn, stations, toolkit, terminal, scanner, HUD, and scene paths.
- Seamless positive-Z corridor from the existing opening at approximately Z=5.9.
- Entrance starts open; far bulkhead stays closed and inaccessible.
- Use built-in nodes and existing material library only; no dependencies or paid assets.
- Runtime verification must be done in the user's Godot Android editor; no Godot CLI is available here.

## Review Focus

- Player collision must pass from the deck floor onto the corridor floor without a gap or step.
- Entrance panels must not obstruct the route while open and must block the opening while closed.
- Door control must be within the existing 3.2 m raycast interaction range.
- Locked far door must remain solid and report restricted access.
- Existing interactable types and scanner behavior must remain unchanged.

---

### Task 1: Sliding bulkhead controller

**Files:**
- Create: `scripts/sliding_bulkhead.gd`

**Interfaces:**
- Produces: `toggle_door()`, `set_open(is_open: bool)`, `is_open: bool`.

- [ ] Create a controller that stores the two panel bodies, tweens them between closed and retracted X positions, and updates collision with their physical positions.
- [ ] Keep initial state configurable; entrance starts open.
- [ ] Statically inspect names, types, and tween lifecycle.

### Task 2: Procedural corridor and door geometry

**Files:**
- Modify: `scripts/engineering_deck.gd`

**Interfaces:**
- Consumes: sliding bulkhead controller methods from Task 1.
- Produces: `_build_maintenance_corridor()`, called from `_ready()`.

- [ ] Add corridor floor, side walls, ceiling, trim, floor guidance, industrial lights, and far bulkhead with collision.
- [ ] Add entrance bulkhead panels and an interactable control body.
- [ ] Add a far-door interactable body that remains locked.
- [ ] Keep all geometry centered on the existing doorway and aligned to the main scene floor.

### Task 3: Player interaction integration

**Files:**
- Modify: `scripts/player_controller.gd`

**Interfaces:**
- Consumes: door-control metadata and controller reference created by Task 2.
- Adds: `door_control` dispatch to toggle entrance; `locked_door` dispatch to show access denial.

- [ ] Preserve existing tool, terminal, and station branches.
- [ ] Ensure door controls use the existing interaction raycast and mobile INTERACT button.

### Task 4: Verification and documentation

**Files:**
- Create: `docs/phase-14-maintenance-corridor.md`

- [ ] Review all changed GDScript for indentation, node parenting, collision dimensions, and metadata consistency.
- [ ] Confirm no unrelated files or dependencies changed.
- [ ] Record static verification and the exact Android runtime checks still required.
