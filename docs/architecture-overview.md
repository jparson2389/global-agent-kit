# global-agent-kit — Architecture Overview

## Summary

**global-agent-kit** is a **portable, framework-agnostic collection of AI agent instructions** (markdown files) designed to be installed into any software project. It defines reusable personas, skill workflows, behavioral rules, operational playbooks, and templates — all in structured markdown. It ships no runtime code and has no language-level dependencies.

- **Version:** 0.2.1
- **Languages:** Markdown (content), Bash, PowerShell (scripts)
- **Build tools:** None (no package manager, no compiled artifacts)
- **Primary consumers:** AI coding assistants (Claude Code, Cursor, Copilot, Codex, Gemini CLI, Windsurf, OpenCode, Antigravity)

---

## Repository Structure

```text
global-agent-kit/
├── .agents/                   ← Portable kit (canonical source)
│   ├── agents/                ← Agent persona definitions (15 agents)
│   ├── skills/                ← Procedural workflow files (SKILL.md per skill)
│   ├── rules/                 ← Always-on behavioral constraints
│   ├── commands/              ← Named operational playbooks
│   └── templates/             ← Starters for new agents/skills/rules/commands
├── docs/                      ← Handbook (not projected into IDE paths)
│   ├── KIT.md                 ← Primary reference: layout, conventions, install
│   ├── SUBAGENTS.md           ← Routing table + selection guide
│   ├── IDE-ARTIFACTS.md       ← Per-IDE paths and projection policy
│   ├── TOOLING.md             ← IDE integration map
│   └── INSTALL.md             ← Install script reference
├── scripts/
│   ├── install.sh             ← Bash installer
│   ├── install.ps1            ← PowerShell installer
│   ├── validate-kit.sh        ← Bash validator
│   └── validate-kit.ps1       ← PowerShell validator
├── tasks/                     ← Planning checklists (not installed)
├── AGENTS.md                  ← Kit index + routing table (loaded by AI tools)
└── README.md                  ← Entry point
```

---

## Module Table

<!-- prettier-ignore-start -->
| Module             | Path                                           | Description                                                                            | Primary Dependencies                   |
|--------------------|------------------------------------------------|----------------------------------------------------------------------------------------|----------------------------------------|
| **Portable Kit**   | `.agents/`                                     | The distributable tree; installed verbatim into `TARGET/.agents/`                      | None                                   |
| **Agent Personas** | `.agents/agents/*.md`                          | 15 role-specific agents (Planner, Debugger, Architect, etc.)                           | Invokes Skills; routes to other Agents |
| **Skills**         | `.agents/skills/*/SKILL.md`                    | Step-by-step procedures for recurring task classes                                     | Composed by Agents; references Rules   |
| **Rules**          | `.agents/rules/*.md`                           | Stable, always-on constraints (safety, quality, output format)                         | Applied globally by all Agents         |
| **Commands**       | `.agents/commands/*.md`                        | Named multi-step playbooks (plan, build, ship, test, review)                           | Wraps Agents + Skills                  |
| **Templates**      | `.agents/templates/*.md`                       | Starters for new kit files; enforces 200-line depth standard                           | —                                      |
| **Installer**      | `scripts/install.sh` / `install.ps1`           | Copies or symlinks `.agents/` into TARGET; projects skills/rules into IDE-native paths | Reads `.agents/`; writes to TARGET     |
| **Validator**      | `scripts/validate-kit.sh` / `validate-kit.ps1` | Checks frontmatter, ≥200-line minimum, skill quality hints                             | Reads `.agents/`                       |
| **Handbook**       | `docs/*.md`                                    | Reference documentation; not auto-loaded by IDEs                                       | —                                      |
| **AGENTS.md**      | root                                           | Auto-loaded by AI tools; quick-start index + routing table                             | Refers to all `.agents/` files         |
<!-- prettier-ignore-end -->

---

## Agent Roster (`.agents/agents/`)

<!-- prettier-ignore-start -->
| Agent                    | When to Invoke                                   |
|--------------------------|--------------------------------------------------|
| Generalist               | Task spans domains or needs orientation          |
| Planner                  | Multi-step work needs an ordered execution plan  |
| Architect                | Structural decisions, boundary design, tradeoffs |
| Researcher               | Evidence gathering before a decision             |
| Debugger                 | Specific bug or unexpected behavior              |
| Reviewer                 | Code correctness and quality assessment          |
| Security Reviewer        | Security, secrets, authz, dependencies           |
| Integrationist           | External APIs, webhooks, contracts               |
| Performance Investigator | Active performance symptom or SLO breach         |
| Performance Optimizer    | Proactive performance scan (no active incident)  |
| Incident Responder       | Active outage or production emergency            |
| Skeptic                  | Challenge plan assumptions before commitment     |
| Perfectionist            | Craft polish on working, reviewed code           |
| Helicopter               | Big-picture risk scan across teams/systems       |
| Auditor                  | Verify completion claims against an artifact     |
<!-- prettier-ignore-end -->

## Skill Roster (`.agents/skills/`)

<!-- prettier-ignore-start -->
| Skill                     | Trigger                                                         |
|---------------------------|-----------------------------------------------------------------|
| `debugging/SKILL.md`      | Systematic bug reproduction and root cause                      |
| `discovery/SKILL.md`      | Codebase orientation before a task                              |
| `documentation/SKILL.md`  | Writing or updating docs                                        |
| `implementation/SKILL.md` | Writing minimal, correct code changes                           |
| `planning/SKILL.md`       | Producing ordered, gated execution plans                        |
| `refactoring/SKILL.md`    | Restructuring code without changing behavior                    |
| `release/SKILL.md`        | Flags, migrations, rollback for a ship                          |
| `testing/SKILL.md`        | Finding authoritative test commands and running narrowest scope |
<!-- prettier-ignore-end -->

---

## Data / Execution Flow

```text
AI Tool (Claude Code / Cursor / Copilot / …)
    │
    ├── Loads AGENTS.md (auto, at project root)
    ├── Loads .agents/rules/*.md (always-on)
    │
    ▼
Routing Decision (from AGENTS.md / SUBAGENTS.md)
    │
    ├── Selects Agent persona (.agents/agents/<name>.md)
    │       └── Agent invokes Skill (.agents/skills/<name>/SKILL.md) when task matches trigger
    │               └── Skill references Rules; outputs structured artifacts
    │
    └── Agent hands off to another Agent when work crosses mandate boundary
```

**Install-time flow:**

```text
scripts/install.sh --target <repo> [--ide cursor|claude|copilot|…]
    │
    ├── Copies/symlinks KIT_ROOT/.agents/ → TARGET/.agents/
    ├── (--with-docs) Copies docs/ → TARGET/docs/, AGENTS.md, README.md
    └── (--ide <X>) Projects:
            .agents/skills/ → TARGET/.<ide>/skills/
            .agents/rules/  → TARGET/.cursor/rules/  (Cursor only)
```

---

## Conventions

- **200-line minimum:** Every `agents/*.md` and `skills/*/SKILL.md` must contain ≥200 lines of substantive content (mandate, workflow, scenario bank, handoffs, anti-patterns, success checklist).
- **Precedence:** Target repo's own `AGENTS.md`/project rules override kit defaults.
- **Projection:** `.agents/` is always canonical. IDE-native paths (`.cursor/skills/`, `.claude/skills/`, etc.) are projections generated by the installer — never hand-edited.
- **No runtime dependencies:** The kit is pure markdown; it requires no package manager and produces no compiled artifacts.

---

## IDE Integration Matrix (summary)

<!-- prettier-ignore-start -->
| IDE            | Skills projected to                    | Rules projected to |
|----------------|----------------------------------------|--------------------|
| Cursor         | `.cursor/skills/`                      | `.cursor/rules/`   |
| Claude Code    | `.claude/skills/`                      | —                  |
| GitHub Copilot | `.github/skills/`                      | —                  |
| Gemini CLI     | `.gemini/skills/`                      | —                  |
| Windsurf       | `.windsurf/skills/`                    | —                  |
| OpenCode       | `.opencode/skills/`                    | —                  |
| Antigravity    | `.agent/skills/`                       | —                  |
| Codex          | `.agents/skills/` (canonical, no copy) | —                  |
<!-- prettier-ignore-end -->

---
