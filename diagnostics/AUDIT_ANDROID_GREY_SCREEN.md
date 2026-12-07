# Audit r2 — Flat-grey 3D view on Samsung Galaxy A04s (SM-A047F)

**Engine:** Godot 4.4.1, Compatibility renderer, Android ARM64.
**What this document is:** static analysis of supplied files, binary inspection of the supplied
debug APK, and documentation checks. **It contains no runtime result.** Godot was not available
to the author: nothing here was parsed, run, rendered or tested by Godot, and no phone was used.

Status labels:

- **CONFIRMED (static)** — true of the supplied files/APK; independently re-checkable.
- **CONFIRMED (docs)** — established from official Godot documentation, not from running Godot.
- **HYPOTHESIS** — plausible, not demonstrated.
- **RULED OUT (static)** — the code path was read and does not do the suspected thing.
- **UNKNOWN** — the needed information was not supplied.

---

## 0. Evidence base — four different sources, kept apart

| # | Source | What it is | Verified how |
|---|---|---|---|
| S1 | `The-Last-Eclipse-main.zip` | `main` snapshot dated 2026-12-06 | extracted, read |
| S2 | `TheLastEclipse-main.zip` | **byte-identical file set to S1** | `diff -rq`: no differences |
| S3 | `The-Last-Eclipse-main_1.zip` | `main` plus a documentation-only update (5 `.md` files). `scripts/`, `scenes/`, `tools/`, CI workflow and `project.godot` are identical to S1 | `diff -rq` |
| A | `TheLastEclipse-debug.apk` | the debug build that showed the grey screen | unzipped; `project.binary`, `AndroidManifest.xml` and native lib inspected directly |
| B | branch `build/android-debug-apk` | where the export preset and CI export workflow are reported to live (docs cite HEAD `db068ae…`) | **never supplied; not seen** |

**Consequences**

- S1/S2/S3 are *not* the Android build branch. They contain **no `export_presets.cfg`** and
  `project.godot` has **no `import_etc2_astc` line**. The earlier statement that these were
  missing was true *of those snapshots only*, and is now explicitly scoped that way.
- S3's own docs state that branch B has the export preset, ARM64 target, CI export workflow,
  Compatibility renderer and ETC2/ASTC setting. **That is a report, not something this audit
  verified.** The APK (A) is the only first-hand evidence about what branch B produced.
- Nothing in S1–S3 or A is a branch-B source file. Anything about branch B's preset, workflow or
  export filters remains **UNKNOWN**.

## 1. First-hand facts from the grey APK (A)

All **CONFIRMED (static, binary inspection)**:

| Fact | Value | Why it matters |
|---|---|---|
| Project settings compiled into the APK (`assets/project.binary`) | 11 keys. `rendering/renderer/rendering_method = gl_compatibility`, `rendering/renderer/rendering_method.mobile = gl_compatibility`, `rendering/textures/vram_compression/import_etc2_astc = true`, main scene `res://scenes/main.tscn`, autoload `NetworkSession`, viewport 1280×720, stretch `canvas_items`/`expand` | The shipped build **was** configured for Compatibility with ETC2/ASTC on. This weakens "the export silently used a different renderer" (old H2). |
| Native libs | `lib/arm64-v8a/` only (`libgodot_android.so` ≈ 74.7 MB, `libc++_shared.so`) | ARM64-only, matching the device. |
| Engine | `4.4.1.stable` official, `template_debug` | Matches the target engine version. |
| Manifest | package `com.zecarxus.thelasteclipse`, v0.1.0, `minSdk 21`, `targetSdk 34`, **`glEsVersion 0x30000` required**, `debuggable=true`, `screenOrientation=0` (landscape), only `INTERNET` permission | GLES 3.0 is a hard requirement; the device must provide it (not verified here). Debuggable, so `adb run-as` is possible. |
| Manifest meta-data | `org.godotengine.rendering.method` is present with an **empty** value | Observed only. Its effect is not established here. Runtime renderer is printed by the probe. |
| Embedded command line (`assets/_cl_`) | `--xr_mode_regular --xr-mode off --fullscreen` | No renderer override is passed. |
| Packaged content | 13 scripts (`.gdc`), 7 scenes; no textures or audio | Same script and scene *sets* as S1. ETC2 is irrelevant to this content. Script **contents** could not be compared (zstd-compressed; no decompressor available). |

What A cannot tell us: the preset used, the CI workflow, the device's GPU/driver behaviour, any
runtime log, or whether the packaged scripts are byte-equivalent to S1's source.

---

## 2. The central clue: the grey is probably the engine clear colour

`project.binary` (A) confirms the project never sets `rendering/environment/defaults/default_clear_color`.
Godot's default clear colour is mid-grey 0.3/0.3/0.3 (sRGB `#4D4D4D`). The game's own sky and
ground colours are near-black navy (`main.gd:159-176`), so a correct frame would look dark blue,
not mid-grey.

**HYPOTHESIS (strong):** the screen shows the clear colour, i.e. *nothing from the 3D pass reaches
the screen.* The probe now **reads back real framebuffer pixels** and prints their hex colours, so
the device itself reports `#4D4D4D` / `#FF00FF` / something else.

---

## 3. Confirmed findings

### C1 — Both terrain meshes are wound facing DOWN (back-face culled from above) — CONFIRMED (docs + static)

| Location | Detail |
|---|---|
| `scripts/main.gd:309-320` | triangles `(a,b,c)` and `(c,b,d)`, `a=(x0,z0) b=(x0,z1) c=(x1,z0) d=(x1,z1)`, then `generate_normals()` |
| `scripts/northern_approach_preview.gd:110-111` | identical order via `_add_triangle` |

Basis (three independent supports, none of them a Godot render):

1. **Official docs** (ArrayMesh, SurfaceTool): *"Godot uses clockwise winding order for front faces of triangle primitive modes."*
2. **An observed Godot 4.4 case.** godot-docs issue #10757 (filed against 4.4 beta 4, disputing the docs) reports that the triangle `(0,2,0),(2,2,2),(0,2,2)` is **visible from above**. `verify_winding.py` shows that triangle is **clockwise on screen from above** — consistent with the documented rule; the reporter's confusion was applying the right-hand rule to the normal rather than reading on-screen winding. The maintainers' reply was not retrievable, so this rests on the report plus the model.
3. **A projection model** (`diagnostics/verify_winding.py`) that **parses the vertex order out of the real source files** and projects it through a perspective camera from four viewpoints. Result: both game terrains are **BACK-facing from above**; the reversed order is front-facing.

Consequences, in decreasing certainty:

- With the default `cull_mode = CULL_BACK`, the terrain is invisible from above.
- `generate_normals()` gives downward normals (main terrain). The approach terrain sets `Vector3.UP` normals explicitly, which does not affect culling.
- `ConcavePolygonShape3D.backface_collision` defaults to `false`; the docs say collisions then occur **"only along the face normals."** With face normals pointing down, one-sided collision from above is **expected** (see H5). Not yet observed.

**Does C1 explain the grey screen? No.** Trees, the player capsule, the bridge and landmarks are built
from primitives with correct winding. With a working camera they should still appear. C1 is a real
defect to fix; it cannot by itself explain "no characters or environment visible." (The repo's own
`ANDROID_EXPORT.md` reaches the same conclusion.)

### C2 — Headless CI proves nothing about rendering — CONFIRMED (static)

`.github/workflows/godot-validation.yml` runs `godot --headless …`, which uses a dummy renderer.
`COLLAB_LOG.md` repeatedly records "no visual inspection". Green CI says nothing about C1 or the
device symptom. Note also that `--headless --editor --path . --quit` does not reliably parse a
script nothing references; an explicit `--check-only` step is needed for new files (see README §6).

### C3 — Export configuration: partly resolved — CONFIRMED (static, via APK)

The *effective* configuration is now visible from the APK (§1). The preset file itself is still
unseen (branch B not supplied). Open points: preset resource filters (the APK contains all 7
scenes, including ones nothing references, which suggests "export all resources" — an inference,
not a reading of the preset).

---

## 4. Ruled out by reading the code (static)

| Suspect | Finding |
|---|---|
| No active camera | `main.gd:1113-1117` creates a `Camera3D`, `current = true`, under `Player/CameraPivot`, then `add_child(player)`. |
| Second camera/environment/sun | Each of `Camera3D`, `WorldEnvironment`, `DirectionalLight3D` is created exactly once in `main.gd` and once in `northern_approach_preview.gd`. The latter skips them when `embedded_region` is set; `main.gd:229-231` sets that meta **before** `add_child`. Expected 1/1/1 at runtime; the probe counts them. |
| Full-screen UI overlay painting grey | Pause, inventory, evidence and dialogue overlays are created `visible = false` (`main.gd:1310,1413,1498,1592`); shades are children of those overlays; nothing pauses at start. |
| Joystick drawing | `mobile_controls.gd` draws small circles only, `mouse_filter = IGNORE`. |
| MultiMesh vertex-colour trap | Compatibility trap, but the game sets `use_colors` before `instance_count` and colours every instance (`main.gd:412-421`, `511-545`). Affects only small accents. |
| Game rewriting its own environment later | Nothing in `main.gd`/`player_controller.gd` modifies the environment, sun or player physics-processing after `_ready` (the other `light_energy`/`shadow_enabled` hits are unrelated OmniLights). |
| Fog/tonemap "unsupported in Compatibility" | Official 4.4 renderer comparison lists both as **supported** in Compatibility (volumetric fog is not; not used). Lights per mesh limit 8; the game uses far fewer. |

---

## 5. Hypotheses (all open)

| # | Hypothesis | Support | Probe test |
|---|---|---|---|
| H1 | The 3D pass draws nothing on the device (grey = clear colour) | §2 | stage 0, stage 9; framebuffer pixel readout |
| H2 | ~~Export uses another renderer~~ **narrowed:** the APK's embedded settings say `gl_compatibility`. What remains: the device could still not actually run it as expected | §1 | system-info block prints ACTIVE method/driver/GPU |
| H3 | One Compatibility feature (sky / fog / Filmic / directional shadows) misbehaves on this GPU/driver | game uses all four | stages 1-6 add one each |
| H4 | The game's environment *values* (very dark palette) are the problem, not the renderer | palette | stage 7 (values compared line-by-line with `main.gd`) |
| H5 | One-sided trimesh collision lets the player fall through the downward-facing terrain; camera leaves the scene within ~1 s | C1 + `backface_collision=false` docs; spawn is 1.0 m above terrain, gravity 18 | stage 8 balls; stage 9 `player.y − terrain.y` |
| H6 | Start-up cost on a low-end phone (≈60k non-indexed approach vertices + trimesh collision + shadows) | weak device | stage 9 FPS (does not prove the cause of grey) |

H1 + H5 together would explain "nothing visible at all": no terrain (culled) and a camera that
has fallen out of the world.

---

## 6. Candidate fix for C1 (NOT applied, NOT device-tested)

Provided as `diagnostics/PROPOSED_terrain_winding_fix.patch` (unified diff against S3, dry-run
applied cleanly to a temp copy; repo validator passed afterwards; `verify_winding.py` then reports
both terrains FRONT-facing). It swaps vertices 2 and 3 of each triangle so the order is clockwise
from above.

**Gate:** apply only if probe stage 8 shows the RED patch invisible while GREEN is visible (or
stage 9's "Terrain backface cull" toggle makes terrain appear). It does not address H1–H4 and must
not be described as fixing the grey screen.

---

## 7. What would settle it

Run the probe on the A04s (`README_RENDER_PROBE.md`) and return the **Copy report** text, the first
stage marked BAD, and `adb logcat -s godot` from a launch of the original grey build.
