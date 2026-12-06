"""Generate a lightweight Edrath north-ward asset kit and export it as glTF.

Run from the repository root with Blender 3.6+:
  blender --background --python tools/blender/generate_edrath_kit.py

Optional output path:
  blender --background --python tools/blender/generate_edrath_kit.py -- --output assets/generated/edrath_north_ward_kit.glb

This script creates original low-poly geometry; it does not bundle third-party assets.
"""
import argparse
from pathlib import Path
import sys

import bpy
from mathutils import Vector


def arguments():
    argv = sys.argv
    argv = argv[argv.index("--") + 1:] if "--" in argv else []
    parser = argparse.ArgumentParser()
    parser.add_argument("--output", default="assets/generated/edrath_north_ward_kit.glb")
    return parser.parse_args(argv)


def clear_scene():
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete(use_global=False)
    for block in bpy.data.materials:
        bpy.data.materials.remove(block)


def material(name, colour, roughness=0.88, metallic=0.0):
    mat = bpy.data.materials.new(name)
    mat.diffuse_color = (*colour, 1.0)
    mat.use_nodes = True
    shader = mat.node_tree.nodes.get("Principled BSDF")
    shader.inputs["Base Color"].default_value = (*colour, 1.0)
    shader.inputs["Roughness"].default_value = roughness
    shader.inputs["Metallic"].default_value = metallic
    return mat


def box(name, location, dimensions, mat, bevel=0.035):
    bpy.ops.mesh.primitive_cube_add(size=1.0, location=location)
    obj = bpy.context.object
    obj.name = name
    obj.dimensions = dimensions
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    obj.data.materials.append(mat)
    if bevel > 0:
        modifier = obj.modifiers.new("Soft worn edges", "BEVEL")
        modifier.width = bevel
        modifier.segments = 1
        modifier.affect = "EDGES"
        obj.modifiers.new("Weighted corner normals", "WEIGHTED_NORMAL")
    return obj


def gable_roof(name, centre, width, depth, wall_top, ridge_height, mat):
    x = width * 0.5
    z = depth * 0.5
    y0 = wall_top
    y1 = ridge_height
    cx, cy, cz = centre
    verts = [
        (-x, y0, -z), (x, y0, -z), (0, y1, -z),
        (-x, y0, z), (x, y0, z), (0, y1, z),
    ]
    faces = [
        (0, 1, 2), (3, 5, 4),
        (0, 3, 4, 1), (0, 2, 5, 3),
        (1, 4, 5, 2),
    ]
    mesh = bpy.data.meshes.new(name + "Mesh")
    mesh.from_pydata(verts, [], faces)
    mesh.materials.append(mat)
    mesh.update()
    obj = bpy.data.objects.new(name, mesh)
    bpy.context.collection.objects.link(obj)
    obj.location = centre
    return obj


def build_registry_module(mats):
    parts = []
    parts.append(box("Registry_WallShell", (0, 1.45, 0), (6.0, 2.9, 5.0), mats["plaster"], 0.04))
    for x in (-2.85, 2.85):
        parts.append(box("Registry_TimberCorner", (x, 1.48, 0), (0.18, 2.95, 5.12), mats["timber"], 0.015))
    parts.append(gable_roof("Registry_GableRoof", (0, 0, 0), 6.55, 5.55, 2.9, 4.25, mats["roof"]))
    parts.append(box("Registry_RidgeBeam", (0, 4.22, 0), (6.45, 0.16, 0.2), mats["timber"], 0.015))
    parts.append(box("Registry_DoorFrame", (0, 0.92, 2.56), (1.25, 1.9, 0.18), mats["timber"], 0.02))
    parts.append(box("Registry_Door", (0, 0.86, 2.67), (0.98, 1.7, 0.12), mats["wood"], 0.025))
    parts.append(box("Registry_DoorHandle", (0.32, 0.88, 2.75), (0.07, 0.13, 0.05), mats["brass"], 0.01))
    for x in (-1.9, 1.9):
        parts.append(box("Registry_WindowFrame", (x, 1.75, 2.56), (0.98, 0.92, 0.16), mats["timber"], 0.02))
        parts.append(box("Registry_WindowPane", (x, 1.75, 2.66), (0.72, 0.66, 0.035), mats["glass"], 0.005))
        parts.append(box("Registry_WindowMullion", (x, 1.75, 2.70), (0.06, 0.7, 0.045), mats["timber"], 0.005))
    parts.append(box("Registry_Chimney", (-2.1, 4.05, -1.4), (0.72, 1.5, 0.72), mats["stone"], 0.025))
    parts.append(box("Registry_Nameboard", (0, 2.45, 2.79), (2.4, 0.36, 0.12), mats["wood"], 0.02))
    return parts


def build_petition_chest(mats):
    return [
        box("PetitionChest_Body", (8.5, 0.52, 0), (1.8, 0.9, 1.15), mats["wood"]),
        box("PetitionChest_Lid", (8.5, 1.02, 0), (1.9, 0.18, 1.23), mats["stone"]),
        box("PetitionChest_BrassBand", (8.5, 0.55, 0.6), (1.75, 0.72, 0.07), mats["brass"], 0.01),
        box("PetitionChest_CrownSeal", (8.5, 0.7, 0.65), (0.22, 0.24, 0.06), mats["brass"], 0.01),
    ]


def build_lanternwright_bench(mats):
    parts = [box("LanternwrightBench_Top", (-8.5, 1.0, 0), (3.2, 0.18, 1.25), mats["wood"])]
    for x in (-1.35, 1.35):
        for z in (-0.48, 0.48):
            parts.append(box("LanternwrightBench_Leg", (-8.5 + x, 0.48, z), (0.16, 0.95, 0.16), mats["timber"], 0.015))
    parts.extend([
        box("LanternwrightBench_ToolRack", (-8.5, 1.65, -0.48), (2.5, 1.1, 0.12), mats["stone"]),
        box("LanternwrightBench_SpareHousing", (-9.25, 1.38, 0.02), (0.48, 0.52, 0.48), mats["brass"]),
        box("LanternwrightBench_FittingsTray", (-7.9, 1.13, 0.05), (0.78, 0.08, 0.56), mats["stone"]),
    ])
    return parts


def export_glb(output_path):
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.export_scene.gltf(
        filepath=str(output_path),
        export_format="GLB",
        use_selection=True,
        export_apply=True,
        export_materials="EXPORT",
    )


def main():
    args = arguments()
    root = Path(__file__).resolve().parents[2]
    output_path = Path(args.output)
    if not output_path.is_absolute():
        output_path = root / output_path
    output_path.parent.mkdir(parents=True, exist_ok=True)

    clear_scene()
    mats = {
        "plaster": material("Edrath warm limestone plaster", (0.39, 0.35, 0.28)),
        "stone": material("Edrath worn grey stone", (0.24, 0.27, 0.29)),
        "timber": material("Edrath dark structural timber", (0.16, 0.105, 0.065)),
        "wood": material("Edrath aged oak", (0.27, 0.17, 0.095)),
        "roof": material("Edrath slate roof", (0.12, 0.15, 0.17)),
        "brass": material("Edrath aged brass", (0.43, 0.31, 0.13), 0.55, 0.45),
        "glass": material("Smoked lantern glass", (0.16, 0.22, 0.25), 0.35, 0.15),
    }
    build_registry_module(mats)
    build_petition_chest(mats)
    build_lanternwright_bench(mats)
    export_glb(output_path)
    print("Edrath asset kit exported:", output_path)


if __name__ == "__main__":
    main()
