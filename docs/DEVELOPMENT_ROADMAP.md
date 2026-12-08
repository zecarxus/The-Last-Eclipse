# The Last Eclipse — Development Roadmap

This roadmap is deliberately staged. Dates are not promised until the team knows its available hardware, time and build workflow.

## Stage 0 — Project foundation

**Goal:** Make the repository understandable and reproducible.

- [x] Create initial Godot 4 project scaffold.
- [x] Record engine and language direction.
- [x] Record game concept and initial multiplayer goals.
- [x] Add design, story and technical documentation.
- [x] Automated headless Godot 4.4.1 import, script parse and brief main-scene smoke test pass in GitHub Actions; manual editor review remains pending.
- [ ] Establish a repeatable Android export process (requirements and blockers tracked in `docs/ANDROID_EXPORT.md`).
- [x] Add a repeatable forest-slice manual verification checklist (`docs/FOREST_TESTING_CHECKLIST.md`).
- [ ] Record minimum target device specifications.

**Exit criteria:** The project opens in the chosen Godot version and a reproducible build can be produced.

## Stage 1A — World and narrative foundations

**Goal:** Establish the connected world structure and campaign mystery before expanding into additional regions. The current active priority is the world atlas; further multiplayer feature expansion is paused until the map milestone is complete.

- [x] Add a working world atlas draft (`docs/WORLD_ATLAS.md`).
- [x] Add a main-story framework proposal (`docs/MAIN_STORY_FRAMEWORK.md`).
- [x] Define a provisional north-up spatial layout, relative region anchors, landform/water logic, region adjacency and travel graph (`docs/WORLD_ATLAS.md`; not locked canon).
- [x] Define Chapter One's forest-to-northern-gate route and authored-region boundaries at planning level.
- [x] Audit the current procedural forest's source coordinates and record the surface landmark/search layout plus the underground-chamber teleport shortcut in the atlas.
- [ ] Review and lock the neighbouring kingdom, Edrath's geography and capital layout with the project owner.
- [x] Translate the existing forest prototype anchors into a player-scale Chapter One blockout specification (`docs/CHAPTER_ONE_BLOCKOUT.md`; design only, not implemented geometry).
- [ ] Owner review of the provisional forest route hierarchy and chamber-transition recommendation.
- [ ] Convert the reviewed blockout into a scale-tested region connection map and production greybox plan.
- [x] Add the first authored forest trail-ribbon network and keep procedural trees out of its corridors (source implemented; visual/runtime validation pending).
- [x] Add a subtle watchtower ridge, camp-side bowl, western drainage hollow and static terrain collision (source implemented; runtime/mobile validation pending).
- [x] Add a visual western tributary ribbon aligned to the drainage hollow (source implemented; water interaction remains pending).
- [x] Subdivide trail ribbons into short terrain-sampled pieces (source implemented; visual/runtime validation pending).
- [ ] Add readable stream-bank detail/crossing gameplay, then build the southern exit and northern-approach transition.
- [ ] Decide the opening mercenary contract and the first Edrath contact.

**Exit criteria:** The world has a coherent, owner-reviewed geographic plan and the six have a clear continuing purpose, while the Presence and the oldest technology remain deliberately mysterious.



### Latest terrain refinement — 2026-12-06

- [x] Split forest trail ribbons into short pieces that sample the terrain height field independently (source implemented; visual/editor validation pending).
- [ ] Add stream-bank shaping and decide whether the old road needs a stepping-stone crossing.
- [x] Add a provisional southbound forest-exit corridor from the camp clearing (source implemented; visual/navigation validation pending).
- [ ] Build the southern threshold and first separate northern-approach greybox.



### Opening-flight visual milestone — updated 2026-12-08

- [x] Add reusable procedural flying-lighthouse vessel scene and a standalone preview scene.
- [x] Establish the defining silhouette: lighthouse tower and great lantern above, four animated windmill-like flight rotors, lower platform and six attached emergency glider boats.
- [x] Add a structural procedural art pass: layered collars, deck/gallery rails, lantern seals, tower buttresses, rotor support arms, sculpted glider hulls, raised bows and wing ribs (source and regression checks added; rendered appearance not yet visually accepted).
- [ ] Inspect the lighthouse silhouette from multiple angles in the Godot editor; CI launches the preview scene headlessly but cannot judge composition or visual quality.
- [x] Add a reusable mobile-first pilot-station UI prototype with primary controls, collapsible secondary systems and telemetry hooks (UI only; no flight model or vessel wiring yet).
- [x] Connect pilot-station signals to a first deterministic arcade flight controller; thrust, lift, steering, stabilisation, rotor balance, trim, lantern output and reserve routing affect the prototype state (initial implementation; gameplay tuning pending).
- [x] Add live heading, altitude, speed, fuel, wind and lantern telemetry; story fuel reserve drains even with careful piloting.
- [x] Add a short interactive familiarisation sequence: thrust, lift/climb, gentle steering return-to-centre, and stabilisation toggle.
- [x] Implement weather escalation and a timed instrument anomaly in the opening flight controller (source-level only; visual tuning pending).
- [ ] Tune mobile touch layout and handling after visual/device testing; implement the emergency glider release/landing sequence.

## Stage 1 — First playable forest slice

**Goal:** Prove the basic feel of exploration on one Android device.

**Prototype source status:** The forest implementation is now present on `main`. See `docs/FOREST_SLICE.md` and `docs/CHARACTER_PRESENCE.md`. Code exists for movement, touch controls, reusable clue interaction, tree-trunk collision, the forest-to-chamber-to-caravan story path, and a procedural humanoid presentation with simple movement-driven limb animation. Runtime acceptance checks remain unchecked until visually and manually tested in Godot.

- [x] Compact forest test environment with clear landmarks and a first authored trail network (source implemented; runtime validation pending).
- [x] Basic third-person player movement (source implemented; runtime validation pending).
- [x] Procedural humanoid placeholder with movement-facing and simple arm/leg swing (source implemented on `prototype/character-presence`; runtime validation pending).
- [x] Camera follow and look controls (source implemented; runtime validation pending).
- [x] First-person / third-person camera mode switch (source implemented; runtime validation pending).
- [x] Mobile twin-stick controls (source implemented: fixed visible left movement stick and fixed right camera stick, plus right-side relative swipe-look away from HUD buttons; runtime validation pending).
- [x] Reunion camp staging with five hidden-until-found companion placeholders, campfire, bedrolls, supply bundles, lantern and a campfire reflection that changes after the full crew returns (source implemented; visual/performance validation pending).
- [x] Five separated-crew discovery points reveal companions at camp and track reunion count (source implemented; runtime and route validation pending).
- [x] Reusable world-interactable script and context-sensitive inspection flow (source implemented; runtime validation pending).
- [x] Two inspectable story clues (source implemented; runtime validation pending).
- [x] Basic pause/settings interface (source implemented: pause/resume, restart and locally persisted camera sensitivity; runtime and device checks pending).
- [ ] Performance baseline on target hardware.

**Automated gate:** `.github/workflows/godot-validation.yml` imports the project in Godot 4.4.1 headless editor mode, briefly launches the main scene, and runs repository/Markdown checks. Recent runs #155 and #157 passed on their respective commits. Always check the latest run for the current `main` SHA before reporting status; an older green run does not validate newer changes. A green workflow is only a parser/startup and repository-integrity gate, not a substitute for visual, input, collision, performance, Android or multiplayer acceptance.

**Exit criteria:** A player can launch, move, look around, inspect clues and complete a short objective without a blocking bug. The automated import/smoke workflow passes, followed by the manual editor and Android acceptance checks.

## Stage 2 — Opening sequence

**Goal:** Turn the first chapter into a short playable introduction.

- [x] Reusable low-poly flying-lighthouse vessel blockout and standalone preview scene (four rotating mechanisms, top lantern and six attached glider boats; visual prototype only).
- [x] Interactive pilot station and multi-system flight tutorial prototype (source connected; handling and visual acceptance remain pending).
- [ ] Opening narration and subtitle support.
- [ ] Crew dialogue sequence.
- [x] Flight difficulty rules documented: approachable touch controls, recoverable pilot mistakes, visible fuel warnings and an unavoidable reserve shortage; weather and the unexplained event compound the emergency (playable sequence still pending).
- [ ] Layered flight failure/escape sequence implemented in-game (pilot input, fuel reserve, weather and unexplained instrument event all contribute; final cause remains unresolved).
- [ ] Scattered forest landings and reunion.
- [ ] Watchtower, caravan, monument and underground clue spaces (watchtower, gated stairwell, chamber blockout, lighthouse monument and gated prophecy inscription now exist in source; runtime validation pending).
- [x] Abandoned caravan blockout and uncharted-village route ledger (source implemented; runtime validation pending).
- [ ] Northern gates checkpoint.

**Exit criteria:** Chapter One can be completed as a coherent single-player test before adding multiplayer complexity.

## Stage 3 — Multiplayer foundation

**Goal:** Make a private session reliable before adding large content.

- [x] Initial ENet host/join session lifecycle and six-player membership cap (source implemented; network runtime testing pending).
- [x] Initial host/join panel with player name, address, port, session status and roster (source implemented; mobile layout/runtime testing pending).
- [ ] Invite-code flow and internet relay usability.
- [x] Basic remote player presence and display-name proxies (source implemented; network runtime testing pending).
- [x] Basic host-relayed player position and facing snapshots with client-side smoothing (source implemented; network runtime testing pending).
- [ ] Disconnect and reconnect behaviour.
- [ ] Host departure/session closure behaviour.
- [ ] Shared interaction and checkpoint state.
- [ ] Test with two devices, then increase toward six.

**Exit criteria:** A small group can complete the forest slice without state divergence or frequent disconnections.

## Stage 4 — Communication

- [x] Host-relayed session text chat prototype (source implemented with message length/rate bounds; two-device runtime test pending).
- [ ] Mute/block controls.
- [ ] Voice provider/transport evaluation (next communication milestone; compare Android support, NAT traversal, latency, moderation controls and ongoing cost).
- [ ] Proximity voice proof of concept for the forest (nearby companions audible, distant companions attenuated/out of range; provider and trusted spatial model must be selected first).
- [ ] Push-to-talk and mute controls.
- [ ] Android network interruption testing.
- [ ] Privacy and cost review.
- [ ] Tune proximity range, attenuation, reconnect behaviour and six-player performance on Android; add optional party-wide override only if it improves the experience.

**Exit criteria:** Players can communicate reliably and can always disable voice.

## Stage 5 — Edrath hub

- [x] First inhabited Edrath entry-street greybox (gate, inn, workshop, storehouse, stall and three inspectable citizens; runtime visual test pending).
- [ ] A small set of functional NPCs.
- [ ] Merchant and tavern interactions.
- [ ] Guard/gate dialogue.
- [ ] First faction contacts.
- [ ] First contracts.
- [ ] Shared campaign checkpoint and save tests.

**Exit criteria:** The group can enter Edrath, explore, accept a contract and see a persistent consequence.

## Stage 6 — Consequences and expansion

- [ ] Faction relationship state.
- [ ] NPC trust and knowledge state.
- [ ] Contract branching.
- [ ] World-remembers feedback.
- [ ] Additional locations and chapters.
- [ ] More characters, animation, art and audio.
- [ ] Long-session performance and save integrity testing.

## Stage 7 — Release preparation

- [ ] Device compatibility matrix.
- [ ] Accessibility and comfort review.
- [ ] Privacy and third-party service review.
- [ ] Copyright and music licence audit.
- [ ] Crash reporting strategy with data minimisation.
- [ ] Store listing assets and policies.
- [ ] Closed testing with the six-player group.
- [ ] Release checklist and rollback plan.

## Working rule

Do not mark a feature complete because a script or scene exists. Mark it complete only after the acceptance criteria are run and tested. Label untested work honestly.


### Lighthouse preview validation gate — 2026-12-06

- [x] Extend GitHub Actions to launch `res://scenes/flying_lighthouse_preview.tscn` after the main-scene smoke test (workflow source committed; the new run is pending).
- [ ] Confirm the preview-scene launch passes on the new workflow run.
- [ ] Perform visual inspection in the Godot editor; headless startup cannot judge composition, scale or appearance.


### Pilot-station interface prototype — 2026-12-06

- [x] Add reusable `scenes/pilot_station.tscn` and `scripts/pilot_station.gd` with large primary thrust/lift/steering controls, stabilisation toggle, and collapsible secondary rotor-balance/trim/lantern/reserve controls.
- [x] Add telemetry update hooks for heading, altitude, speed, fuel reserve, wind and lantern state.
- [x] Add standalone `scenes/pilot_station_preview.tscn` and repository-integrity checks for its control-signal contract.
- [x] Extend GitHub Actions to launch the lighthouse and pilot-station previews headlessly (new run pending).
- [ ] Connect emitted pilot inputs to the vessel flight model; no physics, crew roles, or story-event logic is implemented by this UI pass.


### First playable flight-controller pass — 2026-12-06

- [x] Add `scripts/opening_flight_controller.gd` and `scenes/opening_flight_prototype.tscn` to instantiate the vessel and pilot station together.
- [x] Connect all primary and secondary pilot controls to a deterministic arcade flight model: forward speed, heading, climb rate, stabilisation, rotor imbalance, trim and reserve boost.
- [x] Connect lantern output to the vessel's great-lantern light energy and rotor setting to rotor animation speed.
- [x] Add live telemetry updates and a guaranteed finite fuel reserve that drains based on thrust, lantern use and reserve routing; depleted reserve limits engine thrust rather than ending the prototype.
- [x] Add a headless CI launch step for the integrated opening-flight prototype and repository checks for the controller contract.
- [ ] Verify the integrated scene passes Godot CI; tune handling and HUD composition in the editor and on the target phone.
- [ ] Add wind/weather escalation, the unexplained instrument event, crew actions and guarded glider release as separate later milestones.

**Scope note:** This is a first playable systems prototype, not the complete opening sequence. The current steering control is a single yaw axis; there is no full pitch/roll pilot input, collision, world route, multiplayer role assignment, crew interaction, landing or escape yet.


### Pilot familiarisation tutorial — 2026-12-06

- [x] Add contextual instruction text to the pilot station.
- [x] Add input-driven tutorial progression for thrust, lift/climb, steering and stabilisation; progression depends on player actions rather than a timer.
- [x] Extend repository checks for the tutorial state and instruction interface.
- [ ] Run the integrated scene through the new Godot CI step; visually tune instruction placement and controls on a landscape phone screen.


### Crosswind response and pilot correction — 2026-12-06

- [x] Add a gentle lateral wind force so wind affects the vessel's path, not only its heading and visual roll.
- [x] Connect rotor-balance input as a counter-force against crosswind drift.
- [x] Expose LEFT / RIGHT / STABLE drift feedback in the wind telemetry.
- [x] Update the completed familiarisation instruction to explain the new correction loop.
- [ ] Tune wind strength, drift response and rotor-balance sensitivity through visual/editor testing and on-device play.
- [ ] Add independent pitch/roll pilot input only after the current mobile control layout is evaluated.

**Scope note:** This remains a deterministic arcade model. The crosswind is a readable gameplay force, not a physically accurate aerodynamic simulation. Automated headless validation does not establish that the response feels right on a touchscreen.


### Crosswind familiarisation and distant cloud scenery — 2026-12-06

- [x] Add an explicit player-driven crosswind tutorial step after basic flight familiarisation.
- [x] Require the pilot to adjust rotor balance until drift remains stable for a short hold, rather than merely reading an instruction.
- [x] Add eight low-poly cloud bands along the opening flight corridor, built from shared mesh/material resources to limit mobile scene overhead.
- [x] Extend repository validation for the tutorial hold condition and cloud-layer builder.
- [ ] Inspect cloud silhouette, camera framing, HUD readability and rotor-balance response in the Godot editor and on a landscape phone.
- [ ] Add changing weather and the first instrument anomaly only after this pass is visually reviewed.

**Scope note:** Cloud bands are static scenic blockout geometry, not volumetric or dynamic weather. Drift stability is a simple arcade threshold, not a physical trim solution.


- [x] Reset the drift-hold timer when the pilot enters the crosswind lesson, so earlier stable moments cannot auto-complete the new objective.


### Opening-flight weather escalation and instrument anomaly — 2026-12-06

- [x] Add a calm-to-rising-wind-to-squall-to-afterstorm progression driven by elapsed flight time.
- [x] Shift the prevailing wind direction during the squall so rotor-balance correction must respond to a changing condition.
- [x] Darken the shared cloud material during the stronger weather phases without adding new cloud meshes or per-frame geometry.
- [x] Add a brief, one-time instrument disturbance: compass and great-lantern telemetry become unreliable for 5.5 seconds.
- [x] Keep player flight controls active during the anomaly; the event creates uncertainty without taking control away.
- [x] Extend repository-integrity checks for the weather phases, cloud-material changes and anomaly feedback.
- [ ] Confirm the new source state passes Godot CI.
- [ ] Inspect the visual weather transition, telemetry readability and touch controls in the editor and on a landscape Android device.
- [ ] Add crew emergency actions, glider release and the crash/forest transition as later integrated gameplay.

**Scope note:** Weather and anomaly are still a timed prototype sequence. Clouds are darkened silhouettes, not volumetric weather; the anomaly is a HUD/telemetry effect, not a full supernatural event or simulated instrument hardware fault.


### Western forest stream crossing — 2026-12-06

- [x] Add a walkable stone deck spanning the western stream channel, with a dedicated static collision shape.
- [x] Add low timber rails, posts and simple stone supports to make the crossing legible in the forest silhouette.
- [x] Extend the western trace trail so it reaches and continues beyond the bridge instead of ending at the near bank.
- [x] Extend repository checks for the bridge builder, collision and route connection.
- [ ] Verify player movement over the bridge in Godot and tune deck height/approach alignment.
- [ ] Add stream interaction or stepping/wading gameplay only after the basic crossing is visually and physically confirmed.
- [x] Create a separate northern-approach greybox preview with rolling terrain, southbound road, roadside buildings, patrol shelter and distant north-gate silhouette (source implemented; Godot validation pending).
- [ ] Connect the forest southbound exit to the northern-approach region with a party-safe transition; add NPC life and manually review the route.

**Scope note:** The bridge is a first physical map landmark, not completion of the forest map. The stream itself remains visual-only, and the route/bridge have not yet been inspected in the editor or on Android.


### Stream bridge approach-height refinement — 2026-12-06

- [x] Lower the bridge deck to reduce the step between the raised crossing and the natural stream-bank approaches.
- [x] Extend repository validation to guard the intended bridge elevation.
- [ ] Confirm the player's capsule can walk onto and off the bridge from both banks without snagging.
- [ ] Inspect the deck silhouette and support clearance in the Godot editor; tune if the terrain slope requires a slight deck grade.

**Scope note:** The elevation adjustment is a source-level refinement based on the terrain height function. It is not a substitute for player-collision testing in the running scene.


### Bridge night-readability markers — 2026-12-06

- [x] Add four small warm emissive marker lanterns at the bridge approaches.
- [x] Reuse shared low-poly post and glow meshes/materials; avoid real-time point lights to keep the crossing inexpensive on mobile.
- [x] Extend repository checks for the bridge lantern geometry and emissive material.
- [ ] Inspect their visibility and silhouette from the normal player camera; adjust brightness/placement if they obscure the narrow deck.

**Scope note:** These are emissive visual markers only, not dynamic lights or an interactable lighting system.


### Bridge stone-surface pass — 2026-12-06

- [x] Add seven worn stone pavers over the continuous collision deck.
- [x] Use a single MultiMesh and per-instance colour variation to keep the surface detail to one mesh instance.
- [x] Extend repository checks for the paver MultiMesh and vertex-colour material.
- [ ] Review paver seams, scale and brightness from the player camera; adjust after visual inspection.

**Scope note:** The pavers are visual surface detail; the underlying solid bridge deck remains the collision surface.


### Bridge side-rail collision — 2026-12-06

- [x] Add collision shapes aligned with both visible bridge handrails.
- [x] Extend repository validation for the side-rail collision nodes.
- [ ] Walk the player capsule across the bridge and verify the rails do not snag movement or block the approach.

**Scope note:** Source-level collision is now present, but no visual/editor or device traversal test has been performed.


### Project identity consistency — 2026-12-06

- [x] Align the Godot application name with the selected project title, The Last Eclipse.
- [x] Add a validator assertion for the canonical title.


## Current verified checkpoint — 2026-12-06

- [x] Bridge side-rail collision added and repository-validated.
- [x] Godot project display name aligned to **The Last Eclipse** and guarded by repository validation.
- [x] Latest full CI run #291 passed both repository-integrity and Godot 4.4.1 import/parse/scene smoke-test jobs.
- [ ] Inspect and play-test bridge traversal in Godot; automated headless smoke tests do not prove collision feel or visual quality.
- [ ] Complete the southern forest exit and establish a clear playable transition.
- [ ] Build the distinct northern approach region and connect it to Edrath.
- [ ] Verify Android export preset/toolchain, produce a debug APK, then install and test on Samsung Galaxy A04s.

**Current device status:** Owner installed/launched the CI-built ARM64 debug APK on Samsung Galaxy A04s. MOVE/LOOK touch joysticks appear, but the 3D view is flat grey with no visible world. This is a blocking rendering failure; device acceptance has not passed. Diagnose the render path before expanding content. The 26.8 MB figure is a compressed artifact archive, not APK or installed size. See `docs/ANDROID_EXPORT.md` and `docs/MASTER_HANDOFF.md`.

**Next development priority:** Continue the map-first forest geography and route/collision work. Do not expand multiplayer scope ahead of a complete, testable single-player route.

## Stage 1 — Forest reunion and crew systems expansion (2026-12-06)

**Owner-approved direction:** 2–6 human players, a main-story target of at least two hours, and 2–6 hours including optional exploration. See `docs/CAMPAIGN_STRUCTURE.md`.

- [x] Add six distinct character starting loadouts to `scripts/crew_loadouts.gd` (data only).
- [x] Add a read-only crew inventory viewer to the forest HUD (source implemented; visual/mobile validation pending).
- [x] Add a visible Whisper-link communicator prop to player and companion placeholders (source implemented; visual validation pending).
- [x] Add a barbecue prop and an interaction unlocked after the five separated companions return (source implemented; runtime validation pending).
- [ ] Add authored crew banter and a skippable barbecue story moment.
- [ ] Build functional inventory item use, pickups, transfer and shared storage.
- [ ] Implement the Whisper-link as an in-world communication UI and connect optional party voice only after provider/platform review.
- [ ] Implement the full 2–6 player roster model, AI companions for unfilled slots, synchronised inventory and shared puzzle state.
- [ ] Build Edrath as a living hub, then the Presence trail, ritual site, pursuit route and abandoned castle.
- [ ] Design original co-op puzzles that work with two players and scale naturally to six.
- [ ] Build a consequential first-game ending in which at least one crew member cannot leave Edrath; preserve sequel continuity.
- [ ] Measure the main route and optional content to reach a genuine 2–6-hour playthrough without filler.

**Scope warning:** These are campaign targets, not implemented features. The project has forest/flight/northern-approach/Edrath greybox source and initial networking/text-chat foundations. Android export is now verified in CI, but no Samsung A04s acceptance test or multiplayer device test exists yet.


## Stage 1 — Field evidence prototype

- [x] Add a crew field-evidence journal panel to the forest HUD (source implemented; visual validation pending).
- [x] Let the Researcher's plate camera record the first forest evidence entry when the underground inscription is inspected.
- [ ] Add further evidence sources (caravan ledger, watchtower map, village traces) and distinguish notes from photographs.
- [ ] Add evidence persistence to the save system.
- [ ] Synchronise evidence state for co-op sessions and decide host authority.
- [ ] Build a later camera interaction for the ritual encounter, including framing, capture feedback and a reviewable photograph asset or authored image.


## Stage 1 — Northern approach checkpoint interaction (2026-12-06)

- [x] Make the patrol shelter noticeboard inspectable through the shared forest interaction system (source implemented; visual/runtime feel pending).
- [ ] Add a physical route marker before the checkpoint so players can orient themselves without relying only on HUD text.
- [ ] Add a first gate-side interaction and a small inhabited Edrath street blockout; keep the city active and populated rather than ruined.

**Validation:** Actions run #394 passed both repository checks and Godot import/scene smoke tests. The noticeboard change is queued for the next CI run; no Android build/device test has occurred.


## Stage 1 — Northern approach wayfinding (2026-12-06)

- [x] Add an inspectable physical route signpost near the roadhead (greybox source implemented; visual review pending).
- [x] Make the patrol shelter noticeboard inspectable through the shared interaction system.
- [ ] Start a compact, inhabited Edrath street blockout with a gate guard post and signs of ordinary civic life.

**Validation:** Validator coverage now checks both approach interactables. CI for the latest signpost commit is pending. Earlier run #394 passed repository checks and Godot import/scene smoke tests. No Android build/device test has occurred.


## Stage 2 — Edrath first street blockout (2026-12-06)

- [x] Extend approach terrain and road beyond the northern gate.
- [x] Leave a central opening in the gate wall.
- [x] Add a compact first street with an inn, workshop, storehouse and market stall.
- [x] Add three inspectable citizen placeholders using the shared interaction system.
- [x] Add basic collision to gate masonry, building shells, market counter and citizen placeholders (source implementation; feel still needs runtime review).
- [ ] Replace greybox silhouettes/buildings with authored art and refine collision after visual play-test.
- [ ] Add restrained ambient activity (NPC idle routines, market soundscape and guard patrol) only after the basic route is runtime-tested.
- [ ] Continue Edrath into a broader inhabited district with faction presence and readable navigation.

**Validation:** repository validator updated; latest Godot CI is pending. No Android build/device test has occurred. Treat all new street geometry and interactions as unverified until a runtime walk-through.


### Communication milestone — 2026-12-06

- Added a lightweight crew text-chat panel to the existing private-session UI.
- Chat messages are sent to the host over a reliable RPC and relayed to connected clients. The host checks session membership, limits messages to 180 characters and applies a basic per-peer send interval.
- The UI keeps a short local transcript and supports Enter/send-button submission.
- **Not yet tested:** host/client message delivery, reconnect behaviour, malicious-client edge cases, mobile keyboard layout, or performance. The text-chat implementation is a prototype, not a production moderation system.
- Voice chat remains unimplemented. The owner has clarified that **proximity voice is a core forest requirement**, not a later optional feature. Evaluate Android-compatible transports/providers against spatial voice, trusted distance handling, latency and cost; text chat remains the fallback. Do not assume the existing ENet position replication automatically provides safe or efficient voice transport.


## Stage 2 — Edrath north ward expansion (2026-12-06)

- [x] Extend the connected northern approach road and terrain through a second stretch of the Edrath north ward.
- [x] Add a Crown Registry civic building and Lanternwright Hall craft landmark.
- [x] Add two residential building shells to establish a lived-in quarter.
- [x] Add an inspectable public well and civic noticeboard as future interaction/quest anchors.
- [x] Add repeated Crown road lantern posts with solid pole collision and emissive housings.
- [x] Keep all new structures outside the central road corridor and add collision to solid ground-level obstacles.
- [ ] Runtime-walk the district to verify the terrain seam, road alignment, collision clearances and interaction reach.
- [ ] Replace the procedural shells with authored architectural kits, then add enterable interiors and NPC schedules.

**Validation boundary:** source and repository assertions have been updated; the Godot CI run for these changes must pass before calling the code parser-validated. Visual/runtime and Samsung A04s performance remain untested.


### North ward interaction and architecture pass — 2026-12-06

- [x] Register each named roadside/ward building as an inspectable interactable.
- [x] Give the inn, workshop, storehouse, registry, lanternwright hall, residences and hamlet buildings distinct inspection text.
- [x] Enrich the shared house greybox with roof ridge, doorway frame/handle, window lintels, entry step, chimney and building nameplate.
- [x] Add collision to entry steps and chimneys.
- [ ] Runtime-check building inspection reach, nameplate readability, collision and mobile draw cost.
- [ ] Build distinct silhouettes for civic/craft/residential buildings instead of relying on one shared shell.


## Stage 2 follow-up — Edrath civic and craft fixtures (2026-12-06)

- [x] Add an inspectable petition chest beside the Crown Registry, with a solid collision footprint.
- [x] Add an inspectable lanternwright workbench with a tool rack, spare lantern housing and fittings tray.
- [x] Extend repository validation for both interaction contracts and collision hooks.
- [ ] Walk the new props in Godot to check scale, prompt distance, visual clutter and player clearance.
- [ ] Later: connect registry petitions and lanternwright work orders to actual quest/service state; current props are descriptive only.

**Validation boundary:** implementation is committed to source; automated CI result must be checked for the resulting commit. No visual editor review, Android export or Samsung Galaxy A04s test has been performed.


## Art pipeline milestone — Blender generator (2026-12-06)

- [x] Add a reusable Blender Python generator for an original Edrath Registry facade, petition chest and Lanternwright workbench kit.
- [x] Document Blender execution, GLB output location and Godot import/performance checks.
- [x] Add repository validation for generator presence, required asset builders and Python syntax (without importing Blender's bpy module).
- [ ] Run the generator in Blender 3.6+ and inspect the resulting GLB.
- [ ] Import the GLB into Godot, verify scale/materials/origins and replace one greybox asset at a time.
- [ ] Profile draw calls, triangle count and frame pacing before expanding the asset kit.

**Boundary:** only the generator source and instructions exist in the repository at this stage. No generated GLB, .blend file or Godot-imported asset has been produced in this environment.


## Verification checkpoint — 2026-12-06

- [x] Confirm the Registry Petition Chest and Lanternwright Workbench are present in the current north-ward source and covered by repository validation.
- [x] Add the Blender Python asset generator and its documented GLB export workflow.
- [x] Confirm implementation source commit `902d632695f97b65036587a5f2ded1548f463516` passes Actions run #47660971025: repository references/Markdown checks and Godot 4.4.1 import/script parsing plus configured headless scene launches.
- [ ] Execute the Blender generator in Blender 3.6+ and inspect the generated GLB.
- [ ] Import and visually validate the generated kit in Godot before replacing any greybox geometry.
- [ ] Perform an in-editor visual walk-through, Android export and Samsung Galaxy A04s test.

**Status boundary:** the generator source is committed, but no generated `.blend`/`.glb` asset has been produced in the assistant environment. The new Edrath fixtures are inspectable greybox props only. CI success is not a visual, Android or device acceptance test.


## Android private-test build milestone — 2026-12-06

- [x] Add a version-pinned Godot 4.4.1 Android export preset targeting ARM64 and the Samsung Galaxy A04s.
- [x] Add a CI workflow that installs matching Godot export templates, OpenJDK 17 and the documented Android SDK components, then exports and inspects a debug APK.
- [ ] Run the Android workflow and fix any export/toolchain issues.
- [ ] Download and install the verified APK on the Samsung Galaxy A04s; check startup, touch controls, readability, frame pacing and heat.
- [ ] After the first device pass, decide whether to expand Edrath visuals or prioritise forest/flight playability fixes.

**Boundary:** preset and workflow source are staged on `build/android-debug-apk`; no APK is produced until the workflow completes successfully. CI artifact validation is not a device acceptance test.


## Android build milestone — first APK exported (2026-12-06)

- [x] Fix Android export parse errors in stream-bank locals and chat transcript handling.
- [x] Enable Android ETC2/ASTC texture import in project settings.
- [x] Complete Godot 4.4.1 Android ARM64 debug export in Actions run #47667431915.
- [x] Validate APK ZIP integrity and ARM64 native libraries; upload private-test artifact.
- [ ] Install and launch on Samsung Galaxy A04s; record real device behaviour.
- [ ] Address startup, rendering, touch layout, performance, stability and thermal issues from device feedback.
- [ ] Build a repeatable signed debug pipeline after the first ephemeral-key artifact; retain release signing out of scope.
- [ ] Continue Chapter One route integration and visual asset replacement after device baseline is known.

**Artifact:** https://github.com/zecarxus/The-Last-Eclipse/actions/runs/47667431915/artifacts/15994908655  
**Branch/commit:** `build/android-debug-apk` / `f210c2ab0b655d72cb16f4e546624c395aaa7481`  
**Verification boundary:** CI package validation passed; physical-device acceptance remains outstanding.


## 2026-12-06 — Android export and clue-progression correction

- [x] Produce a CI Android ARM64 debug APK artifact on `build/android-debug-apk`; Actions run #47667431915 passed APK ZIP integrity and ARM64 native-library checks.
- [x] Confirm follow-up documentation commits also passed Android export workflow runs #47668361274 through #47668371492.
- [x] Correct a forest progression bug: ordinary interactables (citizens, buildings and props) no longer count as the two authored evidence clues required to reveal the watchtower objective. Only clue nodes created by `_build_clue` carry the `story_trace` marker.
- [x] Verify the clue-gating fix in CI: Android export run #47669322051 and full Godot validation run #47669322019 passed on commit `02de2dcc`; visual/editor play-through remains pending.
- [ ] Install and test the debug APK on Samsung Galaxy A04s; record launch, input, readability, frame pacing and stability.
- [ ] Measure the APK file and installed footprint separately; do not infer game size from the compressed Actions artifact.


## 2026-12-06 — Device test exposed blocking render failure

- [x] First Android APK installed/launched far enough to display mobile controls on Samsung Galaxy A04s.
- [ ] Fix the flat grey 3D view: no visible world appears on device. Root cause unknown.
- [ ] Create a minimal high-contrast 3D rendering diagnostic scene and compare it against the forest scene on the same device.
- [ ] Add camera/world/terrain assertions to validation; consider a render-capable automated test because headless smoke tests cannot inspect rendered frames.
- [ ] Resume Chapter One content only after a visible 3D scene is confirmed on device.


## 2026-12-07 — Render diagnostic patch integration

- Added the typed-player startup correction, explicit player camera naming, terrain backface collision hardening, and runtime render-profile diagnostics on `build/android-debug-apk`.
- Added the headless gameplay-start check to the existing Godot validation workflow. It checks player creation, active player camera and terrain support; it does not inspect actual rendered pixels.
- The on-device RenderSafety control cycles SAFE, +FOG, +SKY, +SHADOWS, FULL and DIAG. Android starts in SAFE. Capture the overlay and test profiles in order on the Samsung Galaxy A04s.
- **Acceptance remains pending:** CI validation and Android export do not prove that the world renders on the phone. Keep the grey-screen issue open until the owner confirms a visible 3D scene.


## Follow-up verification — 2026-12-07

- Godot validation run #530 (ID `47826940710`) **passed** on code commit `9d3a353ca46975b839c7e9d67ff730b0e4bc2847`. Repository validation, Godot 4.4.1 import/script parsing, RenderProbe parse/launch, main scene launch, the new player/camera/terrain startup check, northern approach preview, flying lighthouse preview, pilot station preview and opening-flight prototype all passed.
- Android debug APK run #42 (ID `47826940674`) **passed** on the same code commit. APK package/ARM64 library verification and artifact upload passed. Artifact ID: `16061423951`; compressed artifact size: 26,888,804 bytes; expires 2026-12-21T13:07:57Z. [Actions artifact](https://github.com/zecarxus/The-Last-Eclipse/actions/runs/47826940674/artifacts/16061423951).
- This confirms the source parses, headless startup assertions pass and a new Android ARM64 debug APK was exported. It does **not** confirm visible rendering on the Samsung Galaxy A04s. The owner must install and test this artifact; keep the grey-screen blocker open until a visible 3D frame is confirmed.


## Owner-directed rework priorities — 2026-12-07 (supersedes conflicting prototype choices)

The owner has confirmed that the grey-screen problem is fixed on the Samsung Galaxy A04s. Preserve the working Android baseline. The next milestone is a quality and progression rework, not more disconnected greybox props. Full requirements and acceptance criteria: [Owner-Directed Rework](OWNER_DIRECTED_REWORK.md).

### Priority 1 — Knight character and controller-inspired mobile input
- [ ] Replace the primitive robotic humanoid with a properly proportioned knight/adventurer model and production rig.
- [ ] Add intentional idle, walk, run, start/stop, turning and terrain-aware foot contact; remove mechanical sine-wave limb presentation.
- [ ] Replace twin-stick-first HUD with landscape controller-inspired touch controls: left movement, right camera-look and clear A/B/X/Y face buttons; keep camera and movement independent.
- [ ] Add responsive touch targets, no input-region conflicts, sensitivity/HUD options and supplementary physical-gamepad mapping.
- [ ] Verify visually and on the Samsung Galaxy A04s.

### Priority 2 — Larger forest and Blender-authored assets
- [ ] Expand the forest footprint and increase varied tree density, ecological layers and meaningful natural landmarks.
- [ ] Build modular trees, rocks, ruins, props and distinctive architecture in Blender; export GLB assets and replace greyboxes in controlled groups.
- [ ] Record licences/attributions for any external free assets, including NPC face/head models.
- [ ] Profile imported assets for draw calls, triangles, texture memory, load time, frame pacing and heat on the target phone.

### Priority 3 — Reunion-triggered portable camp
- [ ] Remove the fixed/pre-placed barbecue and any early barbecue interaction.
- [ ] Detect the actual location where all six crew members reunite.
- [ ] Deploy/assemble the portable camp and barbecue kit only after all six are together, at that reunion location.

### Priority 4 — NPC art and behaviour
- [ ] Give Edrath guards and soldiers a coherent knight/armour visual language.
- [ ] Add varied civilian/faction silhouettes and a mix of visible faces, helmets, hoods and masks.
- [ ] Add believable idle, patrol, work, conversation and contextual reaction behaviours.

### Priority 5 — Covert entry into Edrath
- [ ] Block effortless main-gate entry on first arrival; guards should be cautious, not welcoming hosts.
- [ ] Design and implement a quest/investigation chain that gives the six a credible covert route into the kingdom.
- [ ] Add consequences for the route, local contact, evidence and guard suspicion. Exact quest route remains open for owner story input.

**Sequencing rule:** build vertical slices and test each one. Do not combine character, forest, camp, NPC and quest rewrites into one risky patch. CI parser/headless checks do not replace visual/editor/Android acceptance.


## Owner-approved story expansion and elevated-world requirement — 2026-12-07

### Optional side-quest collection
- [ ] Design and implement Side Quest 1: Brutus historical vision; confirm exact historical moment and cast first.
- [ ] Design and implement Side Quest 2: discoverable baby dragon; optional trust/taming path; persistent companion state; growth stages; two-rider grown mount design and co-op synchronisation.
- [ ] Continue the same baby-dragon storyline through Side Quests 3–5, retaining one consistent creature concept/design; exact events need owner approval.
- [ ] Design and implement Side Quest 6: Napoleon historical vision with meaningful **Interfere / Stand Back** choice; verify the intended historical event and phrase source before scripting.
- [ ] Add save persistence, co-op state synchronisation, subtitles and accessible visual cues for all side quests.
- [ ] Keep all six quests optional and separate from main-campaign completion requirements.

### Elevated terrain and complete kingdom
- [ ] Replace the flat-world layout with authored terrain topology: hills, ridges, valleys, ravines, cliffs, plateaus, sloped forest paths, stream cuts and distant mountain silhouettes.
- [ ] Shape the forest route around meaningful elevation and scenic sightlines; test traversal, slope collision and camera behaviour.
- [ ] Build the northern approach and Edrath on coherent elevation, including terraces, stepped streets, retaining walls, bridges, raised civic areas and lower riverside districts.
- [ ] Make Edrath a substantial playable kingdom region, not just a placeholder gate or isolated building cluster.
- [ ] Add terrain cross-sections/elevation views to map milestones; verify the result from normal player camera height.
- [ ] Profile terrain chunking/LOD, collision, draw calls, memory and frame pacing on Samsung Galaxy A04s.

**Status:** All items above are owner-approved design targets only. They are not implemented or device-verified as of this handoff update. See [SIDE_QUESTS.md](SIDE_QUESTS.md) and the elevated-terrain section in [OWNER_DIRECTED_REWORK.md](OWNER_DIRECTED_REWORK.md).


## Owner reset — 2026-12-08: opening flow, first-person and visual quality

The owner rejected the current in-game visual presentation after device testing. The primitive forest, cube-like structures, placeholder NPCs and colour treatment are not accepted production art. The previous assumption that the flying lighthouse scene was “done” is corrected: it is a low-poly blockout plus a separate flight-controller prototype, not a finished opening sequence.

### New launch-to-game flow
- [x] Add a main menu scene as the project launch target (source added on `owner/opening-lobby-fpp-visual-reset`; runtime validation pending).
- [x] Add a crew lobby scene with roster, Ready state and host Play control (source added; runtime validation pending).
- [x] Add host-authoritative Ready-state replication and synchronized start request (source added; two-peer validation pending).
- [x] Route the host and peers into the opening flight prototype after launch (source added; runtime validation pending).
- [x] Add a black-screen fade-in at the start of the flight scene (source added; visual timing review pending).
- [ ] Replace direct LAN address sharing with a reliable internet invite/relay or dedicated-server solution.
- [ ] Add reconnect, lobby timeout, host disconnect handling, session privacy/security and abuse protection.
- [ ] Verify six-player lobby, Ready gating, host-only Play, late join policy and launch synchronisation.

### First-person-only decision
- [x] Lock the forest exploration controller to first-person (source added; runtime validation pending).
- [x] Hide the old third-person switch control (source added; runtime validation pending).
- [ ] Tune FPP camera height, interaction reach, head bob, touch look and accessibility on the A04s.
- [ ] Build final first-person hands/arms only after the protagonist art direction and rig are approved.
- [ ] Keep remote players/NPCs as fully modelled visible characters; FPP does not remove their art requirements.

### Visual reset — highest art priority
- [ ] Replace the flying-lighthouse primitive blockout with a coherent authored vehicle asset and detailed readable silhouette.
- [ ] Build the opening flight as a complete atmospheric scene, not just a vehicle preview or telemetry prototype.
- [ ] Replace procedural mannequin NPCs with rigged, expressive, individually designed characters.
- [ ] Replace primitive cube/cylinder environment placeholders and repeated tree silhouettes with authored/licensed GLB assets.
- [ ] Match the owner's visual references: deep cobalt moonlight, natural material colour, enormous old trees, mossy gothic architecture, luminous water, cool mist and small warm firelight pockets.
- [ ] Make the forest and kingdom genuinely elevated and geographically coherent.
- [ ] Profile all asset/lighting changes on Samsung Galaxy A04s.

**Active branch:** `owner/opening-lobby-fpp-visual-reset`. The menu/lobby/FPP/black-fade source changes are not yet parser-tested or device-tested. The main branch has not been changed by this work. See `docs/OPENING_FLOW.md` and the matching section in `docs/MASTER_HANDOFF.md`.


### Forest floor dressing — 2026-12-08

- [x] Add a deterministic, low-overhead understory pass using two static MultiMeshes: 96 fern clumps and 72 low-poly stones. The batches use shared materials and have no per-frame update or collision work.
- [x] Exclude authored trail corridors, stream banks and story-anchor clearings from placement; seed placement for repeatable review.
- [ ] Inspect in Godot at player height for scale, clipping, visual density and silhouette readability; profile scene-load cost and draw calls on Samsung Galaxy A04s.
- [ ] If density is visually successful, extend the same batched approach selectively to roots and fallen timber rather than raising the global instance count blindly.
