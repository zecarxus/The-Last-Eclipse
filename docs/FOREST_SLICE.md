# Forest Exploration Slice — Prototype 01

**Branch:** `main` (current integrated project branch)  
**Status:** Source prototype implemented; headless Godot import and brief main-scene smoke test pass in GitHub Actions. Editor visual review and Android device tests remain pending.

## Included

- Compact forest clearing assembled from primitive geometry.
- A reunion camp at the clearing: the campfire, bedrolls, supply bundles and lantern are present from the start, while five companion placeholders remain hidden until the player finds them at separate forest discovery points. Each discovery reveals one companion at camp. The companions use the existing procedural humanoid rig with subtle idle breathing; this is a lightweight discovery/reveal prototype, not companion pathfinding, dialogue or final character design. The optional campfire reflection changes once the full crew has returned.
- Watchtower landmark for orientation.
- Third-person player with the original capsule collision and camera follow, plus a separate procedural humanoid presentation rig. See `docs/CHARACTER_PRESENCE.md`.
- Desktop movement (WASD / arrow keys) and right-mouse camera look.
- Android/iOS touch controls: visible left movement stick and right camera-look stick; the right half also accepts relative swipe-look away from the visible stick and HUD buttons. Both camera methods drive yaw/pitch.
- Virtual ABXY diamond maps existing actions: A = inspect, B = switch view, X = crew pack, Y = field notes. The four face buttons use muted circular styling; pause remains at the upper-right.
- Two inspectable story clues, plus a basic HUD and INSPECT button.
- Inspected clues visibly change their floating marker from a question mark to a green check.
- Collision on generated tree trunks.
- Deterministic, flattened stone ground accents rendered through one MultiMesh instance, with clear zones around the spawn area, approach and clue locations.
- Subtle, individually phased wind sway on tree trunks and crowns, plus a light camera step-bob while walking to make movement feel less static.
- First-pass atmosphere experiment: moonlit cobalt / blue-grey night palette, low-density distance fog, a single restrained warm waylight near the watchtower approach, and a small set of softly emissive drifting motes. The palette is a provisional response to the supplied visual-reference clip; see `docs/VISUAL_DIRECTION.md`.
- Atmosphere animation caches the static wind-sway and mote node groups after scene construction instead of querying the SceneTree every frame; environmental motion pauses with the game.
- A lightweight procedural humanoid placeholder that turns toward movement, swings arms and legs in opposition, and has subtle idle breathing. The visible capsule is hidden; its collision shape remains unchanged.
- The abandoned caravan's loose cargo crates use rigid-body physics and can be nudged by the moving player; damping helps them settle instead of sliding forever.
- A reusable `interactable.gd` component for world objects, with an interaction result and inspected state.
- A gated objective sequence: inspect both traces, unlock the Old Watchtower map case, then reveal the sealed stairwell.
- A compact underground stone chamber entered by inspecting the stairwell, with collision walls/floor, a soft overhead light, a lighthouse-symbol monument, six visible stone impressions arranged around it, a gated prophecy inscription and a return interaction.
- The return interaction begins locked; inspecting the monument unlocks it and updates the objective, then returning brings the player back to the forest surface.
- Returning from the chamber unlocks a broken merchant caravan on the trail; inspecting its route ledger reveals an uncharted village marked with six notches.
- Mouse capture releases when the right mouse button is released or Escape is pressed.
- A mobile-friendly pause overlay is available from the top-right pause button or Escape, with resume, restart and a locally persisted camera-sensitivity slider.
- Touch capture excludes the ABXY button diamond and upper-right pause control. Stick radius scales to the viewport; the evidence Y button remains hidden until the first discovery.

## Verification guide

Use `docs/FOREST_TESTING_CHECKLIST.md` to record editor, desktop, Android and performance results. The project is configured for landscape orientation because the current exploration camera and touch layout are designed around a wide play area.

## Run instructions

1. Open this branch's repository folder in Godot 4.
2. Let the editor finish importing the project.
3. Run the project with F5.
4. Desktop: WASD / arrow keys to move, hold right mouse and drag to look, press E near a clue.
5. Touchscreen: use the fixed left stick to move; use the right stick or drag on an unobstructed area of the right half to look. Use A to inspect, B to switch view, X to open the crew pack and Y to open field notes; pause remains at the upper-right.
6. Pause menu: adjust camera sensitivity, resume, or restart the forest slice. Camera sensitivity is saved locally on the device and restored on the next launch; campaign progress is not saved.

## Acceptance checks

- [x] Headless project import and script parse pass in the automated Godot 4.4.1 workflow; confirm again in the editor before visual acceptance.
- [ ] Reunion camp reads clearly as a temporary resting place; bedrolls, supply bundles and lantern are visible without obstructing the player spawn or navigation.
- [ ] Companions remain hidden at the camp until their discovery points are inspected.
- [ ] Campfire glow remains restrained and does not wash out nearby materials.
- [ ] Fog creates distance and mood without obscuring the path, landmarks or clues.
- [ ] Moonlit cobalt palette remains readable on the target phone without crushing shadows or washing out materials.
- [ ] Warm waylight feels like a subtle comfort point rather than a bright beacon.
- [ ] Ambient motes remain subtle, do not resemble objective markers and do not distract from clues.
- [x] Main scene launches briefly in the automated headless smoke test; visual presentation still requires editor/device review.
- [ ] Player remains grounded and collides with the floor and watchtower.
- [ ] Procedural humanoid appears in place of the visible capsule.
- [ ] Character faces its direction of travel without rotating the camera.
- [ ] Arms and legs swing naturally while moving and settle when stopping.
- [ ] Character feet visually meet the ground without obvious penetration or floating.
- [ ] Keyboard movement and camera look work.
- [ ] Fixed left movement stick and right camera stick work together on Android.
- [ ] Right-side swipe-look rotates the camera using finger displacement and does not steal A/B/X/Y or pause taps.
- [ ] INSPECT button and E key display clue text when close to either clue.
- [ ] Tree trunks block player movement.
- [ ] Interactable component returns its description and marks the object inspected.
- [ ] Inspecting both clues unlocks the watchtower map interaction.
- [ ] The watchtower cannot be inspected before both clues are found.
- [ ] Inspecting the map case unlocks the stairwell.
- [ ] Inspecting the stairwell moves the player into the underground chamber.
- [ ] The chamber floor and walls contain the player; the player can inspect the lighthouse monument.
- [ ] The return interaction brings the player back to the forest.
- [ ] Frame pacing is acceptable on the minimum target Android device.

## Known limitations

- Character is still a procedural placeholder: no production model, skeleton, IK, foot planting, authored animation clips, authored foliage or sound. The five camp companions reuse the same neutral rig with only small gear/scale differences; the six protagonists do not yet have individual visual designs, dialogue, reunion triggers or companion AI.
- Trees are simple primitive meshes generated at startup; trunk collision is approximate and foliage has no collision. Small decorative ground stones are non-colliding and batched in one MultiMesh. Canopy silhouettes now vary through per-tree scale, rotation, height and restrained colour variation without adding extra canopy draw calls.
- Atmospheric fog, cobalt night palette, warm waylight and drifting motes are first-pass placeholders; visual balance and mobile performance are unverified.
- No jump, sprint, inventory, persistent quest/save system, shared clue state, chat or voice. A separate initial ENet lobby and remote-player proxy foundation now exists elsewhere in the project, but it has not been runtime-tested and is not integrated into forest interactions or campaign progression.
- Touch layout is still a proof of concept and needs aspect-ratio/device testing.
- The code has passed a headless Godot 4.4.1 import/script-parse step and a brief main-scene launch in CI. It has not yet been visually reviewed in the editor or tested on Android.

## Next milestone

The active project priority is the world atlas and Chapter One geography. Use `docs/WORLD_ATLAS.md` and `docs/CHAPTER_ONE_BLOCKOUT.md` to build and review the forest greybox and northern approach before adding more multiplayer features or detailed authored assets. After the map blockout is stable, return to editor/device validation of character presentation, touch controls, collision and the surface-to-chamber transition. No Android device test has yet been completed.



## Separated crew discovery

The five companions now begin hidden at the camp. Five marked search points are placed through the forest; inspecting each point reveals one companion at camp and updates the status counter. This is a lightweight discovery/reveal prototype, not companion pathfinding, dialogue, or a cinematic reunion. All five can be found in one exploration session. The campfire reflection remains optional and does not advance the main clue chain.

## 2026-12-06 — Reunion barbecue, inventories and communicators

Source additions now include:
- A barbecue grill prop staged beside the reunion campfire.
- A barbecue interaction that unlocks only after all five separated companions return.
- A short, skippable seven-line reunion dialogue scene with all six narrative roles.
- Six character-specific starting loadouts, each with four role-flavoured items and a Whisper-link communicator.
- A read-only inventory roster panel accessible through the PACK HUD button or the I key.
- A visible communicator prop on the player and all companion placeholder models.

The barbecue and inventory viewer are prototype interactions. The barbecue does not yet play a full authored dialogue scene; inventory items cannot yet be picked up, consumed, transferred, saved or used. The communicator does not yet transmit voice. Visual inspection and Android performance checks remain pending.


## 2026-12-06 — Field evidence journal

- Added a NOTES button (also keyboard J) that appears after the first evidence record.
- Inspecting the underground chamber inscription records Plate 01 — The Sixfold Inscription, an authored entry attributed to the Researcher's plate camera.
- This proves the first evidence interaction loop: inspect clue → record evidence → review in journal.
- It is not a real photo capture, and the journal currently resets when the scene/session is restarted. Persistence and multiplayer synchronisation remain future work.


## 2026-12-06 — Forest-to-northern-approach connection

The northern approach is no longer only a standalone preview. The main forest scene now instantiates the same region scene as an embedded world extension:
- The forest terrain ends at its existing southern boundary (Z +45).
- The approach region is offset to Z +100; its southbound roadhead begins near world Z +42, aligned with the forest's final trail.
- In embedded mode the approach terrain starts at local Z -54 (world Z +46), avoiding a large overlap with the forest ground.
- The embedded region reuses the forest's existing world environment and camera; its standalone preview still creates its own environment and preview camera.
- The route continues past roadside building placeholders and a patrol shelter toward the distant Edrath gate silhouette.

This is a continuous greybox in the main scene, not a finished region transition system. The party is not transferred between scenes, and no gate interaction, NPC behaviour, interiors, streaming or save-state handoff exists yet. Terrain seam, collision continuity and visual readability still require a manual editor/device run.


## Owner correction — 2026-12-07: reunion camp must be portable

The earlier prototype section describing a pre-staged barbecue grill beside a fixed reunion camp is superseded. The owner does not want the barbecue waiting in the forest before the six meet.

Required flow:
1. The six crew members land separately and search/reunite through the forest.
2. The reunion completes only when all six are physically present together.
3. Record the actual reunion position as the camp-placement anchor.
4. Only then may the group unpack and assemble its portable camp/barbecue kit at that location.
5. The camp remains a social/rest point and must not block clues, paths or landmarks.

Remove or disable the existing pre-placed grill and any barbecue interaction that can be reached before the full reunion. The six loadouts and communicator concept may remain, subject to later art and gameplay review. This is an approved design change; source implementation is still pending.

## Owner correction — 2026-12-07: forest scale and visual quality

The existing procedural forest is a small prototype, not the intended finished region. Expand it substantially with more varied trees and layered natural detail, and replace important primitive structures with Blender-authored assets. Preserve clear paths, sightlines and clue readability while increasing density. See docs/OWNER_DIRECTED_REWORK.md and docs/VISUAL_DIRECTION.md for production and mobile acceptance requirements.


## 2026-12-07 — Outer woodland expansion (implementation branch)

The first forest-scale expansion is implemented on branch `world/forest-expansion-2026-12-07`:
- Forest terrain footprint increased from 90 × 90 to 136 × 136 units; terrain grid increased from 40 × 40 to 64 × 64 cells.
- Added low-amplitude layered terrain undulation while retaining the camp bowl, watchtower ridge and western drainage hollow.
- Added 164 outer-woodland trees using MultiMesh batches for trunks and two canopy families; tree trunks retain static collision.
- Added batched moss/ground cover, fern-like understory and rock scatter with route clearance, plus two distant non-story waystones.
- Extended the southbound forest trail to Z +65 and shifted the embedded northern-approach terrain start to Z +69, preserving a narrow transition seam without overlapping the two terrain collision surfaces.

This is still procedural greybox work. It has not yet passed Godot CI, Android export, editor visual review or Samsung Galaxy A04s performance testing. The inner forest's original 42 trees remain separate from the 164-tree outer extension. No Blender-generated assets are claimed.
