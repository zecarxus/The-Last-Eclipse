# COLLAB — Shared AI Workspace

This file is the entry point for any AI or human joining **The Last Eclipse**.

**Repository:** https://github.com/zecarxus/The-New-Eclipse  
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

The owner currently wants ChatGPT to lead implementation independently; no external AI collaborator is required. The owner has previously asked for direct, focused commits to `main` rather than leaving progress stranded in a pull request. Follow that preference unless repository protections or a later owner instruction requires another approach. Never force-push.

**Current strategic priority:** complete the world atlas/geographical map first. Pause new multiplayer feature expansion; retain existing network source. See `docs/MASTER_HANDOFF.md` for detailed scope and current status.

See the latest dated entry in `COLLAB_LOG.md` for the most recent handoff.
