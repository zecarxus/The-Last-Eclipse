# Android Export — Build Contract

**Project engine:** Godot 4.4.1 stable  
**Primary test device:** Samsung Galaxy A04s  
**Current status:** Android ARM64 debug preset and CI export workflow are staged on `build/android-debug-apk`. The first CI export is the next verification gate; no APK is yet confirmed.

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

- [x] Add an Android ARM64 debug preset (`export_presets.cfg`); verify it with Godot 4.4.1 CI export.
- [x] Pin the Godot 4.4.1 documented Android SDK / NDK / CMake package set in CI.
- [x] Add a manual-dispatch Android debug-export workflow (also runs on pushes to its working branch).
- [ ] Produce and inspect the first APK artifact; validate the workflow and artifact before requesting phone testing.
- [ ] Install and launch it on the Samsung Galaxy A04s.
- [ ] Record startup, touch input, visual readability, frame pacing and thermal observations.

## References

- [Godot 4.4 — Exporting for Android](https://docs.godotengine.org/en/4.4/tutorials/export/exporting_for_android.html)
- [Godot — Exporting projects](https://docs.godotengine.org/en/4.4/tutorials/export/exporting_projects.html)

The Godot documentation states that Android exports require OpenJDK 17, Android SDK setup and matching export templates. The project should not claim an APK milestone until the above checks have actually passed.
