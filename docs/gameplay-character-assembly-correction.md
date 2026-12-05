# Gameplay engineer assembly correction

## Confirmed cause

The live mission loads `scenes/player.tscn`, and that scene still instanced `scenes/aurora7_engineer.tscn`. The previous correction changed only `scenes/main_menu.tscn`, so it could not affect the in-game third-person character shown in the follow-up screenshot.

## Change

`scenes/player.tscn` now instances `scenes/engineer_character.tscn`, matching the main menu. The procedural character builds the shoulder, upper-arm, and glove parts with overlapping geometry around the shoulder and wrist joints. The existing player controller, collision body, camera rig, first-person arms, and POV visibility behavior are retained.

The modular GLB and its motion script are left in the repository, but are no longer the active player model. The procedural character is currently a static assembled model; this change does not add a skeletal animation rig.

## Verification

Run `python -m unittest discover -s tests -v` for source regression checks. Then verify in Godot Android editor in both third-person and first-person modes. Runtime visual verification is not performed by the source tests.
