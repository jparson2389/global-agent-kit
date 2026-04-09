# Task list: Deepen universal agent kit

Implementation checklist for the **deepen universal agent kit** plan (Cursor plan file `deepen_universal_agent_kit_9603a17d.plan.md` in your `.cursor/plans` if saved there): handbook-scale **subagents** (`agents/*.md`) and **skills** (`skills/*/SKILL.md`), each **at least 200 lines** of substantive content, plus new universal subagents, indexing, and optional validation.

**No git / no feature branch** (local-only). Task 0.0 omitted.

## Relevant Files

- [`agents/*.md`](agents/) — Five existing subagents expanded; creative-set **plus** user-named: `perfectionist`, `performance-optimizer` (vs investigator), `helicopter`, `auditor` (see plan table)
- [`skills/*/SKILL.md`](skills/) — All eight skills expanded to ≥200 lines each
- [`AGENTS.md`](AGENTS.md) — Subagent routing table, version bump to `0.2.0`
- [`docs/KIT.md`](docs/KIT.md) — 200-line convention; how subagents relate to skills
- [`docs/SUBAGENTS.md`](docs/SUBAGENTS.md) — Optional dedicated routing doc (or fold into KIT)
- [`docs/TOOLING.md`](docs/TOOLING.md) — Pointers / troubleshooting as needed
- [`scripts/validate-kit.ps1`](scripts/validate-kit.ps1), [`scripts/validate-kit.sh`](scripts/validate-kit.sh) — Optional line-count warning for agents/skills

### Notes

- **Minimum 200 lines** per subagent file and per `SKILL.md`; prefer scenario banks, branching, and handoffs over filler.
- Optional passes on [`rules/`](rules/) and [`commands/`](commands/) only where they support agents/skills—do not duplicate long prose.
- Check off sub-tasks as you complete them (`- [ ]` → `- [x]`).

## Instructions for Completing Tasks

Update this file after each sub-task, not only after whole parent tasks.

## Tasks

- [x] **1.0 New universal subagents (handbook-scale, ≥200 lines each)**
    - [x] 1.1 Add [`agents/architect.md`](agents/architect.md) — boundaries, tradeoffs, interfaces, evolutionary design
    - [x] 1.2 Add [`agents/security-reviewer.md`](agents/security-reviewer.md) — secrets, authz, dependencies, safe logging (no exploit tutorials)
    - [x] 1.3 Add [`agents/integrationist.md`](agents/integrationist.md) — contracts, idempotency, timeouts, versioning, webhooks (abstract)
    - [x] 1.4 Add [`agents/performance-investigator.md`](agents/performance-investigator.md) — baselines, regression mindset, profiling discipline
    - [x] 1.5 Add [`agents/incident-responder.md`](agents/incident-responder.md) — stabilize → bisect → communicate (universal loop)
    - [x] 1.6 Add [`agents/skeptic.md`](agents/skeptic.md) — pre-mortem, assumption audit, constructive challenge
    - [x] 1.7 _(Optional)_ Add [`agents/mentor.md`](agents/mentor.md) — teaching tiers, Socratic depth
    - [x] 1.8 Add [`agents/perfectionist.md`](agents/perfectionist.md) — craft/polish; boundaries vs endless refinement
    - [x] 1.9 Add [`agents/performance-optimizer.md`](agents/performance-optimizer.md) — codebase scan for perf opportunities (**not** the same as investigator in 1.4)
    - [x] 1.10 Add [`agents/helicopter.md`](agents/helicopter.md) — big-picture / risk scan only; hand off for deep work
    - [x] 1.11 Add [`agents/auditor.md`](agents/auditor.md) — post-claim verification vs plan/task list; proof per item; **if no list/plan artifact, ask user for clarification** (do not invent checklist)

- [x] **2.0 Expand existing subagents (≥200 lines each)**
    - [x] 2.1 [`agents/generalist.md`](agents/generalist.md) — mandate, mental model, workflow, scenario bank, handoffs
    - [x] 2.2 [`agents/planner.md`](agents/planner.md) — phases, gates, output contract, skeptic handoff
    - [x] 2.3 [`agents/researcher.md`](agents/researcher.md) — evidence quality, source triage, synthesis template
    - [x] 2.4 [`agents/reviewer.md`](agents/reviewer.md) — severity rubric, security-reviewer handoff, review report shape
    - [x] 2.5 [`agents/debugger.md`](agents/debugger.md) — repro ladder, hypothesis matrix, incident handoff

- [x] **3.0 Deepen skills (≥200 lines per `SKILL.md`)**
    - [x] 3.1 [`skills/debugging/SKILL.md`](skills/debugging/SKILL.md)
    - [x] 3.2 [`skills/testing/SKILL.md`](skills/testing/SKILL.md)
    - [x] 3.3 [`skills/implementation/SKILL.md`](skills/implementation/SKILL.md)
    - [x] 3.4 [`skills/discovery/SKILL.md`](skills/discovery/SKILL.md)
    - [x] 3.5 [`skills/planning/SKILL.md`](skills/planning/SKILL.md)
    - [x] 3.6 [`skills/release/SKILL.md`](skills/release/SKILL.md)
    - [x] 3.7 [`skills/documentation/SKILL.md`](skills/documentation/SKILL.md)
    - [x] 3.8 [`skills/refactoring/SKILL.md`](skills/refactoring/SKILL.md)

    _Each skill: scope, branching, evidence ladder, failure modes, cross-stack notes, 2–3 worked examples, composes-with links, completion checklist._

- [x] **4.0 Index and documentation**
    - [x] 4.1 Update [`AGENTS.md`](AGENTS.md) — subagent routing table; bump `version` to `0.2.0`
    - [x] 4.2 Extend [`docs/KIT.md`](docs/KIT.md) — 200-line convention; how subagents relate to skills
    - [x] 4.3 Add or extend routing doc — [`docs/SUBAGENTS.md`](docs/SUBAGENTS.md) _or_ fold into KIT (choose one)
    - [x] 4.4 Touch [`docs/TOOLING.md`](docs/TOOLING.md) — short pointer to subagent list / troubleshooting if needed

- [x] **5.0 Validation and optional secondary passes**
    - [x] 5.1 Extend [`scripts/validate-kit.ps1`](scripts/validate-kit.ps1) / [`validate-kit.sh`](scripts/validate-kit.sh) — warn if any agent or skill file is under 200 lines (non-blocking unless you tighten)
    - [x] 5.2 _(Optional)_ Expand [`rules/*.md`](rules/) only where agents/skills reference them
    - [x] 5.3 _(Optional)_ Deepen [`commands/*.md`](commands/) after agents/skills are stable

- [x] **6.0 Final pass**
    - [x] 6.1 Run validator; spot-check line counts and cross-links
    - [x] 6.2 Walk one fictional scenario end-to-end (e.g. flaky test) using only linked subagents/skills; fix gaps
