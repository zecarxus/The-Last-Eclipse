# Camera Modes — First Person and Third Person

**Status:** Source implementation added to the forest prototype; Godot runtime and Android verification pending.

## Intended behaviour

The forest prototype supports two camera perspectives through one player controller:

- **Third-person (TPP):** the existing follow camera, with the neutral procedural character visible.
- **First-person (FPP):** camera moves to the character's eye-height position; the placeholder body is hidden to avoid head/torso clipping.

## Controls

- On-screen view button: switches between FPP and TPP.
- Desktop keyboard: V switches between modes.
- The current mode is shown on the view button.
- Movement, interaction and camera look remain on the same controller.

The first-person camera uses a reduced movement bob to limit motion discomfort. Camera position is reset when switching modes; player position and movement state are not reset.

## Deliberate limitations

- The first-person placeholder currently has no visible hands or weapon/tool model.
- No protagonist-specific first-person arms or animations are implied.
- Camera collision/occlusion handling is not yet implemented.
- Mode persistence between sessions is not implemented.
- Multiplayer camera ownership and spectator behaviour are future work.

## Verification required

1. Import the project in Godot 4 and check for script parse errors.
2. Switch repeatedly between FPP and TPP while standing and moving.
3. Confirm the FPP camera is at a comfortable eye height and does not clip into the placeholder body.
4. Confirm TPP character visibility and camera follow return correctly.
5. Verify desktop V key and on-screen button.
6. Verify mobile touch targets do not overlap pause or inspection controls.
7. Test camera comfort, sensitivity and frame pacing on the target Android device.
