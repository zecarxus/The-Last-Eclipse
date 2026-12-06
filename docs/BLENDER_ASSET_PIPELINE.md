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
