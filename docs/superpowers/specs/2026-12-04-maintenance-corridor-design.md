# Maintenance Corridor and Bulkhead Connection — Design

Date: 2026-12-04
Status: Awaiting approval

## Intent
Extend the existing Engineering Deck into a connected, walkable section of the AURORA-7. The player should be able to leave the engineering room through its existing forward bulkhead opening and enter a believable maintenance corridor, establishing the physical route for future ship rooms.

## Goals
- Preserve the existing Engineering Deck, repair stations, toolkit cabinet, terminal, scanner clue, player spawn, and HUD behavior.
- Extend the environment seamlessly from the existing opening at the positive-Z end of the deck; no scene transition or loading screen.
- Build a corridor with walkable floor collision, enclosing walls and ceiling, industrial lighting, floor guidance, and maintenance details.
- Add a sliding entrance bulkhead that is open at mission start so the player can proceed naturally, with an interactable control to operate it.
- Add a second, closed bulkhead at the far end. It visibly communicates that another ship section exists beyond it, but remains inaccessible in this phase.
- Integrate doors with the existing player interaction raycast and mobile INTERACT button.
- Keep the implementation procedural and compatible with the current Godot 4.7 project, without adding dependencies or paid assets.

## Non-goals
- Building Crew Quarters, Medical Bay, Communications, or Command Deck in this phase.
- Adding keycards, power-routing puzzles, new mission objectives, or a new inventory system.
- Reworking the player controller, camera, first-person arms, scanner, or existing engineering stations beyond the minimum door-interaction integration.
- Adding scene streaming, portals, loading screens, or external 3D assets.

## Approaches considered
1. **Seamless corridor extension (selected):** add corridor geometry directly to the existing procedural Engineering Deck scene. This keeps traversal continuous and minimizes architecture changes.
2. Separate corridor scene: cleaner scene isolation, but requires transition/streaming logic and introduces unnecessary complexity for this first connection.
3. Reusable modular ship builder: more extensible later, but too broad for the first corridor and increases implementation risk.

## Proposed layout and behavior
- Treat the current Engineering Deck doorway at approximately Z=5.9 as the corridor entrance.
- Extend the corridor forward along positive Z, centered on the doorway, with enough width and headroom for the existing player capsule and first-person camera.
- Keep the entrance bulkhead fully retracted at startup; its nearby wall control can open/close it using the existing interaction prompt.
- Place a second bulkhead across the corridor at its far end. It remains closed and locked, with a clear access-denied interaction message indicating that the next section is not yet accessible.
- Use physical collision for corridor boundaries and door panels so the player cannot walk through walls or the locked far door.
- Keep geometry/material creation inside the existing procedural deck script unless a small dedicated door script is clearly safer and easier to maintain.

## Constraints and verification
- Preserve current scene paths and main-scene flow.
- Use existing materials and built-in Godot nodes only.
- Inspect all raycast/interaction assumptions before implementation; door controls must be reachable from the player's current interaction distance.
- Static review can be performed against the repository, but no Godot CLI is available in the current Debian environment. Runtime verification must therefore be completed in the user's Godot Android editor; no runtime success will be claimed before that test.

## Acceptance criteria
1. The player can walk from the Engineering Deck through the existing opening into the corridor without a scene transition.
2. Corridor floor, walls, and ceiling contain appropriate collision and do not block the route.
3. The entrance bulkhead starts open and can be opened/closed from its control using the existing INTERACT button.
4. The far bulkhead is visible, solid, and reports that access is restricted when interacted with.
5. Existing engineering stations, toolkit collection, terminal, scanner, and player controls remain intact.
6. No new dependencies or paid assets are introduced.
