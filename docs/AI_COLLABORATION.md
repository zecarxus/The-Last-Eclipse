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

- Keep the default branch stable.
- Use focused branches or pull requests for substantial changes.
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

## 8. Shared server idea

A multi-model coordinator can be built later using model APIs and a task queue. It would need:
- A coordinator that assigns bounded tasks.
- Repository snapshots or branch-based workspaces.
- Explicit tool permissions.
- Review gates before writes/merges.
- Budget and rate-limit controls.
- Logging that avoids storing secrets or unnecessary personal data.

Start with manual handoffs through GitHub. Automate only after the manual process is reliable.
