# AI Collaboration Protocol

This project may use ChatGPT, Claude, Gemini and human contributors. GitHub is the shared source of truth.

## 1. Core rule

No model's answer is automatically correct. Treat each model as a contributor whose work must be reviewed, tested and reconciled with the current project.

## 2. Suggested roles

Roles are flexible and should follow task strengths:
- **Project coordinator:** maintains the current plan, breaks work into small tasks, records decisions and integrates accepted changes.
- **Architecture reviewer:** checks whether a proposed design fits Godot, Android and the existing project.
- **Code reviewer:** inspects diffs for correctness, maintainability, edge cases and regressions.
- **Research reviewer:** checks current engine/provider documentation, licensing, privacy and platform support.
- **Human project owner:** decides creative direction, priorities, scope and whether a change is accepted.

One model can hold multiple roles. Do not assume a model can see another model's private conversation.

## 3. Handoff packet

When asking another model to work, provide:
1. Repository URL and exact branch/commit.
2. Relevant file paths and their current contents.
3. The specific task and expected outcome.
4. Constraints (Godot version, Android target, six-player goal, privacy and performance).
5. What must not be changed.
6. Required output format: review, patch/diff, or new file proposal.
7. Test instructions and a request to distinguish tested results from assumptions.

Ask the model to avoid broad rewrites unless the task explicitly requires one.

## 4. Review workflow

1. Read the current files before editing.
2. Create a focused proposal or branch.
3. Explain the reasoning and likely risks.
4. Review the diff against the current architecture.
5. Run the project/tests when tools and hardware permit.
6. Merge only after review and acceptance.
7. Update the changelog and roadmap.

Do not let two agents edit the same file concurrently. Assign separate files or use separate branches and reconcile changes deliberately.

## 5. Useful review prompts

### Architecture audit
"Review this exact repository state for Godot 4 and Android compatibility. Do not rewrite files. Identify concrete risks, unsupported assumptions, missing failure handling and the smallest useful next step. Separate verified facts from recommendations."

### Code review
"Review this diff against the supplied current files. Find correctness bugs, Godot API/syntax risks, mobile performance issues and regressions. Do not praise generically. Return findings ranked by severity with file/line references."

### Test planning
"Create a reproducible test checklist for this change. Include expected results, failure cases, device/network conditions and what evidence would prove each acceptance criterion."

### Independent design review
"Challenge the current design. Identify hidden assumptions, scope risks, player-experience weaknesses and simpler alternatives. Preserve the established canon unless you explicitly label a proposed change."

## 6. Git rules

- `main` is the canonical project branch. Accepted, tested work is promoted there.
- `build/android-debug-apk` is the single retained safety/staging branch at the 2026-12-07 promotion checkpoint; do not repurpose it as a long-lived competing development line.
- Use short-lived contributor branches only for isolated changes. Review the diff, verify licences and run the relevant tests before integrating; remove the temporary branch after successful integration.
- Do not create permanent branches for each experiment or agent. Keep the branch list to `main` plus the one safety branch.
- Commit related changes together with clear messages.
- Never commit API keys, passwords, private tokens, personal data or private chat exports.
- Do not overwrite a file without fetching its current version first.
- Do not merge a model-generated change solely because another model endorsed it.

## 7. Context handoff

Keep durable project knowledge in:
- `README.md` — project entry point and current status.
- `docs/GAME_DESIGN.md` — gameplay and experience.
- `docs/STORY_BIBLE.md` — story canon and open questions.
- `docs/TECHNICAL_ARCHITECTURE.md` — implementation constraints.
- `docs/DEVELOPMENT_ROADMAP.md` — stages and acceptance criteria.
- `docs/AI_COLLABORATION.md` — contributor workflow.

Update the relevant document when a decision changes. Do not rely on any single AI chat history as the only record.

## 8. Replicating scheduled ChatGPT work safely

A saved ChatGPT automation belongs to the account that created it; it is not a portable task that can be mass-launched into other people's accounts. A friend can create their own scheduled task by copying the task instructions, if scheduled tasks are available to them, and connecting their own GitHub account.

Before a friend can work on this private repository:
- The repository owner must explicitly invite their GitHub account with the minimum permission needed.
- The friend must connect GitHub in their own ChatGPT account and grant access to this repository.
- Never share a personal access token, password, session cookie, signing key or the owner's connector session.
- Give each contributor one bounded task and a separate branch, for example `contrib/<name>-<task>`.
- Assign different files or systems to different contributors. Do not let multiple agents edit the same files concurrently.
- Contributors must read `docs/MASTER_HANDOFF.md`, `README.md` and the relevant specialist documents before editing.
- Require a concise report with commit SHA, files changed, tests actually run, test results and known limitations.
- Do not merge directly to `main`; the owner reviews the diff and CI before accepting it.

**Starter instruction for a friend's scheduled task:**

> You are a contributor to The Last Eclipse, a private Godot 4.4.1 Android-first co-op game. Read README.md, docs/MASTER_HANDOFF.md and docs/AI_COLLABORATION.md first. Inspect the current repository state and latest CI before doing anything. Work only on the task assigned by the owner, on your own branch; do not edit main, merge, publish releases, change story canon or touch files assigned to another contributor. Keep changes small and test them. Never claim a test passed unless you ran it. Update relevant documentation and report the branch, commit SHA, files changed, test results and blockers. If the assigned task is missing or ambiguous, ask the owner instead of inventing work.

## 9. Shared server idea

A multi-model coordinator can be built later using model APIs and a task queue. It would need:
- A coordinator that assigns bounded tasks.
- Repository snapshots or branch-based workspaces.
- Explicit tool permissions.
- Review gates before writes/merges.
- Budget and rate-limit controls.
- Logging that avoids storing secrets or unnecessary personal data.

Start with manual handoffs through GitHub. Automate only after the manual process is reliable.
