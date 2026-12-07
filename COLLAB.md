# COLLAB — Shared AI Workspace

This file is the entry point for any AI or human joining **The Last Eclipse**.

**Repository:** https://github.com/zecarxus/The-Last-Eclipse  
**Project owner:** the human creator of the game  
**Current engine:** Godot 4.4.1 stable + GDScript  
**Target:** Android first; private co-op for up to six players  
**Canonical project context:** `docs/MASTER_HANDOFF.md` is mandatory reading before any continuation or implementation.

## Start here — mandatory

1. Read `docs/MASTER_HANDOFF.md` first. It contains the project history, owner requests, creative constraints, current implementation state, decisions, limitations and next actions.
2. Read `README.md`.
3. Read the relevant specialist documents: `docs/GAME_DESIGN.md`, `docs/STORY_BIBLE.md`, `docs/WORLD_ATLAS.md`, `docs/MAIN_STORY_FRAMEWORK.md`, `docs/TECHNICAL_ARCHITECTURE.md` and `docs/DEVELOPMENT_ROADMAP.md`.
4. Read the latest entries in `COLLAB_LOG.md`.
5. Inspect the actual current files, default branch and latest GitHub Actions runs before changing code or reporting status.

If the owner says “check the repo”, “continue” or “pick up where we left off”, do this first. Do not ask the owner to repeat the original project explanation. Do not assume this document or an earlier chat summary matches the live code until verified.

## Persistent handoff rule

After every meaningful implementation, design decision, owner correction, scope change, test result or discovered bug:
- update `docs/MASTER_HANDOFF.md`;
- update the relevant specialist document and roadmap;
- append a dated entry to `COLLAB_LOG.md`;
- record exact commit, changed files, verification performed, limitations and next action.

Keep the handoff concise enough to navigate but detailed enough for a fresh contributor to resume. Never claim background work or monitoring between conversations.

## Ground rules

- Be candid. Do not claim code was run, built or tested unless it actually was.
- Separate verified facts, assumptions, proposals, recommendations and open questions.
- Do not silently change established story canon. Mark creative alternatives as proposals.
- Preserve the owner's stated constraints and corrections.
- Do not rewrite large parts of the project when a focused change will do.
- Do not edit the same files concurrently with another contributor.
- Never commit API keys, passwords, access tokens, private personal data or private chat exports.
- Do not add copyrighted music recordings or unlicensed third-party assets.
- The owner retains final authority over creative direction, canon, scope and merges.

## Current working mode

`main` is the canonical branch. `build/android-debug-apk` is the only retained safety/staging branch. Make accepted project changes on `main`; use short-lived contributor branches only when necessary, review and integrate them, then delete them. Do not create more permanent prototype branches. Do not force-push without explicit owner direction.

The owner currently wants Claude to contribute source files and ChatGPT to inspect, review and integrate accepted work. Check the actual branch heads and latest CI runs before editing.

**Current strategic priority:** replace the robotic placeholder character and twin-stick-first controls with a knight character and controller-inspired mobile HUD, then expand the forest with Blender-authored assets. Follow `docs/OWNER_DIRECTED_REWORK.md` and `docs/MASTER_HANDOFF.md`.
