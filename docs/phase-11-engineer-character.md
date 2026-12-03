# Phase 11 — Engineer Character & Perspective System

## Goal
Establish a reusable AURORA-7 engineer character while preserving the mobile first-person gameplay loop.

## Implemented
- Added `scripts/engineer_character.gd`, a low-poly procedural suit model built from primitive meshes and material overrides. It uses no external textures or large imported assets.
- Added `scenes/engineer_character.tscn` as the reusable character scene for gameplay, menu staging, and future cutscenes.
- Added the full-body engineer to `scenes/player.tscn`.
- Added the same engineer to `scenes/main_menu.tscn` as a menu-world character display.
- Updated `scripts/camera_rig.gd` to hide the full-body model in first person and show it in third person.
- Added first-person forearms, wrist armor, gloves, and suit status lights under the gameplay camera.
- Added subtle movement sway and a short interaction/repair arm motion.
- Retained the existing POV toggle button and mobile input architecture.

## Character design
- Dark blue-gray pressure suit.
- Light metallic shoulder and chest armor.
- Dark helmet visor.
- Orange identification stripe and status accents.
- Compact life-support pack and reinforced boots.

## Technical constraints
- All character geometry is generated from primitive meshes.
- No new external model, texture pack, or paid asset dependency.
- Existing player collision capsule and movement controller remain unchanged.
- The full-body character is visual-only; it does not alter collision or interaction raycasts.

## Validation status
- Changes are committed to `feature/phase-6-main-menu-prototype`.
- Godot runtime validation has not yet been performed on-device.
- Confirm the character scene imports, first-person arms are visible, POV switching works, and the menu character is framed correctly before considering the phase verified.

## Next phase — Phase 12: Airlock Access & Deck Exploration
- Unlock the airlock after the engineering repair objective is complete.
- Add a lightweight procedural transition corridor/airlock, not a large imported corridor model.
- Introduce the first post-repair ORPHEUS event and a new exploration objective.
- Preserve the existing archive, repair stations, and mission progression.
