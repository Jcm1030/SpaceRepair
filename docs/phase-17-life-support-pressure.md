# Phase 17 — Life Support Pressure Regulation

## Delivered
- Added a second task type to the shared repair UI: ordered valve control.
- Life Support requires four valve operations in sequence: bypass CLOSED, oxygen intake OPEN, pressure regulator HALF, distribution OPEN. Each valve begins in a mismatched position so the player must rotate it.
- Wrong settings can be adjusted and retried without losing prior correct steps.
- Progress persists when the panel is closed and reopened during the current scene session.
- Completion marks Life Support restored, changes its station glow to green, and refreshes HUD feedback.
- Electrical wire matching remains supported.

## Validation
- Five focused Python source-contract tests were added. They were not executed in this environment; the source integration was inspected and checked against the committed files.
- Godot parsing and Android runtime testing remain pending because no Godot CLI is installed in the Debian PRoot environment.

## Next
Convert Engine Control into a hands-on component-alignment or calibration task, then continue spreading distinct repair mechanics into the other ship sections.
