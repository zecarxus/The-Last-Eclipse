# Android Export — Build Contract

**Project engine:** Godot 4.4.1 stable  
**Primary test device:** Samsung Galaxy A04s  
**Current status:** Godot 4.4.1 Android ARM64 debug APK exports and package-validates in CI. Owner installed/launched it on Samsung Galaxy A04s: MOVE/LOOK touch joysticks appear, but the 3D view is flat grey with no visible game world. Device acceptance is blocked. Diagnose rendering before adding features or calling the build playable.

## What must exist before an APK can be called ready

1. A Godot Android export preset generated and checked with Godot 4.4.1.
2. Matching Godot 4.4.1 Android export templates. Godot requires export templates that match the editor version; do not mix templates from another engine version.
3. A reproducible Android build environment with OpenJDK 17 and the Android SDK components required by the selected Godot 4.4.1 export path.
4. A successful CI export that produces a non-empty debug APK.
5. A basic artifact check confirming that the APK is a valid ZIP/APK package and includes the ARM64 native library required by the target device.
6. A manual installation and launch check on the Samsung Galaxy A04s.

## Debug build policy

- The first deliverable is a **debug APK for private device testing**, not a store release.
- Use a CI-generated temporary debug signing key if the export process requires one. Never commit a keystore, password, signing key, or export credentials.
- Keep release signing and store distribution out of this prototype milestone.
- The APK is not considered tested merely because the export command exits successfully; it must install and launch on the target phone.

## Version and toolchain guardrails

- Keep the editor, export templates and CI export binary on the same Godot 4.4.1 stable version.
- Use OpenJDK 17 for the build environment.
- Pin Android SDK package versions once the Godot 4.4.1 export preset and template requirements have been verified in CI. Do not silently upgrade the toolchain as part of a bug fix.
- Store generated APKs as workflow artifacts; do not commit binaries to the source branch.

## Current blockers

> **Current device status — 2026-12-07:** The owner has confirmed that the grey-screen issue is fixed on the Samsung Galaxy A04s. Older blocker notes below are historical. Preserve the working render/camera baseline while making further changes; every significant art/rendering change still needs a fresh device check.

- [x] Add an Android ARM64 debug preset (`export_presets.cfg`); verify it with Godot 4.4.1 CI export.
- [x] Pin the Godot 4.4.1 documented Android SDK / NDK / CMake package set in CI.
- [x] Add a manual-dispatch Android debug-export workflow (also runs on pushes to its working branch).
- [x] Produce the first APK artifact; CI export, APK ZIP integrity, and ARM64 native-library checks passed. Artifact: https://github.com/zecarxus/The-Last-Eclipse/actions/runs/47667431915/artifacts/15994908655
- [x] Owner installed/launched the APK on Samsung Galaxy A04s; the mobile MOVE/LOOK joysticks appear, but the 3D view is a flat grey screen with no visible world.
- [x] Grey-screen issue resolved according to the owner's Samsung Galaxy A04s confirmation (2026-12-07).
- [ ] Continue device acceptance for character readability, redesigned touch controls, expanded forest rendering, frame pacing and thermal behaviour.

## References

- [Godot 4.4 — Exporting for Android](https://docs.godotengine.org/en/4.4/tutorials/export/exporting_for_android.html)
- [Godot — Exporting projects](https://docs.godotengine.org/en/4.4/tutorials/export/exporting_projects.html)

The Godot documentation states that Android exports require OpenJDK 17, Android SDK setup and matching export templates. The project should not claim an APK milestone until the above checks have actually passed.


## First APK build result — 2026-12-06

- Actions run: [#47667431915](https://github.com/zecarxus/The-Last-Eclipse/actions/runs/47667431915) — success.
- Source commit: `f210c2ab0b655d72cb16f4e546624c395aaa7481`.
- Exported file: `TheLastEclipse-debug.apk`, signed with a temporary CI debug key.
- Verified: non-empty APK, ZIP integrity, ARM64 native libraries present.
- Initial artifact: [Actions run #47667431915](https://github.com/zecarxus/The-Last-Eclipse/actions/runs/47667431915/artifacts/15994908655) — 26,846,238 bytes compressed.
- Latest artifact after the clue-progression fix: [Actions run #47669322051](https://github.com/zecarxus/The-Last-Eclipse/actions/runs/47669322051/artifacts/15994994461) — 26,846,258 bytes compressed; expires 2026-12-20T15:51:46Z. This build passed Android export/package checks and the corresponding commit passed the full Godot validation workflow.
- Not verified: installation, first launch, touch input, rendering, frame rate, heat or multiplayer on physical hardware.
- The artifact archive size is not the final installed game size; measure the APK itself and installed footprint separately when downloaded.


## 2026-12-07 — Camera activation follow-up build

- Previous Android APK run #37 was tested on Samsung A04s and still showed a grey screen; terrain winding was not the root cause or at least was insufficient.
- Camera activation ordering fix: `scripts/main.gd::_build_player()` now calls `camera.make_current()` after the player is added to the scene tree. Commit: `bb85f4fad409c398b66e4a8a5769dd2bfc0e5967`.
- Android debug export run #38: https://github.com/zecarxus/The-Last-Eclipse/actions/runs/47818107558
- Matching Godot validation run #521: https://github.com/zecarxus/The-Last-Eclipse/actions/runs/47818107680
- Build is pending; no new APK artifact is available at this checkpoint. Do not ask the owner to test run #37 again. Only test the APK from run #38 once its export and artifact upload succeed.
- Grey-screen status remains OPEN until a real Samsung A04s test confirms visible world geometry and HUD.


## 2026-12-07 — Render diagnostic build notes

The active `build/android-debug-apk` branch now includes `scripts/render_safety.gd`. On Android it starts with the SAFE render profile and displays a small diagnostic overlay. Tap the on-screen **R** button to cycle through SAFE, +FOG, +SKY, +SHADOWS, FULL and DIAG. The overlay reports FPS, draw calls, object count, active camera and player/ground state. This is a diagnostic build, not the final presentation.

A new headless startup check is wired into Godot validation, but headless checks cannot prove that the GPU renders the world correctly. After CI passes, export/install the APK and send a screenshot of the overlay. If SAFE displays the world, test the other profiles one at a time; if SAFE is still grey, send the screenshot without changing profiles so the camera/player/renderer read-out is preserved. The issue is not considered fixed until the Samsung Galaxy A04s visibly renders the scene.


## Follow-up verification — 2026-12-07

- Godot validation run #530 (ID `47826940710`) **passed** on code commit `9d3a353ca46975b839c7e9d67ff730b0e4bc2847`. Repository validation, Godot 4.4.1 import/script parsing, RenderProbe parse/launch, main scene launch, the new player/camera/terrain startup check, northern approach preview, flying lighthouse preview, pilot station preview and opening-flight prototype all passed.
- Android debug APK run #42 (ID `47826940674`) **passed** on the same code commit. APK package/ARM64 library verification and artifact upload passed. Artifact ID: `16061423951`; compressed artifact size: 26,888,804 bytes; expires 2026-12-21T13:07:57Z. [Actions artifact](https://github.com/zecarxus/The-Last-Eclipse/actions/runs/47826940674/artifacts/16061423951).
- This confirms the source parses, headless startup assertions pass and a new Android ARM64 debug APK was exported. It does **not** confirm visible rendering on the Samsung Galaxy A04s. The owner must install and test this artifact; keep the grey-screen blocker open until a visible 3D frame is confirmed.


## Owner-confirmed rendering recovery — 2026-12-07

The owner has explicitly reported that Claude's correction fixed the grey-screen problem on the Samsung Galaxy A04s. Mark the grey-screen blocker resolved based on that device confirmation. Earlier entries describing the screen as grey or blocked remain as historical records and are superseded by this status. This does not mean the current placeholder art or controls are accepted as final.

Next Android acceptance focus is the new knight character, controller-inspired touch HUD, denser Blender-authored forest assets, NPCs and covert Edrath approach. Re-export and test after meaningful rendering, asset, input or scene changes. Keep the last known working APK/source state available for comparison.
