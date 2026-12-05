# Crew Quarters — Design

Date: 2026-12-05
Status: Draft — awaiting approval

## Intent

Extend the AURORA-7 beyond the Phase 14 maintenance corridor into an abandoned, disturbed Crew Quarters. The space should make the missing crew feel like people who lived aboard the ship, and provide environmental evidence that something interrupted their routines. The player should be able to walk there continuously from the Engineering Deck.

## Goals

- Preserve the Engineering Deck, maintenance corridor, player spawn, existing repair stations, toolkit, engineering terminal, scanner, and mobile controls.
- Connect the Crew Quarters directly beyond the existing far maintenance-corridor bulkhead without a loading screen.
- Give the area a believable residential layout: a shared common room and a small number of sleeping cabins.
- Convey abandonment through restrained environmental storytelling: scattered personal belongings, an overturned chair, open storage, damaged fixtures, emergency lighting, and signs of an interrupted routine.
- Add a damaged security/crew terminal with a recoverable record that advances the missing-crew mystery.
- Add at least one hidden scanner clue with a stable unique ID and useful evidence text.
- Keep the restricted section visible as a future destination, but inaccessible in this phase.
- Use Godot built-in geometry, existing material helpers where appropriate, and procedural scene construction; no new dependencies, paid assets, or external asset downloads.

## Non-goals

- No enemies, combat, jump scares, or scripted monster encounters.
- No full crew character models, voice acting, or new paid audio.
- No Medical Bay, Communications Room, or Command Deck in this phase.
- No new inventory/keycard system or complex power-routing puzzle.
- No changes to the first-person camera, arms, movement, or unrelated HUD systems.

## Approaches considered

1. **Dedicated connected Crew Quarters scene (recommended):** create a separate `scenes/crew_quarters.tscn` with its own procedural builder script and instance it at the corridor endpoint. This keeps the residential area maintainable and allows future rooms to follow the same pattern.
2. **Add all quarters geometry to `engineering_deck.gd`:** quickest initial setup, but makes the already large Engineering Deck builder increasingly difficult to maintain.
3. **Create a general modular ship-room framework:** most reusable in the long term, but too broad for one area and adds architecture before the project needs it.

Selected recommendation: approach 1, because the current Engineering Deck already owns corridor construction and the next ship spaces should be isolated without introducing a general framework prematurely.

## Layout and behavior

- Continue from the existing far bulkhead at the positive-Z end of the maintenance corridor. Align the Crew Quarters entrance with the corridor centerline and floor height so the player can walk through without a step or gap.
- Retain the physical bulkhead and its frame. In this phase, replace the permanent access-denied behavior with a simple interactable door control so the player can open the bulkhead and enter; do not introduce keycards or a power puzzle.
- Build a compact residential section with a central common room, sleeping cabins along the sides, and a visible restricted/crew-private section at the far end.
- Make the room read as abandoned rather than destroyed: unevenly placed personal effects, one or two overturned/moved objects, open lockers, a dropped datapad/medical kit, and selective damage. Avoid clutter that blocks navigation or looks randomly scattered.
- Use subdued, low-intensity emergency lighting with a few flickering or failed fixtures if this can be done robustly with built-in nodes. Keep walkable routes and interactable objects legible on a mobile display.
- Place an interactable crew/security terminal in the common room. It should display one short recovered log entry about the crew reacting to the ship's signal and being ordered to remain in quarters / stay clear of a restricted area. The wording must not reveal the full mystery prematurely.
- Add one hidden scanner clue tied to the same event, using the existing scanner group/metadata conventions and a unique ID such as `crew_quarters_disturbance_01`.
- The restricted section remains sealed and reports that access is unavailable in this phase.
- Use collision for all room boundaries and large props that could obstruct the player. Small decorative props may be visual-only.
- Keep the scene self-contained. The parent Engineering Deck remains responsible for placing the scene and connecting the corridor door; the Crew Quarters script owns its internal geometry, props, lighting, terminal, and scanner clue.

## Constraints and implementation calls

- Target Godot 4.7 and the current Android landscape/mobile renderer.
- Use GDScript and built-in 3D nodes/materials only.
- Reuse existing interaction metadata conventions in `player_controller.gd` where practical; extend interaction handling only for the new door/crew terminal behavior.
- Reuse the existing scanner API and persistence behavior; do not change scanner storage format.
- Keep geometry lightweight and avoid excessive dynamic lights/shadows for mobile performance.
- No runtime verification can be performed in the current Debian environment because a Godot CLI is unavailable. Static checks can be done here; the user must test the scene in the Godot Android editor before runtime behavior is considered verified.

## Acceptance criteria

1. The player can walk from the Engineering Deck through the maintenance corridor and into the Crew Quarters without a loading screen, collision gap, or floor step.
2. The far corridor bulkhead opens through the existing interaction UI and remains physically solid when closed.
3. The Crew Quarters has a recognizable common room and sleeping cabins, with an abandoned/disturbed atmosphere and a clear navigable path.
4. The crew/security terminal can be interacted with and presents a concise recovered log.
5. The scanner can discover and persist the new hidden clue without duplicating existing discoveries.
6. The restricted section is visibly present but inaccessible.
7. Existing Engineering Deck interactions and scanner discoveries remain intact.
8. No new dependencies, paid assets, or unrelated systems are introduced.
9. Static review is documented separately from Android runtime verification.