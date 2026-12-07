# Forest Expansion Implementation — 2026-12-07

**Branch:** `world/forest-expansion-2026-12-07`  
**Base:** current canonical `main` at `d452c6ee27bd8dd751660e64298b843341a13750`  
**Status:** First source implementation committed; automated validation pending. This is a greybox/environment-density pass, not final authored Blender art or visual acceptance.

## Scope implemented

- Expanded the forest terrain mesh from a 90 × 90 footprint to a 136 × 136 footprint.
- Increased terrain grid resolution from 40 × 40 to 64 × 64 cells.
- Added low-amplitude, deterministic layered elevation variation while preserving the existing ridge, camp bowl and western stream depression.
- Added `scripts/forest_expansion.gd`, integrated into the main forest scene after the original story-anchor tree line.
- Added 164 outer-woodland trees in deterministic radial clusters. Trunks and two canopy families are rendered through MultiMesh batches; trunks retain individual static collision.
- Added batched moss/ground-cover, fern-like understory and rock scatter, with clearance around the authored trail corridors.
- Added two distant, non-story-critical waystones to help the expanded region read as a place with older routes and history.
- Added the expansion branch to the Godot validation workflow's push and pull-request filters.

## Preserved

- Existing player spawn, camp anchor, clue anchors, watchtower, stairwell, caravan and crew-search coordinates.
- Existing forest trail network and northern-approach integration.
- Existing rendering safety code and confirmed Android grey-screen fix.
- Existing story and quest progression. The new waystones are environmental landmarks only; they do not resolve or add canon about the Presence.

## Technical notes and limits

- This pass extends the existing generated terrain; it does not replace the forest with a final sculpted landscape.
- Outer trees use static batched visuals rather than individual wind-sway nodes. The original inner forest trees retain their existing sway.
- The outer woodland tree trunks have collision. Moss, ferns and decorative rocks are visual-only.
- The forest remains a greybox/procedural environment. No Blender-generated assets are claimed.
- The larger terrain and additional collision objects may affect frame pacing, memory and heat on the Samsung Galaxy A04s. Headless CI cannot establish visual quality or device performance.
- Terrain edge concealment, stream continuation, final trail dressing, tree species diversity and distant skyline still need visual review and later authored asset replacement.

## Validation status

- [ ] Godot 4.4.1 import and script parse
- [ ] Main forest scene headless startup
- [ ] Northern approach preview startup
- [ ] Android debug export
- [ ] Samsung Galaxy A04s visual and performance test
- [ ] Six-player group navigation review

## Next map tasks

1. Validate the new script in Godot CI and fix any parser/runtime errors.
2. Inspect the expanded terrain and outer woodland in an actual scene screenshot/device build.
3. Add a clear secondary route/landmark loop only after checking the existing trail network in the expanded footprint.
4. Replace selected procedural tree, rock and waystone meshes with licensed/original Blender GLBs as Claude's model work permits.
5. Profile draw calls, collision count, frame pacing and thermal behaviour on the target phone.
