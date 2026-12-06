# Visual Direction — Dark, Soothing, Uncanny

**Status:** Art-direction guidance for the current forest prototype. This is visual guidance, not new story canon.

## Core feeling

The Last Eclipse should feel **dark, soothing, uncanny and comfortable**. The player should want to remain in the world and explore, even when its mysteries are unsettling.

This is not constant horror and not a uniformly bleak world. Quiet beauty, shelter, warmth and ordinary life are essential contrasts to the strange elements.

## Emotional balance

- **Dark:** deep values, shaded spaces, ancient materials and controlled visibility.
- **Soothing:** soft transitions, restrained contrast, gentle environmental motion and places that feel safe to pause.
- **Uncanny:** small inconsistencies, unfamiliar silhouettes, strange negative space and details that do not immediately explain themselves.
- **Comfortable:** readable navigation, visual rest areas, warm accents, calm pacing and no reliance on relentless threat cues.

The uncanny quality should usually be subtle. Avoid turning every tree, sound, prop or shadow into a jump-scare signal.

## Forest palette

- Deep pine foliage with a stronger moonlit cobalt / blue-violet influence in the night atmosphere.
- Cool slate, blue-grey mist and moonlit stone; keep local materials distinct rather than tinting everything the same blue.
- Weathered brown timber and dark earth.
- Sparse, restrained amber light for visual warmth.
- Occasional pale green-grey emissive accents, used sparingly.

Warm light should feel like a small invitation inside a cool environment, not a bright fantasy theme-park glow.

## Lighting and atmosphere

- Prefer soft cool ambient illumination with selective warm practical lights.
- Use fog to create depth and soften distant silhouettes; do not obscure the path or important clues.
- Keep the brightest elements intentional: a landmark, a safe point, a readable clue or a meaningful light source.
- Shadows should create composition and depth, not make navigation frustrating.
- The supplied visual reference uses saturated cobalt moonlight and luminous blue accents. Borrow its night-time colour contrast, but avoid excessive bloom, neon surfaces, hard colour grading and constant high-contrast horror lighting.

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

After reviewing the supplied short visual-reference clip, the forest source now shifts its night atmosphere toward deeper cobalt sky tones, blue-grey fog, cooler ambient illumination and a restrained blue mote tint. The warm waylight remains as a comfort contrast. This is a small palette experiment, not a final grade or a literal recreation of the reference. Density, readability and performance require Godot runtime and Android testing.

## Approval rule

The supplied reference clip informs colour and mood only; it does not establish final world assets, architecture, camera scale or scene layout. Review the owner's forthcoming gameplay/environment capture before locking final art assets or making large-scale visual changes.


## Owner-supplied environment video — 2026-12-05

The owner shared a short, approximately 15-second visual mood reference. Preserve these observable qualities as the current target:
- deep cobalt / moonlit blue night palette;
- luminous water and lantern accents;
- enormous old trees and moss-covered gothic architecture;
- strong moonlight balanced by small pockets of warm firelight;
- an inviting, beautiful strangeness rather than uninterrupted horror.

The intended emotional result is **dark, soothing, uncanny and comfortable**: soft mist, cool muted surroundings, gentle drifting motes, quiet exploration and warm safe points inside the cool night. Treat the clip as a mood and colour reference only. Do not reproduce its exact shots, assets, composition or any embedded music.

## Music mood references

The owner has named these tracks as creative references for later scene timing and mood:
- “Brutus” — Buttress
- “Hide” — Dorian Concept
- “Around the World” — ATC
- “Resident Evil Drive” — Capcom

These are reference markers, not cleared game assets. Until an appropriate licence is obtained, use original/licensed alternatives or explicit timed placeholders in the audio cue sheet. Never bundle the recordings or assume that a reference mention grants usage rights.


## Flying-lighthouse silhouette

The opening vessel must read as a lighthouse before it reads as an aircraft:
- A tall central stone-and-metal tower with the great lantern clearly above the body.
- Four separate, readable windmill-like flight mechanisms around the upper structure. Their rotation should be slow and mechanical, with restrained brass and dark iron details.
- A broad lower deck/platform with six compact gliding boats visibly attached underneath.
- Cool moonlit metal and stone, a blue-white lantern glow and a few warm windows to make the vessel feel inhabited.

Keep the silhouette clean at a distance. Do not bury the four rotors in cables, fins or decorative machinery. The current procedural scene is a low-poly greybox for scale and composition, not the final art asset.
