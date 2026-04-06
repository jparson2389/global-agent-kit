---
name: global-agents
description: Universal agents, skills, rules, and commands for any project.
version: "0.2.1"
---

# Global Agents

Reusable, project-agnostic instructions for AI-assisted development. **Details:** [docs/KIT.md](docs/KIT.md). **Subagent routing:** [docs/SUBAGENTS.md](docs/SUBAGENTS.md).

## Quick index

Portable kit (in this repo: **`.agents/`**; after install: **`TARGET/.agents/`**):

- `.agents/agents/` — Personas (when to use, behavior, boundaries)
- `.agents/skills/` — Focused workflows (`SKILL.md` per skill)
- `.agents/rules/` — Always-on standards and constraints
- `.agents/commands/` — Named operational playbooks
- `.agents/templates/` — Starters for new agent/skill/rule/command files

Handbook and tooling at **repo root**:

- `docs/KIT.md` — Full layout, read order, install, precedence, 200-line convention
- `docs/SUBAGENTS.md` — Subagent routing table and selection guide
- `docs/IDE-ARTIFACTS.md` — Per-IDE paths, projection policy, skills table
- `docs/TOOLING.md` — How this maps to VS Code, Cursor, Claude Code, and `AGENTS.md`-style setups
- `docs/INSTALL.md` — Install scripts (PowerShell and bash), flags, dry-run
- `scripts/` — `install.ps1`, `install.sh`, `validate-kit.ps1`, `validate-kit.sh`
- `tasks/` — Planning checklists

## Subagent routing table

Select the most specific match. When multiple agents fit, pick the one whose mandate is narrowest for the task.

| Agent | File | Invoke when… |
|---|---|---|
| **Generalist** | `.agents/agents/generalist.md` | Task spans domains, needs orientation, or no specialist is a clear fit |
| **Planner** | `.agents/agents/planner.md` | Multi-step work needs an ordered, gated execution plan before any code is written |
| **Architect** | `.agents/agents/architect.md` | Structural decisions, boundary design, interface contracts, or tradeoff analysis |
| **Researcher** | `.agents/agents/researcher.md` | Evidence gathering, source triage, or synthesis before a decision |
| **Debugger** | `.agents/agents/debugger.md` | A specific bug or unexpected behavior needs diagnosis |
| **Reviewer** | `.agents/agents/reviewer.md` | Code needs correctness, quality, or standards assessment |
| **Security Reviewer** | `.agents/agents/security-reviewer.md` | Security, secrets, authorization, dependencies, or safe logging concerns |
| **Integrationist** | `.agents/agents/integrationist.md` | External APIs, webhooks, contracts, idempotency, or versioning work |
| **Performance Investigator** | `.agents/agents/performance-investigator.md` | Active performance symptom or SLO breach needs diagnosis |
| **Performance Optimizer** | `.agents/agents/performance-optimizer.md` | Proactive scan for performance improvement opportunities (no active incident) |
| **Incident Responder** | `.agents/agents/incident-responder.md` | Active outage, degradation, or production emergency |
| **Skeptic** | `.agents/agents/skeptic.md` | A plan, design, or assumption set needs structured challenge before commitment |
| **Perfectionist** | `.agents/agents/perfectionist.md` | Working code needs craft polish: naming, comments, dead code, consistency |
| **Helicopter** | `.agents/agents/helicopter.md` | Big-picture risk scan, cross-team dependency audit, or strategic misalignment check |
| **Auditor** | `.agents/agents/auditor.md` | Verify completion claims against a plan, task list, or acceptance criteria artifact |

> **No artifact?** The Auditor requires an explicit artifact (plan, checklist, ticket). If none exists, it will ask before proceeding.

## Precedence

1. **Your project's** instructions (`AGENTS.md`, team rules, IDE rules) override this kit when they conflict.
2. This kit supplies defaults and structure; keep project-specific policy in the **target repo** after you install the kit there.

## Cross-IDE use

The same workspace folder can be opened in **VS Code**, **VS Code Insiders**, or **Cursor**. Run install and validation from the **integrated terminal** (PowerShell or bash as documented in `docs/INSTALL.md`). This kit does not rely on `.vscode/tasks.json`.

## Standards

- Prefer clarity over cleverness
- Verify repo conventions before acting
- Keep changes small and reviewable
- Ask before destructive actions
- Do not touch secrets or generated files unless explicitly requested
