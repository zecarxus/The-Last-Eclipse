# Forest Slice — Verification Checklist

This checklist separates source review from tests that require the Godot editor or an Android device. Android is the primary acceptance platform.

## Environment record

Fill these in when testing:
- Godot version:
- Export templates installed:
- Test phone model:
- Android version:
- Screen resolution / aspect ratio:
- Date:
- Tester:

## 1. Automated project gate

- [ ] GitHub Actions workflow `Godot validation` completes successfully for the current branch/PR.
- [ ] Confirm the workflow's Godot version is the intended project version before treating the result as authoritative.
- [ ] Review the import and smoke-test logs; do not treat a green workflow as proof of correct visuals, touch behaviour or device performance.

## 2. Editor import

- [ ] Open the repository at branch prototype/character-presence.
- [ ] Confirm the project opens in Godot 4 without configuration warnings.
- [ ] Wait for script scanning/import to finish.
- [ ] Confirm there are no parse errors in main.gd, player_controller.gd, player_presentation.gd, mobile_controls.gd, or interactable.gd.
- [ ] Confirm the main scene path resolves to scenes/main.tscn.
- [ ] Run the project with F6/F5 and confirm the forest scene appears.

Record exact error text and the script/line number for every failure.

## 3. Reunion camp staging

- [ ] No companion placeholders are visible at the camp before being discovered.
- [ ] Each discovered companion appears at the camp, faces toward the fire and shows subtle idle breathing without unintended walking.
- [ ] Individual travel-pack accents are visible but do not clip through the placeholder bodies.
- [ ] Campfire glow and light remain subtle and do not cause distracting flicker or a large bright patch.
- [ ] Camp does not block the player spawn, first movement path or nearby interactables.
- [ ] Three bedrolls, two supply bundles and the lantern read as useful camp equipment without visual clutter.
- [ ] Approach the campfire and confirm the HUD offers the optional camp interaction.
- [ ] Inspect the campfire; confirm the short reflection appears and the main story clue count/objective does not advance.

## 4. Separated crew reunion

- [ ] The persistent HUD counter begins at CREW REUNITED 0/5.
- [ ] Five crew discovery markers appear at distinct forest locations.
- [ ] Inspecting a marker reveals exactly one previously hidden companion at camp.
- [ ] The persistent HUD counter advances once per companion and reaches 5/5, even after other status messages appear.
- [ ] A found marker changes to a check and cannot reveal the same companion twice.
- [ ] The campfire reflection correctly describes the crew as still scattered before 5/5.
- [ ] At 5/5, all five companion placeholders are visible around the campfire.
- [ ] Inspect the campfire before 5/5; its reflection says the others are still scattered.
- [ ] Inspect the campfire after 5/5; its reflection acknowledges that all six are together.

## 5. Desktop movement and camera

- [ ] WASD movement works in all four directions.
- [ ] Arrow-key movement works.
- [ ] Diagonal movement is not faster than straight movement.
- [ ] Virtual joystick supports gradual speed from a light thumb drag to full-speed movement.
- [ ] Player remains grounded on the forest floor.
- [ ] The visible capsule is hidden and the procedural humanoid is visible.
- [ ] Character feet meet the ground without obvious floating or penetration.
- [ ] Character smoothly faces its movement direction while the camera remains independently controlled.
- [ ] Arms and legs swing in opposition while walking.
- [ ] Limbs settle smoothly after movement stops.
- [ ] Character remains visually stable while entering and returning from the underground chamber.
- [ ] Player cannot pass through tree trunks or the watchtower.
- [ ] Hold right mouse and move to rotate the camera.
- [ ] Releasing right mouse releases capture.
- [ ] Escape releases capture.
- [ ] Camera pitch remains within a usable range.
- [ ] Camera movement has a subtle step rhythm while walking and settles when standing still.
- [ ] Tree visuals sway gently at different phases while their trunk collision remains stable.

## 5. First-person / third-person camera modes

- [ ] On-screen view button switches from TPP to FPP and updates its label.
- [ ] On-screen view button switches back from FPP to TPP.
- [ ] Desktop V key switches modes without moving or resetting the player.
- [ ] FPP camera sits at approximately eye height (not above the character's head) without clipping into the placeholder body.
- [ ] Placeholder character is hidden in FPP and visible again in TPP.
- [ ] Camera look, movement, inspection and pause controls continue working in both modes.
- [ ] First-person movement bob is subtle and comfortable.
- [ ] View button does not overlap pause or inspection controls on phone aspect ratios.

## 6. Interaction and objective

- [ ] Approach the Broken Survey Marker; the HUD shows its name.
- [ ] Press E; the description appears.
- [ ] Move away and return; the inspected description remains visible while nearby.
- [ ] Approach the Unfamiliar Footprints and inspect them.
- [ ] After both clues are inspected, the Old Watchtower map case becomes interactable.
- [ ] Before both clues are inspected, approaching the watchtower does not offer an inspection prompt.
- [ ] After the clues, approach the watchtower and confirm its marker is available.
- [ ] Inspect the map case; the sealed stairwell becomes interactable.
- [ ] Confirm the stairwell cannot be inspected before the map case is inspected.
- [ ] Approach and inspect the stairwell; the player enters the underground chamber.
- [ ] Confirm the chamber floor and walls prevent falling or walking out of the room.
- [ ] Approach and inspect the lighthouse monument; its description appears and the objective updates.
- [ ] Confirm six shallow impressions are visible around the monument.
- [ ] Confirm the prophecy inscription cannot be inspected before the monument is inspected.
- [ ] Inspect the monument; confirm the inscription becomes available and the objective updates.
- [ ] Inspect the inscription; confirm the return marker becomes available and the objective updates.
- [ ] Confirm the return marker cannot be inspected before the inscription is read.
- [ ] Inspect the return marker; the player returns to the forest near the watchtower and the caravan objective appears.
- [ ] Confirm the caravan cannot be inspected before returning from the chamber.
- [ ] Inspect the broken caravan; its route ledger reveals a village absent from the map and updates the trail checkpoint.
- [ ] Player contact nudges loose caravan crates; crates settle without sliding or accelerating uncontrollably.
- [ ] Repeated inspection does not count the same clue twice.
- [ ] An inspected clue changes its floating marker from ? to a green check.

## 7. Pause menu and settings

- [ ] Tap the top-right pause button; gameplay and camera movement stop.
- [ ] Tap RESUME; gameplay continues.
- [ ] Adjust camera sensitivity; camera look responds to the new value.
- [ ] Fully close and relaunch the app; confirm the saved camera sensitivity is restored.
- [ ] If the local settings file contains a non-finite or out-of-range sensitivity value, confirm the game safely keeps or clamps the value to the supported range.
- [ ] Restart the slice; the scene returns to its initial state.
- [ ] Press Escape to pause and unpause on desktop.
- [ ] Use Android system Back to open the pause menu; confirm the game remains paused until RESUME is selected.
- [ ] Confirm the HUD repositions after a viewport resize and top-left text does not overlap the view/pause buttons.
- [ ] Confirm the INSPECT button remains reachable and does not overlap the touch-look region.
- [ ] Confirm the pause panel fits the viewport in both landscape and portrait.
- [ ] Confirm all pause controls remain reachable without scrolling or clipping.

## 8. Android twin-stick controller

- [ ] Export/install a debug build on the target phone.
- [ ] The left virtual stick is visible at rest and its knob follows the thumb within the circular base.
- [ ] The right virtual stick is visible at rest and its knob follows the thumb within the circular base.
- [ ] Left stick supports gradual movement speed; diagonal movement is not faster than straight movement.
- [ ] Right stick rotates yaw and pitch smoothly while held; releasing it stops camera motion immediately.
- [ ] A drag beginning anywhere on the unobstructed right half of the screen rotates the camera by finger displacement.
- [ ] A touch beginning near the visible right pad uses stick behaviour; a touch farther away uses swipe behaviour.
- [ ] Right-side swipe look and left-stick movement work simultaneously with two fingers.
- [ ] Swiping over A/B/X/Y or pause does not rotate the camera or activate the wrong control.
- [ ] Move and look simultaneously with two fingers without either input stealing the other's touch.
- [ ] Releasing the movement finger stops movement.
- [ ] A/B/X/Y buttons form a reachable circular-button diamond beside the right stick and do not trigger stick input.
- [ ] A inspects a nearby clue; B switches view; X opens the crew pack; Y opens field notes after evidence is unlocked.
- [ ] Y remains hidden before the first evidence entry; pause remains reachable at the upper-right.
- [ ] Switching apps and returning does not leave either stick active (application focus-out reset).
- [ ] Losing desktop window focus also clears active touch state in the editor/simulator.
- [ ] While holding either stick, open pause; after resuming, both sticks remain neutral until fresh touches begin.
- [ ] Controls remain reachable on narrow and wide landscape aspect ratios and avoid Android gesture areas.
- [ ] Test both FPP and TPP for at least five minutes each.

## 9. Atmosphere and visual comfort

- [ ] Fog creates depth without hiding navigation or interactable clues.
- [ ] Ambient lighting preserves a calm, readable forest floor and character silhouette.
- [ ] The warm waylight is visible as a subtle point of comfort without washing out nearby materials.
- [ ] Drifting motes are subtle, slow and do not look like quest markers.
- [ ] The atmosphere remains comfortable to explore for several minutes; it does not feel like constant horror lighting.
- [ ] Check the atmosphere on the minimum target Android device for readability and frame pacing.

## 10. Elevated forest terrain

- [ ] From player height, confirm the north ridge, western shelf, eastern spur and southern rise create a visibly layered skyline rather than a nearly flat floor.
- [ ] Walk from the camp bowl toward the watchtower and confirm the slope changes are continuous and traversable.
- [ ] Follow the western stream and confirm its channel sits below both banks without floating water or buried banks.
- [ ] Check the watchtower, stairwell, clues, caravan, trees, trail pieces and player spawn remain seated on the sampled terrain.
- [ ] Confirm the terrain collision follows the visible surface on uphill and downhill routes.
- [ ] Repeat on Samsung Galaxy A04s and record frame pacing; this source change is not device-validated by headless CI.

## 11. Performance and stability

- [ ] Run for at least 10 minutes without a crash.
- [ ] Check for noticeable stutter when the scene first loads.
- [ ] Check frame pacing while rotating the camera through the trees.
- [ ] Check device temperature and battery behaviour.
- [ ] Confirm the game remains responsive after repeated clue interactions.
- [ ] Record frame rate/frame pacing, memory use and thermal behaviour rather than estimating them.

## Result

- Editor import: NOT TESTED
- Desktop runtime: NOT TESTED
- Android runtime: NOT TESTED
- Performance: NOT TESTED

Do not mark a section passed based only on reading the source. Attach screenshots or exact error logs to the project issue/PR when possible.

## 2026-12-06 — New reunion and inventory checks

- [ ] Find all five separated companions and confirm the crew counter reaches 5/5.
- [ ] Confirm the barbecue interaction remains unavailable before the full reunion.
- [ ] Confirm the grill is visible beside the campfire and the barbecue interaction becomes available after all five companions return.
- [ ] Interact with the barbecue and confirm the skippable seven-line reunion dialogue opens.
- [ ] Advance the dialogue to the end and confirm it closes cleanly.
- [ ] Restart the slice, open the barbecue dialogue and confirm SKIP closes it immediately.
- [ ] Open the PACK panel using the HUD button on a phone-sized viewport.
- [ ] Confirm all six profiles appear in the selector and each has a different four-item field kit plus one Whisper-link communicator.
- [ ] Confirm the panel scrolls and closes without blocking normal controls after it is dismissed.
- [ ] Confirm the communicator prop is visible on the player and the five companion placeholders.
- [ ] Confirm no claim is made that inventory use, item transfer, saving or voice chat is functional.
- [ ] Repeat on Samsung Galaxy A04s after a debug APK is available; record frame pacing, touch target usability and memory behaviour.


## 2026-12-06 — Field evidence journal checks

- [ ] Inspect the underground chamber monument to reveal its inscription.
- [ ] Inspect the inscription and confirm Plate 01 — The Sixfold Inscription is recorded once.
- [ ] Confirm the NOTES HUD button becomes visible only after evidence is recorded.
- [ ] Open NOTES and confirm the title and clue description are readable on a narrow phone viewport.
- [ ] Close NOTES and confirm movement and inspection controls work again.
- [ ] Inspect the same inscription again and confirm it does not create duplicate entries.
- [ ] Confirm evidence currently resets after a new session; do not mistake runtime-only state for save persistence.
- [ ] In future co-op testing, verify one peer's discovery is shared consistently with the rest of the party.
