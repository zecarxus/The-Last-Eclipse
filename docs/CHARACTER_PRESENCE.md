# Character Presence — Prototype Milestone

**Branch:** `prototype/character-presence`  
**Status:** Existing procedural humanoid is a temporary prototype and does not meet the owner's approved visual target. Rework approved 2026-12-07; see `docs/OWNER_DIRECTED_REWORK.md`.

## Purpose

Replace the forest slice's capsule-only visual with a readable humanoid placeholder and movement-driven presentation. This is a technical prototype, not a final character design and not a canonical appearance for any of the six protagonists.

## Included in source

- A separate `scripts/player_presentation.gd` component builds a lightweight humanoid from primitive meshes.
- The old capsule remains the player's collision shape; its visible mesh is hidden.
- The character turns smoothly toward its horizontal movement direction.
- Upper and lower body parts are represented separately enough to support a simple walk cycle.
- Arms and legs swing in opposition while moving.
- The torso has subtle idle breathing and movement response.
- Existing acceleration, deceleration, camera controls, touch controls, interactions and world physics remain in the player controller.

## Design constraints

- Do not treat this generic placeholder as the appearance of the organiser or any other named protagonist.
- Do not add weapons, faction insignia, personal history or other lore-bearing details without an approved character design.
- Keep the presentation separate from the collision body and camera so visual animation cannot change collision dimensions or camera orientation.
- Keep the rig inexpensive: primitive meshes, no imported textures, skeleton, animation tree or runtime asset dependency.
- Replace this placeholder with authored character art and animation only after the movement feel is accepted.

## Manual verification

1. Import the branch in Godot 4 and check for parser/resource errors.
2. Run the forest slice.
3. Confirm the visible capsule is replaced by a humanoid silhouette.
4. Walk forward, backward and sideways; confirm the character faces the direction of travel.
5. Confirm arms and legs swing in opposition and settle when movement stops.
6. Confirm the camera remains independently controlled and does not rotate with the character's facing direction.
7. Confirm the character's feet visually meet the floor and the original collision still blocks trees and structures.
8. Repeat with touch controls on Android.
9. Check frame pacing on the minimum target phone.

## Known limitations

- Procedural primitive geometry only; no production model, rig, skinning, IK, foot planting, jump, sprint or authored animation clips.
- Walk animation is a simple speed-scaled sine cycle and is not a full locomotion system.
- Character proportions and materials are temporary.
- No runtime, editor, export or physical-device test has been performed in this workflow.

## Next step

Validate this presentation in Godot before expanding it. If the silhouette and movement are acceptable, the next focused pass should add reliable idle / walk / run state transitions and terrain-aware foot contact, while keeping the six protagonists' individual appearances undecided.


## Owner correction — 2026-12-07: replace the robotic placeholder

The owner rejected the current primitive humanoid presentation as too robotic. Do not treat the existing procedural rig or its sine-wave arm/leg swing as an accepted character design. The player should read as a believable fantasy knight/adventurer with proper humanoid proportions, layered clothing/armour, boots, hands, a readable head and intentional silhouette.

### Required next character slice
- Create or source a properly licensed humanoid base model with a compatible rig; record provenance and licence for any external asset.
- Establish a clean animation state machine for idle, walk, run, start/stop, turning and later action states. Use authored clips or retargeted animations rather than mechanical procedural limb swinging.
- Add sensible foot contact/planting and responsive movement acceleration/deceleration.
- Keep the visual skeleton separate from collision and camera systems. Animation must not alter the gameplay collision capsule or cause the camera to follow bone rotations.
- Give the six protagonists distinct silhouettes/equipment as their individual designs are approved; do not invent canonical faces or biographies.

### Acceptance
- The model visibly reads as a knight/adventurer, not a robot or placeholder mannequin.
- Idle, walking, running, stopping and turning look deliberate and grounded.
- No obvious foot sliding/floating, limb clipping or camera coupling.
- Performance and readability are checked on the Samsung Galaxy A04s.

The existing source remains useful as a movement/collision scaffold until the authored character passes acceptance. A successful parser/CI run is not visual approval.
