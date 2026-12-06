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
- [Character Presence](docs/CHARACTER_PRESENCE.md) — procedural humanoid placeholder, movement response and validation plan.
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

**World atlas / geography first.** Establish the connected regions, scale, terrain, borders, routes and settlements before expanding the playable world or adding more multiplayer features. Existing networking source remains in the repository; feature expansion is paused until the map milestone. See `docs/MASTER_HANDOFF.md`.

## Current implementation status

The `main` branch contains a procedural forest prototype with an authored first-pass trail network, mobile/desktop controls, story clue progression, reunion camp and companion reveal placeholders, a chamber/caravan sequence, ENet host/join foundation and first-pass remote player transform proxies. These are source implementations; visual/editor/device and multiplayer runtime acceptance remain pending.

GitHub Actions performs headless Godot 4.4.1 project import and a brief main-scene smoke test plus repository checks. This does not prove visual correctness, Android performance, touch ergonomics or network behaviour.

**No Android APK has been produced.** The Android export preset/toolchain and a successful debug APK artifact are still blockers. Do not ask the owner to test on the Samsung Galaxy A04s until a genuine debug APK has been built and verified.

## Audio and licensing

Owner-supplied soundtrack references are mood placeholders only. No copyrighted music recordings are bundled. Obtain game-use rights or use original/licensed alternatives before distribution.
