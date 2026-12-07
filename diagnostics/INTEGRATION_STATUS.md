# RenderProbe r2 — integration status

**Integration branch:** `diag/render-probe-r2-20261207`  
**Base:** live `build/android-debug-apk` branch at the time this branch was created.  
**Purpose:** isolate the Android flat-grey rendering blocker without changing gameplay source.

## Files added

Claude's six diagnostic deliverables are present under `diagnostics/`:

- `render_probe.gd`
- `render_probe.tscn`
- `README_RENDER_PROBE.md`
- `AUDIT_ANDROID_GREY_SCREEN.md`
- `verify_winding.py`
- `PROPOSED_terrain_winding_fix.patch`

The candidate terrain patch is stored as documentation only. It has **not** been applied to
`scripts/main.gd` or `scripts/northern_approach_preview.gd`.

## Live Android branch facts checked during integration

The actual `build/android-debug-apk` branch was inspected, rather than relying on the earlier ZIP
snapshots:

- `export_presets.cfg` exists.
- Android preset name: `Android`.
- `export_filter="all_resources"`.
- `include_filter=""` and `exclude_filter=""`; the diagnostics folder is not excluded.
- Android architecture: ARM64 enabled; ARMv7, x86 and x86_64 disabled.
- `project.godot` selects the Godot Compatibility renderer for desktop and mobile.
- `rendering/textures/vram_compression/import_etc2_astc=true`.
- Main scene remains `res://scenes/main.tscn` at this stage.
- The existing Android debug-export workflow is `.github/workflows/android-debug-export.yml`.

## Automated checks

The existing `Godot validation` workflow was extended on this branch with:

1. `godot --headless --path . --check-only --script res://diagnostics/render_probe.gd`
2. `godot --headless --path . res://diagnostics/render_probe.tscn --quit-after 5`

The branch was added to the workflow's push and pull-request trigger lists.

**Run #498** — https://github.com/zecarxus/The-Last-Eclipse/actions/runs/47807957057

- Repository-integrity job: **passed**.
- Godot import/parse job: **pending at container initialisation** at the time of this note.
- No Godot parse result is claimed yet.
- No APK has been exported from this branch.
- No desktop or Android rendering has been observed.
- No Samsung Galaxy A04s test has been performed.

## Static geometry check

The optional winding verifier was run against the live Android-branch terrain vertex-order snippets
and Claude's probe source. Its self-check returned **PASS**. It reports both current game terrain
meshes as back-facing from above and the probe's stage-0 floor as front-facing. This is a geometric
projection model only; it is not a Godot render and does not justify applying the candidate patch.

## Next gated steps

1. Wait for Run #498's explicit Godot parser and headless scene-launch results.
2. If either fails, capture the exact CI log and request a corrected complete file from Claude. Do
   not switch the main scene or build an APK from a known-bad probe.
3. If both pass, temporarily point `project.godot` at
   `res://diagnostics/render_probe.tscn` on this branch only.
4. Extend the Android debug-export workflow to this diagnostic branch and export the APK using the
   same Godot 4.4.1 Android preset and ARM64 configuration.
5. Have the owner test stages 0–9 on the Samsung Galaxy A04s and return the copied report plus the
   first BAD stage. Keep the original game scene setting ready to restore immediately afterwards.

A successful headless run proves only parsing and headless startup. It does not prove a visible frame
on Android or resolve the grey-screen blocker.
