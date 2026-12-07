# Owner-Directed Rework — Character, Controls, Forest, NPCs and Edrath Entry

**Decision date:** 2026-12-07  
**Status:** Approved direction from the project owner; design and production specification. This document does not claim the features below are implemented.

This document supersedes earlier prototype choices wherever they conflict with the owner's latest direction. Existing scripts and assets are starting material, not a reason to preserve an unsatisfactory design.

## Priority order

### P0 — Preserve the now-working Android baseline
- The owner has confirmed that the grey-screen problem is fixed on the device.
- Keep the confirmed rendering fix intact. Do not casually revert camera, player-instantiation, terrain or render-safety changes while doing art work.
- Keep the Android build branch stable and run Godot validation plus Android export after meaningful source changes.
- Any later render-quality changes must be checked on the Samsung Galaxy A04s, not inferred from headless CI.

### P1 — Replace the robotic placeholder character and redesign mobile controls
**Character target**
- The player should read as a believable fantasy adventurer / knight, not a robot, capsule or stack of primitive shapes.
- Use a properly proportioned humanoid model with readable head, torso, shoulders, arms, hands, legs and boots; layered cloth/armour, belt, gloves and restrained equipment details.
- Create a production-ready rig and real locomotion clips or a well-structured animation state machine: idle, start/stop, walk, run, turn, strafe, and any later combat/action states.
- Movement should have weight and acceleration without sluggish input. Add foot contact/foot planting and sensible turning; avoid the current mechanical limb swing.
- Keep the visual rig separate from gameplay collision and camera logic. The model must not change collision dimensions or cause camera rotation to follow animation bones.
- The six protagonists need distinct silhouettes and equipment over time. Do not invent their final identities, faces, or personal histories without the owner's direction.

**Mobile controls target**
- Replace the current twin-stick proof-of-concept presentation with a landscape, controller-inspired touch HUD comparable in visual logic to an Xbox pad / cloud-gaming overlay.
- Baseline layout: left movement stick; right-side camera-look region; prominent A/B/X/Y face-button cluster; shoulder/trigger-style controls only where a real gameplay action needs them; pause/settings kept clear of action zones.
- Suggested initial mapping: A = context action/interact, B = back/cancel, X = inventory/crew pack, Y = journal/field notes. Keep mapping configurable and revise when the gameplay loop is defined.
- Buttons need generous touch targets, clear pressed/disabled states, safe spacing from screen edges and aspect-ratio adaptation. Never require simultaneous multi-finger gymnastics for ordinary movement.
- Camera look must remain independent from character facing. Touching a button must not accidentally rotate the camera.
- Support physical gamepads where Godot and the target Android device permit it; touch controls remain first-class and must not depend on a controller.
- Include sensitivity, HUD scale/opacity and left/right-handed layout options as later accessibility settings.

**Acceptance**
- Character visibly looks like a knight/adventurer in a real 3D scene.
- Idle, walk, run, stop and turn look intentional and non-robotic.
- Feet meet terrain; no obvious sliding, floating, limb clipping or animation-driven collision changes.
- A/B/X/Y and sticks are comfortable on the target phone in landscape; no overlapping hit regions.
- Movement, camera look and interaction can be used together without input stealing.

### P2 — Forest scale and authored environment art
- Expand the forest into a substantial explorable region, not a small clearing with a thin tree border.
- Increase tree count and ecological variety: different heights, trunk thicknesses, canopy silhouettes, age, species clusters, saplings, dead trees, fallen trunks and clearings. Avoid obvious repeated rows or identical lollipop silhouettes.
- Build meaningful forest layers: canopy, understory, ferns/shrubs, roots, rocks, moss, ground cover, fallen leaves, streams, banks, old paths, ruins and distant silhouettes.
- Preserve readable routes and landmarks. Density must not hide objectives, trap the player unfairly or make navigation indistinguishable.
- Build distinctive authored landmarks and structures rather than relying on primitive boxes. Use Blender for modular architecture, props, natural assets and set dressing; export reusable GLB assets into Godot.
- Art direction: deep cobalt moonlight, cool blue-grey atmosphere, old enormous trees, moss-covered gothic stone, luminous water/lantern accents, restrained warm light, and a beautiful but unsettling sense of scale.
- The forest must feel like a place with geography and history, not a procedural prop field.

**Blender workflow**
1. Block the asset at player scale in Blender.
2. Establish clean origins, sensible scale, modular dimensions, UVs and material slots.
3. Use efficient topology and shared materials; create LODs or simplified variants for distant assets where justified.
4. Export GLB; import into Godot and verify scale, normals, material response, collision and visibility.
5. Replace greybox assets in controlled groups, keeping fallback geometry until device acceptance.
6. Profile draw calls, triangles, texture memory, loading time, frame pacing and heat on the A04s.
7. Record each external asset's source, creator, licence, attribution and modifications before committing it.

Use original Blender-made assets first where practical. Free internet models may be used only when their licence clearly permits the intended game use and redistribution; record attribution and licence terms. Prefer CC0 or explicitly game-compatible permissive licences. Do not assume that a model being downloadable or labelled "free" makes it safe to ship.

### P3 — Six-person reunion and portable camp
- Remove the pre-placed barbecue/grill as a permanent forest prop and remove any automatic assumption that the party starts beside a ready-made cookout.
- The six characters first reunite wherever the final separated member is found.
- Only after all six are physically together should the group deploy and assemble its portable camp/barbecue kit at that reunion location.
- The camp location should therefore be determined by the actual reunion point, not a fixed prebuilt camp site.
- The kit should feel carried and assembled by the crew: unpacking, placing the grill/fire setup, bedrolls and supplies can be a short cooperative interaction or skippable sequence.
- The camp is a social pause and practical safe point, not an unexplained pre-existing attraction.
- Keep the story's forest clues and exploration route independent from the camp placement. The camp must not block a landmark, path or clue.
- The six distinct loadouts and communicator idea can remain, but their presentation should fit the new character models and not force the barbecue to exist before reunion.

**Acceptance**
- No barbecue/grill is visible or interactable before all six have reunited.
- The reunion trigger records the actual shared location.
- The portable kit appears only after the reunion condition is satisfied and can be placed at that location.
- Camp placement does not break navigation, clue access or collision.

### P4 — NPC quality and social credibility
- Edrath's guards and military personnel should read as trained fantasy knights / soldiers with coherent armour, shields, weapons as appropriate to the game's content, heraldic variation and faction distinction.
- Civilian, scholar, merchant, official and faction NPCs should have varied clothing, body shapes, posture and silhouettes.
- Some NPCs may be hooded, helmeted, masked or obscured when the scene calls for it; others should have actual readable faces. Do not make every NPC faceless or give every NPC the same generic face.
- Use licensed free face/head assets or create original heads. Check licence, attribution, rig compatibility, topology, texture size and performance before adoption.
- Add believable idle and work behaviours: look-at, conversation pairs, walking routes, guard watch patterns, gestures and reactions to the player. Do not make every NPC stand facing the party.
- NPC behaviour should reflect context, alertness, faction, trust and local routine. Avoid an entire city behaving like a welcoming tour group.

### P5 — Edrath must be earned through covert entry
- The northern gate is not an automatic welcoming entrance.
- The first approach should communicate suspicion, restricted access and the fact that the six are outsiders with an unusual route and story.
- The party must complete a quest chain or investigation that creates a credible covert way into Edrath.
- The entry route should reward observation, preparation, local knowledge and social problem-solving. It should not be solved by simply walking up to a guard and receiving permission.
- Keep the exact quest, route and NPC cast open for later owner story input. Candidate mechanisms may include earning a local contact's trust, recovering a needed item/document, learning a service route or using a neglected access point; these are possibilities, not locked canon.
- Build consequences: who helped the group, what evidence they carry, whether guards become suspicious, and which faction learns of their arrival can affect later dialogue and access.
- Edrath can still be a functioning inhabited kingdom after entry; its residents should not all be hostile. The tension belongs at the border and in the party's uncertain status, not in making the entire city hostile.

**Acceptance**
- The party cannot enter through the main gate on first arrival without satisfying a meaningful progression condition.
- The covert entry route is discoverable through clues/NPCs and supports more than one sensible player approach where practical.
- Guards react according to evidence, behaviour and quest state; they do not greet the group as honoured guests by default.

## Production and collaboration rules
- Do not attempt all five priorities in one giant code patch. Work in vertical slices: character/control prototype, then forest asset set, then reunion/camp flow, then NPC pass, then covert-entry quest.
- Claude may supply source files or a patch. Review the branch, diff, Godot compatibility, ownership boundaries and tests before integrating. Do not blindly overwrite newer files with older copies.
- Keep Claude's drop/working branch separate until reviewed. Integrate accepted changes into `build/android-debug-apk` in small commits; do not merge to `main` without the owner's explicit approval.
- A source file or CI pass does not equal visual acceptance. Use editor/device screenshots and target-phone tests for art, controls, scale and performance.
- Keep this document and the Master Handoff current after every accepted design or implementation change.
