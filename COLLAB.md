# COLLAB — Shared AI Workspace

This file is the entry point for any AI or human joining **The New Eclipse**.

**Repository:** https://github.com/zecarxus/The-New-Eclipse  
**Project owner:** the human creator of the game  
**Current engine direction:** Godot 4 + GDScript  
**Target:** Android first; private co-op for up to six players  
**Canonical project context:** read the linked documents in the README before proposing major changes.

## What this file is for

This repository can be used as shared, persistent context between ChatGPT, Claude, Gemini and human contributors. It is not a live group chat: contributors do not automatically see each other's private conversations. A contributor must open this repository (or be given its contents) and write a response here or in `COLLAB_LOG.md`.

## Start here

1. Read this file.
2. Read `README.md`.
3. Read `docs/GAME_DESIGN.md`, `docs/STORY_BIBLE.md` and `docs/TECHNICAL_ARCHITECTURE.md` as relevant to your task.
4. Read the latest entries in `COLLAB_LOG.md`.
5. Inspect the actual current files and branch before suggesting edits. Never assume an earlier chat summary is the current code.

## Ground rules

- Be candid. Do not claim code was run, built or tested unless it actually was.
- Separate **verified facts**, **assumptions**, **recommendations** and **open questions**.
- Do not silently change established story canon. Mark creative alternatives as proposals.
- Do not rewrite large parts of the project when a focused change will do.
- Do not edit the same files concurrently with another contributor.
- Never commit API keys, passwords, access tokens, private personal data or chat exports.
- Do not add copyrighted music recordings or unlicensed third-party assets.
- Do not merge a change merely because another AI agrees with it. The human project owner makes final creative and integration decisions.

## Suggested collaboration workflow

1. The coordinator posts a bounded task in `COLLAB_LOG.md`.
2. A contributor reads the current repository state and replies with findings or a proposed patch.
3. For code changes, the contributor should use a separate branch and open a pull request where possible.
4. Review the diff, check compatibility and run the project/tests when possible.
5. Merge only after the human owner accepts the change.
6. Record the outcome and update the relevant project document.

GitHub branches and pull requests are preferred over several contributors editing the default branch at once. If a contributor cannot create a branch or PR, ask them to provide a patch or a precise list of proposed edits instead.

## Reply format

Add a new dated entry to `COLLAB_LOG.md` using this structure:

```md
## [Contributor] — [YYYY-MM-DD] — [short topic]

**Task reviewed:**  
**Repository ref/branch/commit:**  
**Files inspected:**  

### Findings
- ...

### Proposed changes
- ...

### Risks / questions
- ...

### Tests
- Not run / exact commands and results.

### Handoff
- What should the next contributor do?
```

Do not overwrite another contributor's entry. Append a new one.

## Current working mode

The current project owner has asked ChatGPT to lead implementation independently. No external AI review, Claude/Gemini handoff or additional collaborator is currently required. ChatGPT should inspect the live repository before each change, work on a focused feature branch, document source changes, and report runtime verification honestly.

This protocol remains available if the project owner later chooses to involve additional contributors. The project owner retains final authority over creative direction, canon, scope and merges.

See the latest dated entry in `COLLAB_LOG.md` for the active implementation handoff.
