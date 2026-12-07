# The Last Eclipse

A private, six-player dark-fantasy co-op adventure for Android, built in stages.

## New contributor? Start here

**Read [the Master Project Handoff](docs/MASTER_HANDOFF.md) first.** It records the owner's requests, game concept, creative constraints, implementation status, known limitations, recent commits and next actions. If the owner asks you to “check the repo” or “continue”, read it before asking for context.

The repository is the shared source of truth. The handoff is updated after meaningful work; specialist documents below remain authoritative for their subjects.

## Project documents

- [Master Project Handoff](docs/MASTER_HANDOFF.md) — cross-chat memory, owner requests, decisions, current status and continuation instructions.
- [Game Design Document](docs/GAME_DESIGN.md) — concept, player experience, gameplay loop, world, multiplayer and audio direction.
- [Story Bible](docs/STORY_BIBLE.md) — Edrath, the Presence, factions, history, prophecy, Chapter One and quest concepts.
- [World Atlas](docs/WORLD_ATLAS.md) — regional geography, terrain logic and connected routes (provisional planning atlas).
- [Chapter One Forest Blockout](docs/CHAPTER_ONE_BLOCKOUT.md) — source-coordinate-based forest routes, terrain zones, sightlines and blockout acceptance tests.
- [Main Story Framework](docs/MAIN_STORY_FRAMEWORK.md) — continuing story proposal and flying-lighthouse controls.
- [Technical Architecture](docs/TECHNICAL_ARCHITECTURE.md) — Godot structure, rendering, networking, chat, voice, mobile and privacy constraints.
- [Development Roadmap](docs/DEVELOPMENT_ROADMAP.md) — staged milestones and acceptance criteria.
- [Forest Slice Guide](docs/FOREST_SLICE.md) — current prototype controls, scope and limitations.
- [Visual Direction](docs/VISUAL_DIRECTION.md) — dark, soothing, uncanny and comfortable art-direction guidance.
- [Character Presence](docs/CHARACTER_PRESENCE.md) — character prototype status and knight-model rework requirements.
- [Owner-Directed Rework](docs/OWNER_DIRECTED_REWORK.md) — approved priorities and acceptance criteria for character, mobile controls, forest, reunion camp, NPCs and covert Edrath entry.
- [Forest Testing Checklist](docs/FOREST_TESTING_CHECKLIST.md) — automated CI, editor, desktop, Android and performance checks.
- [Android Export](docs/ANDROID_EXPORT.md) — APK prerequisites and blockers.
- [AI Collaboration Protocol](docs/AI_COLLABORATION.md) — contributor workflow.
- [COLLAB.md](COLLAB.md) — quick-start instructions for any AI or human joining the workspace.
- [COLLAB_LOG.md](COLLAB_LOG.md) — append-only handoff log for reviews, findings and next actions.

## Technology direction

- **Engine:** Godot 4.4.1 stable
- **Primary language:** GDScript
- **Platform target:** Android first
- **Networking:** Godot high-level multiplayer API / ENet is the initial candidate for private sessions of up to six players; validate before production commitment.
- **Rust:** not part of the first prototype. Evaluate only if profiling identifies a specific performance-critical need.

## Current strategic priority

**Current focus: upgrade the playable slice to the owner's intended quality.** The owner confirms the grey-screen issue is fixed on the Samsung Galaxy A04s. Priorities are a knight-like character and controller-inspired mobile HUD, a larger Blender-authored forest, reunion-triggered portable camp, stronger NPCs and a quest-gated covert entry into Edrath. See `docs/OWNER_DIRECTED_REWORK.md` and `docs/MASTER_HANDOFF.md`.

## Current implementation status

`main` is now the canonical project branch and contains the current validated Android build baseline, Edrath north-ward blockout, Blender asset-generator foundation, Android export workflow, rendering fixes and latest project documentation. `build/android-debug-apk` is retained as the single safety/staging branch at the promotion checkpoint. Source implementations include forest exploration, the flying-lighthouse/pilot prototype, the northern approach and first Edrath street/district greyboxes, plus an initial ENet and text-chat foundation. These remain subject to visual, device and multiplayer runtime acceptance.

GitHub Actions validates repository integrity and headless Godot 4.4.1 import/scene startup. The promotion checkpoint passed Godot validation (Actions run #557). CI does not replace device acceptance. Future accepted work should target `main`; use `build/android-debug-apk` as the one retained safety/staging branch.

**Android build status:** the owner has confirmed that the grey-screen issue is fixed on the Samsung Galaxy A04s (2026-12-07), following Claude's correction. Older grey-screen notes are historical and superseded. Preserve the working render baseline and repeat device checks after significant art/input changes. The next Android acceptance work is the knight-like character, controller-inspired touch HUD, expanded Blender-authored forest, improved NPCs and covert Edrath entry.

## Audio and licensing

Owner-supplied soundtrack references are mood placeholders only. No copyrighted music recordings are bundled. Obtain game-use rights or use original/licensed alternatives before distribution.
