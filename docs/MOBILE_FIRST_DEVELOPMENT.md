# Mobile-First Development Contract

Android is the primary platform for The New Eclipse. Desktop input remains useful for development, but it is not the acceptance target.

## Design rules

- Every gameplay feature must have a touch-first interaction path before it is considered implemented.
- Touch targets must be comfortable to reach on a phone and must not overlap active camera-look regions.
- Movement and camera look must support simultaneous multi-touch without one finger stealing the other finger's role.
- UI must adapt to viewport size and aspect ratio; fixed desktop assumptions are not acceptable.
- First-person and third-person modes must both remain comfortable on a phone, with adjustable sensitivity and restrained camera motion.
- Keep the Compatibility renderer (gl_compatibility) as the baseline until device profiling proves a different renderer is safe.
- Prefer low draw-call counts, shared materials/meshes, restrained real-time lights and simple shaders.
- Avoid assuming that source-level optimisations guarantee acceptable frame rate, temperature or battery use.

## Current source changes

- Project UI stretch mode is set to canvas_items with expand aspect handling so 2D HUD elements can scale with the viewport.
- Mobile look input now ignores the top-right view/pause controls and bottom-right inspection area.
- Touch state is cleared when the app loses window focus, preventing a stuck virtual stick after interruption.
- Persisted camera sensitivity is checked for finite numeric values and clamped to the supported range before use, so malformed local settings cannot inject invalid camera input.
- Android's system Back action opens the in-game pause menu; it does not immediately close the exploration slice.
- The bottom-left control hint is constrained to its own HUD area so it does not sit beneath the inspection button.
- Existing movement and look inputs remain separate so two-finger movement/look can operate together.
- Virtual joystick magnitude is preserved by the player controller, allowing gradual movement speed instead of turning every thumb drag into full-speed movement.

## Not yet verified

- The project passes headless Godot 4.4.1 import/script parsing and a brief main-scene launch in GitHub Actions; no Android export has been produced.
- No phone frame-time, memory, thermal or battery measurements exist yet.
- HUD sizing and pause-panel fit still require real-device review across aspect ratios.
- HUD controls now reposition on viewport resize; top-left text is constrained to avoid the right-side buttons, and the pause panel adapts to available viewport dimensions.
- Touch exclusion zones are based on the current HUD layout and must be revisited whenever the HUD moves.

## Device acceptance target

The first acceptance device is the Samsung Galaxy A04s. Record its Android version, display resolution, Godot build version, average frame rate/frame pacing, memory use, temperature trend and any input issues during a 10-minute session. Do not claim a performance target is met until it is measured on hardware.
