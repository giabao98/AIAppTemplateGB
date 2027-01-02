# GitHub Copilot Instructions

Follow `AGENTS.md`, `.ai/`, and `.agents/skills/` as the single source of truth for this project.

## Context & Workflow
Before generating code or answering architectural questions, read:
- `AGENTS.md` — Core project rules, coding standards, SemVer policy, and BA mindset.
- `.ai/PROJECT_CONTEXT.md` — Domain, tech stack, architecture, and standard dev/verify/build commands.
- `.ai/LESSONS_LEARNED.md` — Known technical pitfalls and user corrections.
- `.ai/AI_WORKFLOW.md` — Step-by-step workflow, verification evidence gate, and skill routing map.
- `.agents/skills/` — Apply matching `SKILL.md` workflows when relevant (`AGENTS.md` takes precedence on conflict).
- `.ai/TASTESKILL.md` — **Conditional Loading**: read Sections 0–3 by default; load Sections 4–14 & Appendices only for Frontend UI/UX, landing pages, visual components, or redesigns.

## Non-Negotiable Guardrails
- Strictly adhere to the tech stack and conventions in `.ai/PROJECT_CONTEXT.md`.
- Initialize every new project at version `0.0.1`, keeping `.ai/PROJECT_CONTEXT.md` and the stack's version manifest in sync under Semantic Versioning (`MAJOR.MINOR.PATCH`).
- Rewrite `README.md` to reflect the project's actual current state on every `MAJOR` or `MINOR` version bump.
- Update `.ai/PROJECT_CONTEXT.md` (and `.ai/LESSONS_LEARNED.md` when applicable) before finishing a task.
- Follow Conventional Commits and update `CHANGELOG.md` for user-facing changes and releases.
