# The New Eclipse

A private, six-player dark-fantasy co-op adventure for Android, built in stages.

## Project documents

The repository is the shared source of truth for human and AI contributors.

- [Game Design Document](docs/GAME_DESIGN.md) — concept, player experience, gameplay loop, world, multiplayer and audio direction.
- [Story Bible](docs/STORY_BIBLE.md) — Edrath, the Presence, factions, history, prophecy, Chapter One and quest concepts.
- [Technical Architecture](docs/TECHNICAL_ARCHITECTURE.md) — Godot structure, rendering, networking, chat, voice, mobile and privacy constraints.
- [Development Roadmap](docs/DEVELOPMENT_ROADMAP.md) — staged milestones and acceptance criteria.
- [Forest Slice Guide](docs/FOREST_SLICE.md) — current prototype controls, scope and limitations.
- [Visual Direction](docs/VISUAL_DIRECTION.md) — dark, soothing, uncanny and comfortable art-direction guidance.
- [Character Presence](docs/CHARACTER_PRESENCE.md) — procedural humanoid placeholder, movement response and validation plan.
- [Forest Testing Checklist](docs/FOREST_TESTING_CHECKLIST.md) — automated CI, editor, desktop, Android and performance checks.
- [Godot validation workflow](.github/workflows/godot-validation.yml) — headless project import and main-scene smoke test.
- [AI Collaboration Protocol](docs/AI_COLLABORATION.md) — contributor roles, review rules and handoff guidance.
- [COLLAB.md](COLLAB.md) — quick-start instructions for any AI or human joining the shared workspace.
- [COLLAB_LOG.md](COLLAB_LOG.md) — append-only handoff log for review requests, findings and next actions.

## Technology direction

- **Engine:** Godot 4
- **Primary language:** GDScript
- **Platform target:** Android first
- **Networking:** Godot high-level multiplayer API is the initial candidate for private sessions of up to six players; validate before committing to production architecture.
- **Rust:** not part of the first prototype. Evaluate only if profiling identifies a specific performance-critical need.

Godot provides an established 3D renderer, Android export workflow, scene system and multiplayer primitives. Rust would add integration and build complexity before a playable baseline exists; it does not automatically improve graphics or guarantee higher frame rates.

## Multiplayer communication

Planned features:
- Session text chat for the six players in a private game.
- Optional voice chat, subject to selecting and testing an Android-compatible provider/transport.
- Push-to-talk, mute self, mute individual players and a master voice toggle.
- Party voice first; proximity voice only after party voice is reliable.

Chat and voice remain separate from movement/state replication. Private invite-only sessions are the initial scope; public matchmaking is not required for the first release.

## World and visual direction

The opening begins aboard a literal flying lighthouse: a glowing lantern above, four windmill-like rotating flight mechanisms, and gliding boats attached underneath. Its builders copied fragments of Edrathian flight technology without fully understanding the original system. The six mercenaries escape when the vessel is lost over the forest near Edrath.

Edrath is a functioning kingdom with ordinary people, towns, merchants, guards and institutions, alongside gothic architecture and uncanny mysteries surrounding the Presence. The target is atmospheric, detailed and scalable for mobile hardware. Build a small polished vertical slice before expanding the world.

## Development milestones

See [the full roadmap](docs/DEVELOPMENT_ROADMAP.md). The high-level sequence is:
1. Project foundation and import/build verification.
2. Playable mobile forest slice: movement, camera, interaction and clues.
3. Opening chapter and flying-lighthouse sequence.
4. Private multiplayer sessions and shared state.
5. Text chat, then optional party voice.
6. Edrath hub, contracts, factions and persistent consequences.
7. Device testing, accessibility, privacy and release preparation.

## Current status

**Source prototype implemented; automated headless validation passed.** The current solo-development branch `prototype/character-presence` builds on `prototype/forest-slice-polish`. It contains a procedural forest blockout, desktop and touch controls, a procedural humanoid player presentation with movement-driven limb animation, a first-pass fog-and-light atmosphere experiment, two inspectable clues, tree-trunk collision, an underground chamber and the abandoned caravan / missing-village ledger sequence.

The implementation remains on feature branches and has not been merged into the default branch. GitHub Actions has successfully imported the project in headless Godot 4.4.1, parsed the scripts and launched the main scene briefly. This does not replace visual editor review; no Android export or device test has been performed. The source should be treated as an unverified prototype, not a tested playable build. See `docs/FOREST_SLICE.md`, `docs/CHARACTER_PRESENCE.md` and `docs/FOREST_TESTING_CHECKLIST.md`.

Multiplayer, chat, voice, the flying-lighthouse opening sequence and the Edrath hub remain planned; they are not implemented in the current slice.

## Audio and licensing

Soundtrack references supplied by the project owner are documented as placeholders in the Story Bible. No copyrighted music recordings are bundled. There is no general short-duration exemption for using copyrighted music in a game; obtain game-use rights or use original/licensed alternatives before distribution.
