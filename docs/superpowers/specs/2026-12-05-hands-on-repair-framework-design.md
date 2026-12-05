# Hands-on Repair Framework — Design

**Status:** Approved by user (Approach B; proceed)

## Goal
Make ship restoration a hands-on activity rather than completing systems by repeatedly pressing the generic repair interaction. Begin with one touch-friendly electrical junction repair in Engineering and establish a small reusable task UI that later repair types can share.

## Phase 16 scope
- Add a reusable, task-ID-driven repair panel controller.
- Implement the first task, `electrical_junction`, as a four-wire matching puzzle.
- The player selects a damaged wire and then its matching junction port.
- Correct matches remain locked after an incorrect attempt; mistakes do not erase completed connections.
- Closing the panel preserves correct connections for the current scene session.
- The game pauses while the panel is open and resumes when it closes.
- Completing all four connections marks the Electrical Station as fully restored and updates its visible status light and existing repair HUD.
- The task requires the existing Repair Toolkit.

## Interaction mapping
| Damaged wire | Match tag | Correct port |
|---|---|---|---|
|---|---|
| BUS A | ▲ AMBER | PORT 03 |
| BUS B | ■ CYAN | PORT 01 |
| AUX | ● GREEN | PORT 04 |
| RETURN | ◆ WHITE | PORT 02 |

## Architecture
- `scripts/repair_task_ui.gd` owns the shared task panel, touch buttons, selection state, completed-connection state, and completion signal.
- `player_controller.gd` opens the task for an interactable station carrying `repair_task_id`, handles completion, and updates station/HUD state.
- `engineering_deck.gd` marks only the Electrical Station with `repair_task_id = electrical_junction` in this phase.
- Existing generic interactions for Life Support and Engine Control remain temporary placeholders and are not represented as hands-on repairs yet.

## Constraints
- Godot 4.7 / GDScript, built-in UI and geometry only.
- No paid assets, downloads, plugins, or new dependencies.
- Preserve current mobile controls, camera, scanner, terminals, doors, and existing mission flow.
- No branch creation; commit directly to `main` under the user's prior authorization.

## Acceptance criteria
1. Electrical Station opens a four-wire touch puzzle instead of incrementing repair progress on each press.
2. Correct wire-to-port matches are accepted; wrong matches are rejected without clearing prior correct matches.
3. The user can close and reopen the panel without losing correct connections during the current scene session.
4. The game is paused while the panel is open and resumes on close.
5. Four correct matches emit completion, set Electrical Station progress to 100%, and update its status light/HUD.
6. Other station behavior remains unchanged in this phase.
7. Static tests pass. Android Godot editor runtime verification remains required because the available Debian environment has no Godot executable.
