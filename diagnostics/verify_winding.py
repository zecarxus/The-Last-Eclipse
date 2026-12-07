#!/usr/bin/env python3
"""Independent triangle-winding check for The Last Eclipse (optional dev tool).

Parses the vertex ORDER out of the real .gd sources (nothing is hard-coded from
memory), projects the triangles through a perspective-camera model and applies
Godot's documented rule: the FRONT face is CLOCKWISE on screen
("Godot uses clockwise winding order for front faces of triangle primitive
modes" - ArrayMesh / SurfaceTool class docs).

Cross-check of the rule against an observed Godot 4.4 result: godot-docs issue
#10757 reports the triangle (0,2,0),(2,2,2),(0,2,2) is visible from ABOVE. Step 0
shows that triangle is clockwise from above, i.e. consistent with the rule.

Usage (needs numpy):
    python3 diagnostics/verify_winding.py [--repo .]

Exit code is non-zero only if the PROBE's own geometry fails its self-check.
The game's terrain is REPORTED, never asserted, so the script stays correct if
the terrain winding is fixed later.

Limits: this is a geometric model, not a Godot render. It does not replace
stage 8 of the probe on a real device.
"""
import argparse
import re
import sys

import numpy as np

V = lambda *a: np.array(a, float)


def basis(eye, target, up):
    z = eye - target
    z /= np.linalg.norm(z)
    x = np.cross(up, z)
    x /= np.linalg.norm(x)
    y = np.cross(z, x)
    return x, y, z


def to_ndc(points, eye, target, up, fov=70.0):
    x, y, z = basis(eye, target, up)
    f = 1.0 / np.tan(np.radians(fov) / 2.0)
    out = []
    for p in points:
        d = p - eye
        cx, cy, cz = d @ x, d @ y, d @ z
        if cz >= 0:
            return None  # behind the camera
        out.append((f * cx / -cz, f * cy / -cz))
    return np.array(out)


def facing(tri, cam):
    n = to_ndc(tri, *cam)
    if n is None:
        return None
    area2 = (n[1, 0] - n[0, 0]) * (n[2, 1] - n[0, 1]) - (n[1, 1] - n[0, 1]) * (n[2, 0] - n[0, 0])
    return "FRONT" if area2 < 0 else "BACK"  # clockwise (negative, y-up NDC) = front


CENTER = V(0.5, 0, 0.5)
CAMS_ABOVE = {
    "top-down (screen-up=-Z)": (V(0.5, 10, 0.5), CENTER, V(0, 0, -1)),
    "top-down (screen-up=+X)": (V(0.5, 10, 0.5), CENTER, V(1, 0, 0)),
    "game-like, behind(+Z) and above": (V(0.5, 4, 6), CENTER, V(0, 1, 0)),
    "probe camera (0,3.5,10)": (V(0.5, 3.5, 10), V(0.5, 1, -2), V(0, 1, 0)),
}
CAM_BELOW = (V(0.5, -10, 0.5), CENTER, V(0, 0, -1))


def terrain_cell(height=lambda x, z: 0.0):
    return {
        "a": V(0, height(0, 0), 0),
        "b": V(0, height(0, 1), 1),
        "c": V(1, height(1, 0), 0),
        "d": V(1, height(1, 1), 1),
    }


def triangles(order, points):
    return [[points[order[i + k]] for k in range(3)] for i in range(0, len(order), 3)]


def seen(tris, cam):
    return "/".join(sorted({facing(t, cam) for t in tris} - {None}))


def summarize(label, tris):
    above = {name: seen(tris, cam) for name, cam in CAMS_ABOVE.items()}
    below = seen(tris, CAM_BELOW)
    uniform = set(above.values())
    verdict = next(iter(uniform)) if len(uniform) == 1 else "MIXED"
    print(f"{label}\n    from above: {verdict}   (from below: {below})")
    if verdict == "MIXED":
        for name, value in above.items():
            print(f"      {name}: {value}")
    return verdict


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--repo", default=".", help="repository root")
    args = parser.parse_args()
    root = args.repo.rstrip("/")
    bump = lambda x, z: 0.3 * np.sin(x * 1.1) * np.cos(z * 0.9)
    cell = terrain_cell(bump)
    failures = 0

    print("0. Convention cross-check (godot-docs #10757 triangle, observed visible from above)")
    summarize("   triangle (0,2,0),(2,2,2),(0,2,2)", [[V(0, 2, 0), V(2, 2, 2), V(0, 2, 2)]])

    print("\n1. GAME terrain meshes (reported, not asserted)")
    main_src = open(f"{root}/scripts/main.gd", encoding="utf-8").read()
    body = main_src[main_src.index("func _create_forest_terrain_mesh"):]
    body = body[: body.index("surface.generate_normals()")]
    order = re.findall(r"surface\.add_vertex\((\w)\)", body)
    print(f"   main.gd _create_forest_terrain_mesh vertex order: {order}")
    summarize("   forest terrain", triangles(order, cell))

    approach_src = open(f"{root}/scripts/northern_approach_preview.gd", encoding="utf-8").read()
    chunk = approach_src[approach_src.index("for zi in range(z_count)"):][:900]
    calls = re.findall(r"_add_triangle\(surface, (\w), (\w), (\w)\)", chunk)
    order2 = [v for t in calls for v in t]
    print(f"   northern_approach_preview.gd vertex order: {order2}")
    summarize("   approach terrain", triangles(order2, cell))

    print("\n2. PROBE geometry (asserted)")
    probe = open(f"{root}/diagnostics/render_probe.gd", encoding="utf-8").read()
    floor = probe[probe.index("func _make_checker_floor"):]
    floor = floor[: floor.index("var material := StandardMaterial3D.new()")]
    fverts = re.findall(r"_add_vertex\(surface, (p\d\d), tint\)", floor)
    fpts = {"p00": V(0, 0, 0), "p10": V(1, 0, 0), "p01": V(0, 0, 1), "p11": V(1, 0, 1)}
    got = summarize(f"   stage 0 checker floor, order {fverts}", triangles(fverts, fpts))
    if got != "FRONT":
        print("   FAIL: expected FRONT"); failures += 1

    patch = probe[probe.index("func _add_winding_patch"):]
    patch = patch[: patch.index("surface.generate_normals()")]
    reversed_order = [s.strip() for s in re.search(r"if mode == 1:\s*order = \[([^\]]+)\]", patch).group(1).split(",")]
    project_order = [s.strip() for s in re.search(r"else:\s*order = \[([^\]]+)\]", patch).group(1).split(",")]
    expectations = {
        0: ("project order, cull ON", project_order, "BACK"),
        1: ("reversed order", reversed_order, "FRONT"),
        2: ("project order, cull OFF (winding unchanged; material draws back faces)", project_order, "BACK"),
        3: ("project order, backface_collision ON (winding unchanged)", project_order, "BACK"),
    }
    for mode, (name, ord_, expected) in expectations.items():
        got = summarize(f"   stage 8 patch {mode}: {name}", triangles(ord_, cell))
        if got != expected:
            print(f"   FAIL: expected {expected}"); failures += 1

    print("\n3. Face normal derived from winding (Godot Plane(p1,p2,p3) is clockwise)")
    flat = terrain_cell()
    for name, ord_ in (("project", project_order), ("reversed", reversed_order)):
        normals = []
        for t in triangles(ord_, flat):
            n = np.cross(t[0] - t[2], t[0] - t[1])
            normals.append(tuple(float(round(v, 3)) + 0.0 for v in n / np.linalg.norm(n)))
        print(f"   {name:9s} -> {normals}")

    print("\nPROBE SELF-CHECK:", "PASS" if failures == 0 else f"{failures} FAILURE(S)")
    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main())
