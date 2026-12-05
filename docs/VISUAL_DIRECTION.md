# Visual Direction — Dark, Soothing, Uncanny

**Status:** Art-direction guidance for the current forest prototype. This is visual guidance, not new story canon.

## Core feeling

The New Eclipse should feel **dark, soothing, uncanny and comfortable**. The player should want to remain in the world and explore, even when its mysteries are unsettling.

This is not constant horror and not a uniformly bleak world. Quiet beauty, shelter, warmth and ordinary life are essential contrasts to the strange elements.

## Emotional balance

- **Dark:** deep values, shaded spaces, ancient materials and controlled visibility.
- **Soothing:** soft transitions, restrained contrast, gentle environmental motion and places that feel safe to pause.
- **Uncanny:** small inconsistencies, unfamiliar silhouettes, strange negative space and details that do not immediately explain themselves.
- **Comfortable:** readable navigation, visual rest areas, warm accents, calm pacing and no reliance on relentless threat cues.

The uncanny quality should usually be subtle. Avoid turning every tree, sound, prop or shadow into a jump-scare signal.

## Forest palette

- Deep pine and blue-green foliage.
- Muted slate, mist grey and cool stone.
- Weathered brown timber and dark earth.
- Sparse, restrained amber light for visual warmth.
- Occasional pale green-grey emissive accents, used sparingly.

Warm light should feel like a small invitation inside a cool environment, not a bright fantasy theme-park glow.

## Lighting and atmosphere

- Prefer soft cool ambient illumination with selective warm practical lights.
- Use fog to create depth and soften distant silhouettes; do not obscure the path or important clues.
- Keep the brightest elements intentional: a landmark, a safe point, a readable clue or a meaningful light source.
- Shadows should create composition and depth, not make navigation frustrating.
- Avoid excessive bloom, saturated neon, hard colour grading and constant high-contrast horror lighting.

## Environment design

- Trees should have varied silhouettes, spacing and canopy shapes rather than repeating identical spheres. The current prototype now varies canopy proportions, tilt, height and muted leaf tone per tree without adding extra canopy draw calls.
- Landmarks should be readable from a distance but reveal detail as the player approaches.
- Use ancient stone, weathered timber, worn paths and practical objects to imply history.
- Environmental movement should be slow and varied: wind in foliage, drifting motes, subtle cloth or hanging objects.
- Do not add visual details that accidentally establish new lore. A decorative object is not automatically a clue.

## World contrast

Edrath is a functioning kingdom. Its visual identity must include inhabited, maintained and comfortable places as well as ancient, strange and decayed ones. Do not make every settlement look abandoned or every interior oppressive.

## Mobile constraints

- Prefer composition, material response, silhouettes and restrained fog over expensive post-processing.
- Keep dynamic lights few and disable shadows on decorative lights unless profiling proves they are affordable.
- Effects must have scalable density and remain readable on the minimum target Android device.
- Test fog, transparency, particles and lighting on real hardware before treating the look as approved.

## Current prototype application

The forest source now experiments with cool ambient colour, low-density fog, a restrained warm waylight and a small number of low-cost emissive drifting motes. These are first-pass placeholders, not a final visual target. Their density, visibility and performance require Godot runtime and Android testing.

## Approval rule

The project owner's forthcoming gameplay/environment video is the next visual reference for judging scale, comfort, colour balance, camera height and environmental density. Do not lock final art assets or aggressively alter the palette before reviewing that reference.
