# AURORA-7 Engineer Character Rig

The original astronaut asset was a static, unrigged mesh. The first procedural replacement used a runtime Skeleton3D with BoneAttachment3D nodes, but the device report showed severe missing/disconnected body parts.

The current implementation replaces that attachment system with a deterministic Node3D hierarchy. Every body segment is a mesh child of its own joint pivot, so the hierarchy itself carries movement without runtime bone binding. The character contains a pelvis, spine, chest, neck, head, articulated shoulders/elbows/hands, and hips/knees/ankles. Runtime gait rotates the leg and arm pivots in opposition while the player moves; the idle pose has subtle breathing motion. The same character scene is used by the menu and gameplay.

## Device verification required

On Android Godot:
1. Pull the latest main.
2. Open the main menu and confirm the engineer is fully visible, upright, and connected.
3. Start the mission, switch to third-person view, and confirm the complete body is visible.
4. Move with the joystick and confirm legs alternate, arms counter-swing, and joints remain connected.
5. Stop moving and confirm the walk cycle blends back to idle breathing.
6. Switch to first-person and confirm the body hides while the first-person arms remain visible.

The code change has been committed, but it has not been run in the Godot Android editor. Do not treat the rig as runtime-verified until these device checks pass and the Debugger is clear.
