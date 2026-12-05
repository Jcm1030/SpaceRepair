# Phase 18 — Central Ship Layout

**Status:** Implemented in source; Godot runtime validation pending.

## Delivered
- Extended the central corridor from Engineering toward Command.
- Added five dedicated ship sections: Life Support, Engine Room, Medical Bay, Communications Room, and Command Deck.
- Moved Crew Quarters into a port-side wing while retaining the original Crew Quarters scene.
- Added room-specific equipment and separate collision-backed room shells.
- Added physical sliding bulkheads and adjacent interaction controls for each branch.
- Moved the Life Support pressure repair task to the dedicated Life Support room.
- Removed Life Support and Engine Control consoles from Engineering; Electrical remains there.
- Used built-in geometry only; no paid assets, external downloads, or dependencies.

## Validation
- Source-contract tests added in `tests/test_phase18_ship_layout.py`.
- Godot 4.7 GDScript parsing and Android runtime testing have not been performed because the Debian PRoot environment does not have a Godot executable.
- Android editor validation is required for corridor navigation, room doorway alignment, bulkhead collision, and touch interaction.
