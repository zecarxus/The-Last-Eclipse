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


## Owner-directed visual upgrade — 2026-12-07

The current procedural forest and primitive structures are only blockout material. The owner wants a substantially richer authored 3D presentation, using Blender as the primary modelling workflow and reusable GLB assets in Godot. This is a production direction, not a claim that the assets have already been created.

### Forest scale and composition
- Make the forest a genuinely large explorable region with much greater tree density and varied species/age/silhouette. Avoid repeating identical tree meshes in visible patterns.
- Layer canopy, understory, roots, ferns, shrubs, fallen trunks, moss, stones, streams, old paths and ruins. Use clearings and sightlines to preserve orientation and landmark readability.
- Use enormous old trees and moss-covered gothic structures as scale anchors. Let the forest feel deep and inhabited by natural history, not like a small clearing surrounded by repeated props.
- Preserve the cobalt moonlight, blue-grey atmosphere, luminous water/lantern details and small warm-light pockets. Do not turn the scene into generic high-contrast horror.

### Authored structures and asset workflow
- Model modular buildings, stonework, timber details, props and selected natural assets in Blender.
- Export reusable GLB assets with consistent scale/origins, sensible material slots and collision handled deliberately in Godot.
- Build landmarks with distinct silhouettes and readable approach views. Replace greybox assets in batches only after import and target-device checks.
- Use scalable LOD/visibility and shared materials where useful; quality should come from authored art, composition and materials, not indiscriminate mesh density.

### Character and NPC visual language
- Player character target: a grounded fantasy knight/adventurer with proper humanoid anatomy, layered armour/clothing and readable equipment. Avoid the current robotic primitive mannequin.
- Edrath guards and soldiers should have coherent knightly armour and faction variation. Civilians, scholars and merchants need distinct clothing and posture.
- Mix face-visible NPCs with helmeted, hooded and masked figures. Faces must be selected for character/context, not randomly applied to every NPC.
- Downloaded models/faces require a recorded licence and attribution; "free download" alone is not a usage licence.

### Mobile visual acceptance
Every major asset batch must be checked in Godot and on the Samsung Galaxy A04s for scale, normals, materials, collision, visibility, draw calls, memory, frame pacing and thermal behaviour. The owner has confirmed the grey-screen issue is fixed; preserve that baseline while increasing visual quality.


## Owner visual rejection and reset — 2026-12-08

The owner tested the build and explicitly rejected its current look: cube-like primitives, lifeless placeholder NPCs, odd scene composition and colours that do not match the supplied videos. This is a production-art rejection, not a request for more random decorative geometry.

The current scene is still a prototype. The previous cobalt palette experiment is not considered successful merely because the source contains blue fog and blue materials. Evaluate the whole frame: natural material response, light direction, contrast, scale, silhouette hierarchy, terrain composition, foliage layering, water, architecture and focal points.

### Target visual language
- Deep cobalt / blue-violet night ambience, without tinting every surface blue.
- Enormous old trees with irregular trunks, roots, branches and varied canopies.
- Layered forest floor, moss, ferns, shrubs, fallen timber, rocks and natural stream banks.
- Moss-covered gothic stonework and ancient architecture integrated into actual elevated terrain.
- Luminous water and restrained blue-white lantern light.
- Small warm firelight pockets and lived-in details to make the world feel safe enough to explore.
- Strong sense of scale, naturalistic lighting and readable silhouettes.
- Beautifully uncanny, dark and soothing; avoid generic neon fantasy, oversaturated glow and constant horror contrast.

### Production rule
No more primitive cubes/mannequins may be presented as final character or environment art. Greybox geometry is allowed only when clearly labelled and used for scale/layout validation. Each art pass must replace a meaningful focal asset, not simply add more props. Blender-generated or downloaded assets need actual source/licence checks, scale/material/collision review and Godot import verification. The assistant environment currently has no Blender runtime, so scripts are not evidence of generated GLB output.


## Forest floor layering — 2026-12-08

A first low-cost understory layer now places 96 fern clumps and 72 stones through two static MultiMeshes. Placement is deterministic and keeps clear of authored routes, the western stream corridor and key story anchors. This is a restrained composition pass, not a dense foliage solution; rendered scale, placement and mobile performance remain unapproved until editor/device review.
