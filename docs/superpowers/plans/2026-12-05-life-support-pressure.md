# Phase 17 — Life Support Pressure Regulation Plan

## Task 1 — Add pressure task to shared UI
- Add task configuration with four ordered valve targets.
- Add a valve-sequence panel with large touch controls to cycle and confirm valve positions.
- Preserve completed steps across mistakes and panel reopen.
- Keep existing wire-matching UI unchanged for electrical repairs.

## Task 2 — Integrate Life Support station
- Mark Life Support station with `life_support_pressure`.
- Extend the completion handler to restore Life Support metadata, glow, and HUD feedback.
- Keep Electrical Station behavior unchanged.

## Task 3 — Tests and review
- Add Python source-contract tests for task sequence, retry behavior, persistence, touch controls, station registration, and completion.
- Inspect all changed code and docs.
- Record the runtime verification limitation: Godot CLI is unavailable in Debian PRoot, so Android Godot editor testing is still required.
