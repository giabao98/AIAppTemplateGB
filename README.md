# AI-First App Template (Agnostic Stack)

Welcome to the **AI-First App Template**! This template is completely tech-stack agnostic and is designed as a structured "vibe coding" foundation. It contains no language or framework boilerplate (no `src/`, no `.prettierrc`, and only a minimal generic `.gitignore`). Instead, it ships with an "AI brain" (`.ai/`), reusable engineering workflows (`.agents/skills/`), cross-IDE adapters (`AGENTS.md`, `CLAUDE.md`, `CODEX.md`, `.cursorrules`, `.github/copilot-instructions.md`), and PowerShell automation scripts (`scripts/`).

## 🚀 How to Use This Template

### 1. Bootstrap a New Project
Use `scripts/init-project.ps1` to scaffold a clean project folder from this template (excluding `.git/` and `scripts/`), ensuring `.ai/PROJECT_CONTEXT.md` starts at `Version : 0.0.1` and optionally pre-filling `Platform` and `Workflow Playbook`:

```powershell
.\scripts\init-project.ps1 -Name MyNewApp -DryRun
.\scripts\init-project.ps1 -Name MyNewApp -Platform web -GitInit
.\scripts\init-project.ps1 -Name MyNewApp -Platform web,backend -GitInit
.\scripts\init-project.ps1 -TargetPath D:\Work\MyApp -Platform ai-agent -GitInit
```

Supported `-Platform` keys: `web`, `backend`, `android`, `ios`, `desktop`, `cli`, `automation`, `extension`, `ai-agent`.

### 2. Define Your Tech Stack & Commands
Open `.ai/PROJECT_CONTEXT.md` and fill in:
- **Section 1 & 2:** Project info (`Version : 0.0.1`), target platform, language, framework, database, state management, and styling.
- **Section 3 (Standard Commands):** Exact `Install`, `Dev`, `Test`, `Lint`, `Typecheck`, and `Build` commands so AI agents can run real verification checks.
- **`.gitignore`:** Append stack-specific ignores (e.g., `node_modules/`, `.venv/`, `target/`, `build/`) to the generic base `.gitignore`.

### 3. Initialize & Build with AI
Open your AI IDE (Cursor, VS Code + Copilot, Claude Code, Codex, or Antigravity) and start the Kickoff interview:

> "Hãy đọc `AGENTS.md` và `.ai/PROJECT_CONTEXT.md`, phỏng vấn tao các câu hỏi Kickoff rồi khởi tạo boilerplate theo đúng tech stack đã chốt."

During Kickoff, the AI runs a structured **multiple-choice Kickoff interview** using `.ai/KICKOFF_QUESTIONS.md` (with a `"Khác"` custom answer option on every question) and selects the matching playbook(s) from `.ai/workflows/` before generating any boilerplate.

From there, AI agents follow `.ai/AI_WORKFLOW.md` end-to-end:
- **Context & Skill Routing (`Bước 0`):** Load `.ai/PROJECT_CONTEXT.md`, `.ai/LESSONS_LEARNED.md`, `AGENTS.md`, and matching skills from `.agents/skills/`.
- **Planning (`Bước 1`):** Break down files and reuse existing modules (using `writing-plans` for multi-step work).
- **Implementation (`Bước 2`):** Follow `AGENTS.md` conventions and mandatory TDD (`test-driven-development`) whenever a test runner exists.
- **Verify & Evidence Gate (`Bước 3`):** Run the standard commands in `.ai/PROJECT_CONTEXT.md` after the final edit and inspect real exit codes/output before claiming pass.
- **Memory Update (`Bước 4`):** Update `.ai/PROJECT_CONTEXT.md` and `.ai/LESSONS_LEARNED.md`.
- **SemVer & `README.md` Sync (`Bước 5`):** Bump version if applicable and rewrite `README.md` on `MAJOR` or `MINOR` bumps.
- **Commit & `CHANGELOG.md` (`Bước 6`):** Use Conventional Commits and update `CHANGELOG.md`.

## 🧠 Context Hygiene & Skill Routing

### Conditional Loading of `.ai/TASTESKILL.md`
To prevent context bloat on non-UI tasks, `.ai/TASTESKILL.md` uses a **Conditional Loading Rule**:
- **Default (General Architecture / Backend / CLI / Bugfixes):** Read only **Sections 0–3** (~80 lines).
- **Frontend UI / Landing Pages / Visual Components / Redesigns:** Load **Sections 4–14 & Appendices** as well.

Root tool adapters (`CLAUDE.md`, `CODEX.md`, `.cursorrules`, `.github/copilot-instructions.md`) only auto-reference the core files (`AGENTS.md`, `.ai/PROJECT_CONTEXT.md`, `.ai/LESSONS_LEARNED.md`, `.ai/AI_WORKFLOW.md`) and point to Conditional Loading for `.ai/TASTESKILL.md`.

### Conditional Loading of Platform Playbooks (`.ai/workflows/`)
`.ai/workflows/` holds **9 end-to-end platform playbooks** (`web-app.md`, `backend-api.md`, `android-app.md`, `ios-app.md`, `desktop-app.md`, `cli-tool.md`, `automation-script.md`, `browser-extension.md`, `ai-agent-mcp.md`) indexed in `.ai/workflows/README.md`:
- **Kickoff:** Read `.ai/workflows/README.md` to choose the matching playbook(s) and record them under `Workflow Playbook` in `.ai/PROJECT_CONTEXT.md` (or pass `-Platform` to `scripts/init-project.ps1` to pre-fill them automatically).
- **Day-to-day tasks:** Load **only** the playbook(s) declared in `.ai/PROJECT_CONTEXT.md` (1–2 files for multi-surface projects) instead of loading all 9 at once.

### Skill Routing (`.agents/skills/`)
`AGENTS.md` is the project rule source of truth (and takes precedence on conflicts). When a task matches a workflow phase, the AI loads the corresponding `SKILL.md` from `.agents/skills/`:

| Phase / Trigger | Routed Skills |
|---|---|
| **Kickoff / Requirements / Architecture** | `brainstorming`, `business-requirements-analyst`, `system-design-architect` |
| **Planning & Isolation** | `writing-plans`, `using-git-worktrees` |
| **Implementation** | `test-driven-development`, `ponytail`, `executing-plans`, `subagent-driven-development`, `dispatching-parallel-agents` |
| **Debugging / Bugfix** | `systematic-debugging` |
| **Verification** | `verification-before-completion` |
| **Review & Branch Finish** | `requesting-code-review`, `receiving-code-review`, `ponytail-review`, `finishing-a-development-branch` |

### Optional Knowledge-Graph Indexing (Graphify)
For medium/large codebases (> 50–100 files) or mixed code + PDF/diagram/spec corpora, you can optionally pair this template with [Graphify](https://github.com/Graphify-Labs/graphify) (skip for small MVPs per YAGNI):
- **Install & Run:** `uv tool install graphifyy` (requires Python 3.10+), `graphify install`, then `/graphify .` (supports `--watch` for `/swarm` and `graphify hook install` for post-commit auto-rebuild).
- **Template Integration:** `graphify-out/` is pre-ignored in `.gitignore`, and `Bước 0` of `.ai/AI_WORKFLOW.md` automatically prefers `graphify-out/GRAPH_REPORT.md` or Graphify queries when present.
- **Boundary:** Graphify maps code/doc structure to reduce token usage — it **complements** (never replaces) `.ai/PROJECT_CONTEXT.md` and `.ai/LESSONS_LEARNED.md`.

## 🏷️ Versioning, CHANGELOG & README Policy

Every project created from this template follows **Semantic Versioning (SemVer)**, **Conventional Commits**, and documentation sync:

- **Initial Version (`0.0.1`):** All newly initialized projects start at `0.0.1` in both `.ai/PROJECT_CONTEXT.md` and the stack's version manifest (`package.json`, `pyproject.toml`, `pubspec.yaml`, `Cargo.toml`, or root `VERSION`).
- **SemVer Bump Rules:**
  - **`MAJOR (X.0.0)`** — Breaking changes or major architectural shifts incompatible with previous versions (e.g., `1.2.3 → 2.0.0`).
  - **`MINOR (x.Y.0)`** — Backward-compatible new features or capabilities (e.g., `1.2.3 → 1.3.0`).
  - **`PATCH (x.y.Z)`** — Small bugfixes, hotfixes, or optimizations with no API/feature impact (e.g., `1.2.3 → 1.2.4`).
  - **`Pre-release / build`** — Experimental builds prior to stable `1.0.0` may use suffixes such as `-alpha`, `-beta`, `-rc`, or `SNAPSHOT` (e.g., `0.2.0-beta.1`, `1.0.0-rc.1`).
- **Mandatory `README.md` Rewrite Rule:** Whenever a **MAJOR** or **MINOR** bump occurs, the AI **MUST** rewrite `README.md` to accurately reflect the project's current real state (overview, current version, existing features, architecture/directory tree, tech stack, and setup & run instructions).
- **Manifest & Changelog Sync:** Keep versions synchronized between `.ai/PROJECT_CONTEXT.md` and the stack version manifest, and record user-facing changes / releases in `CHANGELOG.md`.

## 📂 Directory Structure

```text
├── .agents/
│   ├── plugin.json               # Plugin manifest for bundled skills
│   └── skills/                   # 23 reusable engineering & workflow skills
├── .ai/                          # AI project brain & memory
│   ├── workflows/                # 9 platform-specific end-to-end playbooks (Conditional Loading)
│   ├── PROJECT_CONTEXT.md        # Domain, Tech Stack, Version (0.0.1), Standard Commands & Architecture
│   ├── LESSONS_LEARNED.md        # Stack pitfalls & user-confirmed conventions
│   ├── AI_WORKFLOW.md            # Step-by-step AI workflow, Skill Routing Map & Evidence Gate
│   ├── KICKOFF_QUESTIONS.md      # Multiple-choice Kickoff interview bank (with "Khác" custom option)
│   ├── TASTESKILL.md             # Architecture & UI/UX guidelines (with Conditional Loading)
│   └── TEMPLATE_SPEC.md          # Stack-agnostic feature prompt & spec template
├── .github/
│   └── copilot-instructions.md   # GitHub Copilot instructions pointing to AGENTS.md & .ai/
├── scripts/
│   ├── init-project.ps1          # Bootstrap a new project from this template
│   └── sync-skills.ps1           # Sync skills (and opt-in rules/workflow) to downstream projects
├── AGENTS.md                     # Single Source of Truth for AI rules & conventions
├── CLAUDE.md                     # Claude Code adapter importing core AGENTS/.ai files
├── CODEX.md                      # Codex adapter importing core AGENTS/.ai files
├── .cursorrules                  # Cursor adapter pointing to AGENTS.md, .ai/, and .agents/skills/
├── .gitignore                    # Clean stack-agnostic base ignores (OS, IDE, secrets, logs/temp)
├── CHANGELOG.md                  # Keep a Changelog + SemVer release history template
└── README.md
```

## 🔧 Automation Scripts

### Initialize a New Project (`scripts/init-project.ps1`)
Copies `.agents/`, `.ai/`, `.github/copilot-instructions.md`, `AGENTS.md`, `CLAUDE.md`, `CODEX.md`, `.cursorrules`, `.gitignore`, `CHANGELOG.md`, and `README.md` into a new target folder (excluding `.git/` and `scripts/`), enforcing `Version : 0.0.1`, pre-filling `Tên project`, and optionally pre-filling `Platform` + `Workflow Playbook`. Refuses to write into a non-empty folder unless `-Force` is specified.

```powershell
.\scripts\init-project.ps1 -Name MyApp -DryRun
.\scripts\init-project.ps1 -Name MyApp -Platform web -GitInit
.\scripts\init-project.ps1 -Name MyApp -Platform web,backend -GitInit
.\scripts\init-project.ps1 -TargetPath C:\Projects\MyApp -Platform ai-agent -GitInit -Force
```

| `-Platform` Key | Display Name | Pre-filled Playbook |
|---|---|---|
| `web` | `Web App` | `.ai/workflows/web-app.md` |
| `backend` | `Backend API` | `.ai/workflows/backend-api.md` |
| `android` | `Android App` | `.ai/workflows/android-app.md` |
| `ios` | `iOS App` | `.ai/workflows/ios-app.md` |
| `desktop` | `Desktop App` | `.ai/workflows/desktop-app.md` |
| `cli` | `CLI Tool` | `.ai/workflows/cli-tool.md` |
| `automation` | `Automation Script` | `.ai/workflows/automation-script.md` |
| `extension` | `Browser Extension` | `.ai/workflows/browser-extension.md` |
| `ai-agent` | `AI Agent / MCP` | `.ai/workflows/ai-agent-mcp.md` |

### Sync Template Updates to Downstream Projects (`scripts/sync-skills.ps1`)
By default, syncs **only** `.agents/skills/` into each target project (overwriting same-named skill files without deleting project-specific skills). Use opt-in switches when rolling out rule or workflow updates:

```powershell
.\scripts\sync-skills.ps1 -DryRun                                   # preview skills-only sync
.\scripts\sync-skills.ps1                                           # copy .agents/skills/ only
.\scripts\sync-skills.ps1 -IncludeRules -DryRun                     # preview skills + root rule adapters
.\scripts\sync-skills.ps1 -IncludeRules -IncludeWorkflow -DryRun    # preview skills + rules + .ai/ workflow docs
.\scripts\sync-skills.ps1 -Projects MyApp -IncludeRules -Commit     # sync + path-limited commit
.\scripts\sync-skills.ps1 -Commit -Push                             # sync skills + commit + push
```

- **`-IncludeRules`:** Also syncs `AGENTS.md`, `CLAUDE.md`, `CODEX.md`, `.cursorrules`, and `.github/copilot-instructions.md`.
- **`-IncludeWorkflow`:** Also syncs `.ai/AI_WORKFLOW.md`, `.ai/KICKOFF_QUESTIONS.md`, `.ai/TASTESKILL.md`, `.ai/TEMPLATE_SPEC.md`, and `.ai/workflows/*.md` (**never** overwrites `.ai/PROJECT_CONTEXT.md` or `.ai/LESSONS_LEARNED.md`).
- **`-Commit` / `-Push`:** Stages and commits **only** the synced paths so unrelated staged files in downstream repos are never swept into the commit.
- Default targets are listed in the `-Projects` parameter of [scripts/sync-skills.ps1](scripts/sync-skills.ps1).
