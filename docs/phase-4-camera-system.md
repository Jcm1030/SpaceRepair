# Phase 4 — Camera System

## Included

- Third-person camera mounted on a `SpringArm3D`.
- Spring-arm collision against world geometry to reduce camera clipping.
- First-person / third-person toggle button.
- Player body mesh hidden in first-person mode and restored in third-person mode.
- Existing right-side touch-drag camera look remains the camera rotation input.
- Existing left-side virtual joystick remains the movement input.

## Android Godot test

1. Pull the `feature/phase-4-camera-system` branch into a separate test copy.
2. Open the project in Godot 4.7 and run the main scene.
3. Confirm the player starts in third-person view behind the character.
4. Drag on the right half of the screen; confirm the camera rotates.
5. Move with the left joystick; confirm movement follows the camera's horizontal facing direction.
6. Tap **POV: THIRD**; confirm the view switches to first-person and the player mesh disappears.
7. Tap **POV: FIRST**; confirm the view returns behind the player and the mesh reappears.
8. Walk close to the engineering-deck walls; confirm the camera arm shortens instead of passing through the wall.
9. Check the Godot debugger and output panel for script, scene, or physics errors.

## Notes

- The project remains landscape at 1280×720.
- Camera collision uses physics layer 1. Keep solid level geometry on that layer.
- This branch is an implementation candidate; it must be run in the Android Godot editor before merging into `main`.
