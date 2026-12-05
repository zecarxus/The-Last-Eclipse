#!/usr/bin/env python3
"""Lightweight repository integrity checks; Godot remains the GDScript parser."""
from pathlib import Path
import re
import sys

ROOT = Path(__file__).resolve().parents[1]
errors = []

def require_file(relative: str, source: str) -> None:
    if not (ROOT / relative).is_file():
        errors.append(f"{source}: missing referenced file {relative}")

project = (ROOT / "project.godot").read_text(encoding="utf-8")
main_scene = re.search(r'^run/main_scene="res://([^"]+)"', project, re.MULTILINE)
if not main_scene:
    errors.append("project.godot: run/main_scene is missing or malformed")
else:
    require_file(main_scene.group(1), "project.godot")

for script in (ROOT / "scripts").glob("*.gd"):
    content = script.read_text(encoding="utf-8")
    for path in re.findall(r'res://([A-Za-z0-9_./-]+)', content):
        require_file(path, str(script.relative_to(ROOT)))

for scene in (ROOT / "scenes").glob("*.tscn"):
    content = scene.read_text(encoding="utf-8")
    for path in re.findall(r'path="res://([^"]+)"', content):
        require_file(path, str(scene.relative_to(ROOT)))

for relative in ("README.md", "docs/FOREST_TESTING_CHECKLIST.md"):
    content = (ROOT / relative).read_text(encoding="utf-8")
    if r"\n" in content:
        errors.append(f"{relative}: contains a literal escaped newline; use a real line break")

if errors:
    print("Repository integrity checks failed:")
    for error in errors:
        print(f" - {error}")
    sys.exit(1)

print("Repository integrity checks passed.")
