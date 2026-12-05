# AURORA-7 Scanner — Design

## Goal
Add a lightweight handheld scanner that supports engineering diagnostics and environmental investigation without replacing the existing interaction system.

## Player experience
- A compact SCAN control is available on the mobile HUD after the repair toolkit is collected.
- Scanning performs a short pulse in the camera's viewing direction.
- A directly targeted interactable can report its name, system condition, repair progress, and repair requirement.
- Nearby authored scan clues and optional objectives are revealed only when they are inside the scan radius and visible to the player.
- A discovered clue remains recorded between visits and game sessions in a small user:// configuration file.
- An INVESTIGATION LOG control opens a compact, pausing list of discovered entries. It does not replace the existing engineering terminal archive.

## Detection rules
- Existing repair stations are diagnostic targets; use their current interaction metadata and repair_progress rather than duplicating state.
- New clue/objective nodes opt in through the scan_clue group and metadata: scan_id, scan_title, scan_description, scan_category, and scan_hidden.
- Scan candidates must be within 10 metres, inside a forward-facing 45-degree half-angle, and have an unobstructed line of sight.
- Hidden clues are not highlighted before discovery. A successful scan records their stable scan_id and makes their clue entry available in the investigation log.
- Scanning does not auto-complete objectives, open terminals, repair systems, or reveal clues through walls.
- Duplicate discoveries do not create duplicate log entries.

## UI and controls
- SCAN button sits with the existing top-right POV control and is disabled until the Repair Toolkit is collected.
- A short-lived result panel displays the strongest relevant result (targeted diagnostic first, then newly discovered clue, then already-known clue).
- INVESTIGATION LOG opens a compact overlay with discovered entries and category labels.
- Controls remain usable on the 1280x720 landscape mobile layout and do not cover the existing interaction button or objective HUD.

## Persistence and compatibility
- Store discovered scan IDs and their authored display fields in user://aurora7_investigation.cfg using ConfigFile.
- Missing, unreadable, or older save data must safely produce an empty log.
- No new plugins, dependencies, paid assets, audio generation, or heavyweight environment assets.
- Preserve the current interactable groups, repair flow, terminal archive, and first-/third-person camera behavior.
- The scanner is HUD-driven; it does not require a new animated 3D weapon model in this phase.

## First playable content
- Add one optional, hidden signal trace in the engineering deck with authored metadata and a stable ID.
- Give the existing three repair stations diagnostic data via their current repair metadata.
- Keep the clue's placement discoverable by exploration rather than making it visible in the HUD before scanning.

## Acceptance checks
- Scanner remains unavailable before toolkit pickup and becomes available after pickup.
- Aiming at a repair station and scanning reports its condition and repair progress.
- A valid nearby clue is revealed once, added to the log, and remains there after restarting the scene/game.
- Clues outside radius, outside the forward cone, or behind an occluding wall are not revealed.
- Repeated scans do not duplicate log entries.
- Normal interact/repair, terminal, pause, and POV switching still work.
- Android landscape HUD remains readable and tappable.
- Godot runtime verification is performed in the Android editor; source-level checks alone are not represented as runtime success.
