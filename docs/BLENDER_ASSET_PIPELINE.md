# Blender asset pipeline — Edrath north ward

This repository includes a Blender Python generator at `tools/blender/generate_edrath_kit.py`. It creates an original low-poly kit containing a registry facade module, petition chest and lanternwright workbench, then exports one GLB.

## Requirements

- Blender 3.6 or newer with the glTF 2.0 exporter enabled (bundled in standard Blender builds).
- No third-party asset packs or add-ons are required.

## Run

From the repository root:

```bash
blender --background --python tools/blender/generate_edrath_kit.py
```

The default output is `assets/generated/edrath_north_ward_kit.glb`. To choose another output path:

```bash
blender --background --python tools/blender/generate_edrath_kit.py -- --output assets/generated/my_kit.glb
```

## Integration boundary

The generated kit is a first authored-art pass, not yet wired into the Godot scene. Import it as a reusable Godot scene, inspect scale/origins/material appearance, add or verify collision separately, then replace one greybox structure at a time. Keep the existing greybox builders available until the imported assets pass a Godot walk-through and Android performance check. The generator itself is source-controlled; this chat environment does not have Blender installed, so no `.blend` or `.glb` has been generated or runtime-verified here.

## Mobile budget

The generator uses simple low-poly meshes and a small shared material set. Before broad use, inspect triangle count, draw calls, texture memory and shadow cost in Godot. Avoid per-object real-time lights; use baked/emissive material cues where practical.


## Expanded production scope — 2026-12-07

The original Edrath north-ward kit generator is only a small pipeline proof. The owner has now directed that Blender become a core production tool for the larger forest, distinctive architecture, props and selected character/NPC assets. The existing generator does not satisfy that broader target by itself.

### Asset families to produce
1. **Forest environment:** modular tree families with varied trunks/canopies, roots, fallen trees, rocks, moss/ferns, ground details, stream banks and old-road pieces.
2. **Landmarks and architecture:** watchtower, ruins, stone monuments, underground chamber details, Edrath gate structures, modular walls, doors, windows, roofs and street fixtures.
3. **Props:** camp kit, bedrolls, packs, lanterns, tools, caravan details, market/workshop fixtures and quest objects.
4. **Characters/NPCs:** knight armour/clothing components, helmets, shields and face/head assets. Character models need rig/animation compatibility; static prop export is not a substitute for a character pipeline.

### External asset intake
- Prefer original Blender work where feasible.
- For free models from external sites, check the actual licence for commercial/game use, redistribution and modification; record creator, source URL, licence identifier, attribution text and modifications in an asset manifest.
- Prefer CC0 or licences that explicitly permit the intended use. Do not assume "free", "downloadable" or "no account required" means unrestricted.
- Avoid assets with unclear provenance or incompatible licences. Do not commit unlicensed face models or ripped game assets.

### Production gates
- Model at consistent player-relative scale with clean origins and sensible pivots.
- Keep UVs/material slots deliberate; use shared materials and texture atlases where appropriate.
- Export GLB, import in Godot, inspect normals/materials/scale, add collision and navigation intentionally, then verify in the scene.
- Use LODs/visibility ranges for large forests and distant architecture where needed.
- Record triangle counts, texture sizes, draw calls, memory and loading costs; test long-session performance on the A04s.

**Current status:** Blender is not available in this assistant execution environment. The existing generator is documented source, but no new Blender-generated .blend or .glb is claimed by this update. Claude or another contributor may supply generated assets; review their source, licence, export settings and Godot integration before accepting them.
