# AURORA-7 Engineer Character Rig

The previous Sketchfab astronaut asset is a static, unrigged mesh. It has no skeleton, skin weights, or animation clips, so it cannot provide a true skeletal walk cycle.

The character scene now builds an articulated AURORA-7 engineer from procedural suit meshes attached to a Godot `Skeleton3D`. The rig contains pelvis, spine, chest, neck, head, shoulder, elbow, hand, hip, knee, and ankle bones. Runtime gait rotates the leg and arm bones in opposition while the player moves; the idle pose has subtle breathing motion. The same rig is used by the menu and gameplay character scenes.

## Device verification required

On Android Godot:
1. Pull the latest `main`.
2. Open the main menu and confirm the engineer is upright and visible.
3. Start the mission, switch to third-person view, and move with the joystick.
4. Confirm the legs alternate, arms counter-swing, and the head/torso remain upright.
5. Stop moving and confirm the walk cycle blends back to idle breathing.

The project has not been run in the Godot Android editor as part of this change. Confirm the scene loads and inspect the Debugger before treating the rig as runtime-verified.
