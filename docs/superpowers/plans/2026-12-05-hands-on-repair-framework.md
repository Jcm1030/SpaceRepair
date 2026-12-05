# Hands-on Repair Framework — Implementation Plan

**Spec:** `docs/superpowers/specs/2026-12-05-hands-on-repair-framework-design.md`
**Execution:** Native, direct implementation on `main` (previously authorized by user).

## Task 1 — Shared repair task UI
- Add `scripts/repair_task_ui.gd` with a task-ID registry, touch-sized source/port buttons, persistent correct-match state, mismatch feedback, close/resume behavior, and `task_completed` signal.
- Add Python source-contract tests first; observe failure before implementation and run them again after implementation.

## Task 2 — Engineering integration
- Mark Electrical Station with `repair_task_id = electrical_junction`.
- Build the repair UI with the existing interaction CanvasLayer.
- Route Electrical Station interaction to the task UI after the existing toolkit check.
- On task completion, set station progress to 100%, update its light, and refresh HUD/interaction state.
- Preserve generic behavior for Life Support and Engine Control.
- Test the repair UI's source contract; separately inspect the fetched player/deck source for task registration and completion wiring.

## Task 3 — Documentation and review
- Add a phase report and review all changed files for task-state, pause-state, signal, and interaction regressions.
- Run the focused Python source-contract tests in the available scratch workspace; run the full repository suite when a full checkout is available.
- Record that Godot parsing/runtime could not be executed in Debian because Godot CLI is not installed; request Android Godot editor validation.

## Interfaces
- UI → player: `task_completed(task_id: String)` signal.
- Player → UI: `open_task(task_id: String)`.
- Player → station: `repair_progress` metadata becomes 100 after successful task completion.
- Engineering station → player: `repair_task_id` metadata identifies the task.

## Review focus
- Incorrect wire selections must not erase completed connections.
- Reopening a task must preserve state and not emit completion repeatedly.
- Closing a task must unpause the tree.
- Only the Electrical Station should switch to hands-on task behavior in this phase.
