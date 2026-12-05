# Main-menu engineer assembly correction

## Finding

The main-menu scene instantiated `scenes/aurora7_engineer.tscn`, which imports the modular AURORA-7 GLB. The supplied editor screenshot showed the GLB's arm components visibly detached from the torso. The GLB has separate rigid mesh parts rather than a skinned mesh; the motion script applies pivot transforms but does not weld or skin those parts.

## Correction

The main menu now instantiates `scenes/engineer_character.tscn`, whose procedural model builds shoulder, upper-arm, and glove geometry in the same character-local coordinate space with intentional overlap. This is a focused menu-scene substitution; the GLB asset and its motion scene remain available and unchanged for later rig/asset work.

## Verification

- Source regression test: `python -m unittest discover -s tests -v`.
- Visual/runtime verification is still required in the Godot Android editor. Confirm the arms visually connect at both shoulders and wrists, then check camera framing and lighting.
- This change does not claim that the procedural character is a skinned or fully articulated rig.
