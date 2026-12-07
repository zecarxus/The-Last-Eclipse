# RenderProbe r2 — isolated 3D diagnostic (Godot 4.4.1, Android ARM64)

Purpose: decide whether a flat-grey 3D view comes from the **Android renderer / export /
device** or from the **actual game scene**.

## 0. Status — read this first

| Question | Answer |
|---|---|
| Parsed by Godot 4.4.1? | **No.** Not done. |
| Run in Godot (headless or desktop)? | **No.** |
| Rendered on desktop? | **No.** |
| Exported into an APK? | **No.** The APK that was inspected is the older grey build and contains no probe. |
| Tested on the Samsung Galaxy A04s? | **No.** |

What *was* done: static review, a heuristic cross-reference lint, a geometric self-check of the
winding (`verify_winding.py`), reading the game sources, inspecting the grey APK, and checking
APIs against Godot documentation (see §8). Expect that the first real parse may need a small
fix. Report any parser error verbatim.

## 1. Files (all new; no existing file is modified)

```
diagnostics/render_probe.tscn                  entry scene (Node3D + script)
diagnostics/render_probe.gd                    the probe
diagnostics/README_RENDER_PROBE.md             this file
diagnostics/AUDIT_ANDROID_GREY_SCREEN.md       evidence-scoped audit
diagnostics/verify_winding.py                  optional geometric checker (needs numpy)
diagnostics/PROPOSED_terrain_winding_fix.patch optional, UNAPPLIED, gated on stage 8 (see audit §6)
```

## 2. Integration

1. Create a throwaway branch from the **live** `build/android-debug-apk` HEAD (this contribution
   was prepared without seeing that branch). Copy the `diagnostics/` folder in as-is.
2. **Real Godot parse check first** (cheap, no phone): add the CI steps in §6 or run the same
   commands locally. A pass proves *parse + headless start-up without script errors*, nothing about
   rendering.
3. Make it the start scene, one line in `project.godot` under `[application]`:

   ```
   run/main_scene="res://diagnostics/render_probe.tscn"
   ```

   Desktop alternative with no edit: `godot --path . res://diagnostics/render_probe.tscn`.
4. Check the export preset does not exclude the folder. The grey APK contained scenes nothing
   references, which *suggests* "export all resources", but the preset was not seen. If you use a
   resource filter, add `diagnostics/*`. If stage 9 says it cannot load `res://scenes/main.tscn`,
   that is a filter problem.
5. Export a debug APK with the **same preset, templates and signing** as the grey build. Do not
   change renderer or architecture for this run.
6. Revert the `run/main_scene` line afterwards. The probe and the game share no code.

## 3. Using it

Landscape UI. Top panel: stage title, **SHOULD SEE**, **IF WRONG**, live readout. Bottom bar:
`< Prev` `Next >` `Looks OK` `Looks BAD` `Copy report` `Hide/Show text`.

Two reference aids so "nothing drawn" cannot be mistaken for "something grey":

- A **red/green/blue strip** along the left edge, drawn by the 2D canvas. Strip visible ⇒ the probe
  is running and 2D works.
- The readout prints **measured framebuffer pixels** (`#RRGGBB` at five points, ~1.5 s refresh).
  `#FF00FF` = the probe's clear colour reached the screen. `#4D4D4D` = Godot's default clear grey.
  If the readback is blank on this device it says so; judge by eye instead.

Go through stages 0 → 9. Press **Looks OK / Looks BAD** according to what is actually on screen.
Stop at the first BAD, press **Copy report**, and paste it back. The report is also printed to the
log, and the readout line after copying says whether the clipboard read-back matched and where the
file was written.

## 4. Stages — each adds exactly one thing

| Stage | Adds | First BAD here implies |
|---|---|---|
| 0 | Unshaded geometry, no light, no environment | 3D pass / camera / viewport / driver / export |
| 1 | `DirectionalLight3D` | lit shader path |
| 2 | `WorldEnvironment`, solid background, ambient | environment not applied |
| 3 | `ProceduralSkyMaterial` (`BG_SKY`) | sky path |
| 4 | Fog (exact game values) | fog |
| 5 | Filmic tonemap | tonemap |
| 6 | Directional shadows | shadow pass |
| 7 | Game's exact sky/fog/ambient/sun/tonemap/shadows on **bright** geometry | game's environment values |
| 8 | Four terrain patches: winding + collision | reproduces/refutes C1 and H5 on-device |
| 9 | The real `res://scenes/main.tscn`, unmodified, with reversible toggles | see §5 |

Stage 8 patches (each 6×6, same bumpy grid, sky background; a white ball drops on each):

| Post colour | Patch | Visual expectation *if the winding analysis is right* | Ball expectation *if one-sided collision is right* |
|---|---|---|---|
| RED | project vertex order, cull ON | **invisible** from above (sky shows through) | falls |
| GREEN | reversed order | visible | holds |
| BLUE | project order, **cull OFF** | visible (back faces drawn) | **falls** — culling is a rendering flag and does not change collision |
| YELLOW | project order, `backface_collision = true` | invisible | holds |

These are expectations under hypotheses, not results. The ball verdict **latches** at 2.5 s
(`FELL THROUGH` if y < −1.0, else `HELD`) so a ball that later rolls off a patch edge cannot flip it.

## 5. Stage 9 — the real game inside the probe

Before instantiating the game the probe **removes its own camera, sun and environment from the
tree**, so only the game's own can exist. The readout then **counts** `Camera3D`,
`WorldEnvironment`, `DirectionalLight3D` in the tree (source reading predicts **1 / 1 / 1**; more
means a second camera/environment/sun exists), confirms the `NetworkSession` autoload is present,
and shows the active camera path, player position, **analytic terrain height under the player**
(`main.gd::_terrain_height`), `player.y − terrain.y`, `on_floor`, environment values and
`render_info`.

Toggles are **reversible**: state is derived each time from *(flags, captured originals)*, so
**Reset toggles** restores the shipped values. Originals captured at entry: environment
background mode/colour, fog, tonemap, ambient colour/energy; sun energy/shadow; each terrain
material's original `cull_mode`; the player's original physics-processing flag. Only in-memory
instances are touched. No code path saves a resource or writes under `res://`. The one file the
probe writes is `user://render_probe_report.txt`.

| Toggle | Effect | If the world appears when switched, it suggests |
|---|---|---|
| Clear magenta | magenta vs project default clear colour | whether grey is the engine clear colour |
| Fog | environment fog on/off | fog path |
| Filmic | Filmic vs Linear | tonemap path |
| Sky | game sky vs solid blue background | sky path |
| Shadows | directional shadows on/off | shadow pass |
| Terrain backface cull | `CULL_BACK` vs `CULL_DISABLED` on both terrain materials | terrain winding (audit C1) |
| Brighten | ambient 1.5 white, sun 3.0 | scene renders but is too dark |
| Freeze player | stops the player's physics processing (movement **and** look) | keeps the view at spawn if it was falling |
| Respawn player | back to spawn (terrain height + 1.0 at x=0, z=5) | recover after a fall |

Behaviours of the real game inside the probe, from reading its source:

- Touches in the lower-left start the game's MOVE stick (it reads raw touches), even over probe
  buttons.
- Android **Back** triggers the game's own pause menu. The game's **Restart** button calls
  `reload_current_scene()`, which reloads **the probe**, not the game.
- The game only persists `user://settings.cfg` when the player changes a setting; the probe does
  not touch it. `InputMap` actions the game adds persist after leaving stage 9 (harmless).
- `NetworkSession`'s `_ready` only connects signals; no network session starts by itself.

## 6. Real parse/run evidence via CI (recommended)

Add these two steps to the existing `import-and-smoke-test` job (after "Import project and parse
scripts"). They are **expected** to work with `godot-ci:4.4.1` but have not been run:

```yaml
      - name: Parse render probe (GDScript syntax check)
        run: godot --headless --path . --check-only --script res://diagnostics/render_probe.gd

      - name: Launch render probe briefly (headless, dummy renderer)
        run: godot --headless --path . res://diagnostics/render_probe.tscn --quit-after 5
```

A pass means: it parses, and it constructs stage 0 and survives start-up under the dummy renderer.
It does **not** prove rendering, the framebuffer readback, or any device behaviour. A failure
message is exactly the evidence needed for the next revision. The workflow's `on:` triggers cover
only `main` and two prototype branches, so on the Android branch use **Run workflow**
(`workflow_dispatch`).

## 7. Reading the outcome

| Observation | Conclusion it supports |
|---|---|
| Stage 0 BAD (strip visible, no 3D shapes) | renderer/export/driver level; the game scene is not the primary cause. Collect the system-info block and logcat. |
| Stage 0 OK, stage N BAD (N = 1…6) | that Compatibility feature fails on this device |
| Stages 0-7 OK, stage 9 magenta/grey | renderer is fine; fault is in the game scene or its start-up. Use toggles and logcat. |
| Stage 8: RED invisible, GREEN visible | winding analysis reproduced on-device → patch is justified (audit §6) |
| Stage 8: RED/BLUE balls `FELL THROUGH`, GREEN/YELLOW `HELD` | one-sided collision reproduced |
| Stage 9: counts ≠ 1/1/1 | a second camera/environment/sun exists |
| Stage 9: world appears after one toggle | that feature is the culprit in the real scene |

None of these rows is a result; they are how to read one.

## 8. Verification record (honest)

| Item | Status | Basis |
|---|---|---|
| Front face = clockwise | verified (docs + one observed case + model) | ArrayMesh/SurfaceTool docs; godot-docs #10757 triangle; `verify_winding.py`. Maintainer reply to #10757 not retrieved. **Stage 8 on-device is decisive.** |
| `Viewport.get_render_info(type, info)`, `RENDER_INFO_TYPE_VISIBLE`, `RENDER_INFO_OBJECTS/PRIMITIVES/DRAW_CALLS_IN_FRAME` | verified in 4.3 class docs (4.1 earlier); **4.4 page not directly retrieved** | docs. Docs describe "primitives" as *vertices*, so the label now says vertices. Whether the Compatibility backend reports non-zero is not documented → readout says 0 may mean unreported. |
| `ConcavePolygonShape3D.backface_collision` default false, "only along the face normals" | verified | docs 4.1–4.3 and latest |
| Compatibility supports fog and tonemapping | verified | official 4.4 renderer comparison |
| `DisplayServer.clipboard_set/get`, `has_feature(FEATURE_CLIPBOARD)` | exist (4.x docs); **Android behaviour unconfirmed** | probe checks the feature and **reads the clipboard back** |
| `RenderingServer.set_default_clear_color` | exists in Godot 4 (community usage; class page not retrievable). One 4.2.1 forum report of odd behaviour in a different (window letterbox) scenario | probe **reads framebuffer pixels** to confirm the effect |
| `RenderingServer.get_video_adapter_*`, `get_rendering_device`, `get_current_rendering_method`, `get_current_rendering_driver_name` | **not verified against the 4.4 class reference** | called **dynamically** after `has_method`; prints "(not present)" instead of breaking the script |
| `Environment`/`ProceduralSkyMaterial`/light property names that also appear in `main.gd` | used by a script the repo's CI records as importing on 4.4.1 | repo CI record, not independently verified |
| Other engine calls (`Basis.looking_at`, `Mesh.create_trimesh_shape`, `Node.find_children`, `HFlowContainer`, …) | from author knowledge, not re-checked this session | unverified until a real parse |
| Code-built nodes have no `owner` | `find_children(..., owned = false)` is passed everywhere | API default is `owned = true` |
| Android `user://` location | **not verified** | probe prints `OS.get_user_data_dir()` and the globalised report path |

## 9. Change log r1 → r2

**Bugs in r1, fixed**

- Stage 8 added a **second sun and second `WorldEnvironment`** (geometry builder and the generic path
  both added them). Now added exactly once.
- Ball verdict was un-latched and could report a roll-off as "fell through". Now latched at 2.5 s with
  a stored minimum Y.
- Stage 8 gave no expectation for the culling-disabled patch's ball and implied culling affects
  collision. Clarified; added a fourth patch (`backface_collision = true`).
- Stage 9 left the probe camera in the tree (a second `Camera3D`, though not current). It is now
  removed, and cameras/environments/suns are counted at runtime.
- Toggles were not fully reversible (assumed `CULL_BACK`, physics-processing `true`, never restored
  `background_color`). All originals are captured; added **Reset toggles**.
- Clipboard success was assumed; now read back. File path was unclear; now reported.
- "primitives" was mislabelled; now "vertices".
- Probe set a global clear colour and never restored it; `_exit_tree` restores it.
- GPU/driver calls were hard dependencies; now guarded dynamic calls.

**Added**

- 2D reference strip; framebuffer pixel readout; stage 7 values compared against `main.gd`; extra
  system info (architecture, ETC2 setting, debug build, clipboard feature, user dir).
- `verify_winding.py` (parses real sources; reports the game, asserts only the probe).
- `PROPOSED_terrain_winding_fix.patch` (unapplied).

**Audit corrected**

- Old ZIP snapshot vs live branch vs APK now kept separate; the claim that no export config existed is
  scoped to the snapshots; unverified statement about the exporter refusing without ETC2 removed;
  Compatibility fog/tonemap documented as supported; H2 narrowed by the APK evidence.

## 10. Explicitly untested

- Any Godot parse of `render_probe.gd` (including the typed-array literal assignments and
  dynamic-call code paths).
- Any execution of the probe, headless or with a window.
- Desktop rendering of any stage.
- APK export including `diagnostics/`; the preset's resource filters.
- Any run on the Galaxy A04s; GPU/driver identity; whether GLES 3.0+ is provided as required.
- Whether framebuffer read-back, `set_default_clear_color`, clipboard or file writing work in the
  Compatibility renderer on Android.
- That the game scene instantiates under the probe as source reading predicts (1/1/1 counts, no
  conflicts).
- That the APK's packaged scripts equal the source supplied (not decompressible here).
- Everything about branch `build/android-debug-apk` (never supplied).
- Whether the terrain winding is the cause of anything on the device.

## 11. Removing it

Revert the `run/main_scene` line and delete `diagnostics/`. Nothing else references it.
