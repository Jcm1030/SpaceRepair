# Central Ship Layout Design

**Status: Approved**

## Goal
Convert the current linear Engineering-to-Crew-Quarters route into a connected ship layout with a central corridor and dedicated, walkable ship sections.

## Approved direction
- Use a central corridor with side branches.
- Move Crew Quarters into a port-side residential wing without removing its existing interior or evidence.
- Create separate Life Support, Engine, Medical, Communications, and Command rooms.
- Keep Engineering as the starting room and retain its electrical repair station.
- Move the Life Support pressure task out of Engineering and into the dedicated Life Support Room.
- Move Engine Control out of Engineering into the Engine Room.
- Doors are physical sliding bulkheads with accessible wall-mounted controls; room shells include collision and separate interiors.
- Use procedural Godot geometry and existing materials only. No paid assets, external downloads, new dependencies, or paid services.

## Layout
- Engineering connects into a central corridor.
- Port wing: Crew Quarters, Engine Room, Communications Room.
- Starboard wing: Life Support Room, Medical Bay.
- Command Deck terminates the corridor.
- All sections are separate PackedScenes and remain in the same world for seamless traversal.

## Scope boundaries
- This phase establishes the navigable architecture and dedicated room identities/equipment.
- It does not add new repair minigames, story progression locks, new enemies, or final game content.
- Existing Electrical and Life Support task mechanics remain intact.
- Engine, Medical, Communications, and Command repair tasks are future phases.

## Acceptance criteria
1. Central corridor extends from Engineering to Command Deck without a scene transition.
2. Crew Quarters is a side-wing room, retaining its original scene and evidence.
3. Life Support and Engine are distinct PackedScenes with their own room geometry and equipment.
4. Medical, Communications, and Command each have distinct PackedScenes.
5. Life Support pressure repair station exists only in Life Support Room.
6. Engineering retains Electrical station only.
7. Section doors and controls are interactable and wall-mounted.
8. Room entrances align with corridor openings and have walkable clearances.
9. No new external dependencies or paid assets.
