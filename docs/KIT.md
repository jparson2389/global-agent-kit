# Universal agent kit

This folder is a **portable kit** of markdown instructions for AI-assisted development: personas (`agents/`), workflows (`skills/`), always-on constraints (`rules/`), playbooks (`commands/`), and starters (`templates/`). In the **global-agent-kit** repository, that portable tree lives under **`.agents/`** (for example `.agents/agents/`). After **`scripts/install`**, the same layout appears as **`TARGET/.agents/`** in a consumer repo. Paths below are **logical** (e.g. `agents/`) unless noted as repo-relative.

## What each directory is for

<!-- prettier-ignore-start -->
| Directory    | Role                                                                                                                             |
|--------------|----------------------------------------------------------------------------------------------------------------------------------|
| `agents/`    | Personas: when to use them, how they behave, what they avoid. Use for routing and tone, not for duplicating every rule.          |
| `skills/`    | Focused procedures (often `SKILL.md` per skill) with steps and expected outputs. Load when the task matches the skill's trigger. |
| `rules/`     | Stable standards (safety, code quality, output format). Treat as always-on unless the product overrides them in the target repo. |
| `commands/`  | Named playbooks (plan, build, ship) for repeatable multi-step actions.                                                           |
| `templates/` | Patterns for **new** agent, skill, rule, or command files so additions stay consistent.                                          |
<!-- prettier-ignore-end -->

## Suggested read order (for an AI)

1. Target repo's own `AGENTS.md` and project rules (if any).
2. This kit's `AGENTS.md` (index + routing table + standards).
3. `rules/` for hard constraints.
4. Pick **one** `agents/` file if the task fits a persona; otherwise use `agents/generalist.md`.
5. Pull in a `skills/` file when the task matches its "when to use" / trigger.
6. Use `commands/` when the user names a command or asks for that playbook.

## The 200-line convention

Every agent file in `agents/` and every `SKILL.md` in `skills/` must be at least **200 lines** of substantive content. This is not a padding requirement — it is a minimum depth standard. A file that meets the line count should contain:

- A clear **mandate** and **core philosophy** (what this agent or skill is for, and what it is _not_ for)
- **Key responsibilities** with enough detail to act on without further clarification
- A **workflow** or phase-by-phase procedure
- A **scenario bank** with 3–6 realistic examples that show branching behavior
- **Handoffs** to related agents and skills (who to route to, what to provide)
- **Anti-patterns** to avoid (the failure modes most likely to be hit)
- **Success metrics** or completion checklist

Files that fall below 200 lines are stubs: they communicate intent but not enough detail to guide reliable behavior. The validator (`scripts/validate-kit.ps1` / `validate-kit.sh`) warns on any file below this threshold; use `-Strict` / `--strict` to fail the run in CI. See [`docs/TOOLING.md`](TOOLING.md).

### Why this matters

Agents and skills are read by AI systems under time and context pressure. Vague or thin files produce vague or thin behavior. A handbook-scale file gives the AI enough grounding to:

- Recognize edge cases and apply judgment
- Know when to hand off rather than proceeding
- Produce consistent, predictable output across different prompts and contexts

## How subagents relate to skills

**Agents** describe _who_ is doing the work — the persona, mandate, judgment criteria, and boundaries. They define routing (when to use this agent) and handoffs (when to route away).

**Skills** describe _how_ to do a class of work — step-by-step procedures, branching logic, evidence standards, and completion criteria. They are invoked _within_ an agent's context when the task matches the skill's trigger.

The relationship is:

```text
Agent (who)
  └─ identifies task type
  └─ invokes Skill (how) when task matches skill's trigger
  └─ applies skill steps within its own behavioral constraints
  └─ hands off to another Agent when the work crosses mandate boundaries
```

Example: the **Debugger** agent invokes the `skills/debugging/SKILL.md` for the step-by-step procedure. But the Debugger's mandate (when to start, when to hand off to Incident Responder, how to communicate hypotheses) lives in the agent file — not the skill. The skill is reusable across agents; the agent's judgment about scope and handoffs is not.

### Composing agents and skills

Some tasks benefit from explicit composition:

<!-- prettier-ignore-start -->
| Pattern               | Example                                                   |
|-----------------------|-----------------------------------------------------------|
| Agent → Skill         | Debugger invokes debugging skill for repro ladder         |
| Agent → Agent         | Planner hands plan to Skeptic before baselining           |
| Agent → Skill → Agent | Generalist uses discovery skill, then routes to Architect |
| Parallel agents       | Helicopter + Skeptic run simultaneously on a large plan   |
<!-- prettier-ignore-end -->

Skills can also name which agents they compose with. Look for **Composes with** sections in `SKILL.md` files.

## Installing into another project

Use `scripts/install.ps1` or `scripts/install.sh` with a **target directory** (the other repo's root). The installer installs the portable tree into **`TARGET/.agents/`**, optionally copies **handbook** **`docs/`** to **`TARGET/docs`**, and can **project** skills/rules into IDE-native paths (`--ide cursor`, etc.). Validators scan **`.agents/`** in this repo. See **[INSTALL.md](INSTALL.md)** and **[IDE-ARTIFACTS.md](IDE-ARTIFACTS.md)**.

**Project-specific rules** belong in the **target repo** after install — for example extra `rules/*.md`, `.cursor/rules`, or additions to that repo's `AGENTS.md`. Do not fork the whole kit for small project tweaks; merge kit + local overrides instead.

## Adding new agents and skills

When adding a new agent to `.agents/agents/` (logical `agents/`):

1. Use the template in `templates/` as a starting point.
2. Meet the 200-line minimum with substantive content (see §The 200-line convention above).
3. Add a row to the routing table in `AGENTS.md` and `docs/SUBAGENTS.md`.
4. Link to related agents in the Handoffs section.
5. Run the validator to confirm line count.

When adding a new skill to `.agents/skills/`:

1. Create a `skills/<name>/SKILL.md`.
2. Include: scope, trigger condition, branching paths, evidence ladder, failure modes, cross-stack notes, 2–3 worked examples, composes-with links, and a completion checklist.
3. Reference the skill from any agent whose mandate overlaps with it.
4. Run the validator.

## Precedence (conceptual)

1. **Target repo** policies (team rules, `AGENTS.md`, `CLAUDE.md`, `.cursor/rules`, etc.) win on conflict.
2. **This kit** provides defaults and structure.
3. If something is ambiguous, prefer explicit instructions in the target repo over kit defaults.

## Version

Track the kit version in the root `AGENTS.md` frontmatter (`version`). Current version: `0.2.1`. Bump the minor version when adding agents or skills; bump the patch for corrections and clarifications.

## Directory map (current)

Repository layout (portable kit under **`.agents/`**):

```text
.agents/
  agents/          — persona *.md
  skills/          — */SKILL.md
  rules/           — always-on constraints
  commands/        — named operational playbooks
  templates/       — starters for new files

docs/          — KIT.md, SUBAGENTS.md, TOOLING.md, INSTALL.md, IDE-ARTIFACTS.md (repo root)
scripts/       — install and validate scripts
tasks/         — planning checklists (repo root)
```

## End-to-end walkthrough (example: flaky CI test)

This fictional pass checks that **agents**, **skills**, and **handoffs** connect without gaps. Paths are kit-relative.

**Situation:** A test passes locally but fails intermittently on CI.

<!-- prettier-ignore-start -->
| Step | Kit artifact                                                                  | Role                                                                                                               |
|------|-------------------------------------------------------------------------------|--------------------------------------------------------------------------------------------------------------------|
| 1    | [`agents/debugger.md`](../.agents/agents/debugger.md)                         | **Debugger** owns diagnosis: repro ladder, hypothesis matrix, when to escalate.                                    |
| 2    | [`skills/testing/SKILL.md`](../.agents/skills/testing/SKILL.md)               | Find authoritative test/lint commands (README, CI YAML); run the **narrowest** scope; capture the **first** error. |
| 3    | [`skills/debugging/SKILL.md`](../.agents/skills/debugging/SKILL.md)           | Follow the **flaky** branch: stress the single test, rule out shared state / time / parallelism.                   |
| 4    | [`skills/implementation/SKILL.md`](../.agents/skills/implementation/SKILL.md) | Minimal fix (deterministic wait, isolated fixtures, race fix).                                                     |
| 5    | [`agents/reviewer.md`](../.agents/agents/reviewer.md)                         | Review diff; apply **severity** rubric; invoke **Security Reviewer** only if auth/logging/secrets changed.         |
| 6    | [`skills/release/SKILL.md`](../.agents/skills/release/SKILL.md)               | If the fix ships with flags, migrations, or user-visible behavior, confirm notes and rollback story.               |
<!-- prettier-ignore-end -->

**Escalations (only if needed):**

- **Integrationist** ([`agents/integrationist.md`](../.agents/agents/integrationist.md)) — timeouts, retries, or partner contracts explain the flake.
- **Performance Investigator** ([`agents/performance-investigator.md`](../.agents/agents/performance-investigator.md)) — flake is **slow-path** or saturation, after correctness is understood.
- **Incident Responder** ([`agents/incident-responder.md`](../.agents/agents/incident-responder.md)) — CI is blocking **all** merges or production is affected; stabilize and communicate first.

**Commands:** [`commands/test.md`](../.agents/commands/test.md) aligns with the testing skill; [`commands/review.md`](../.agents/commands/review.md) with reviewer-shaped output.

**Validator:** Run `scripts/validate-kit.ps1` or `validate-kit.sh` after editing agents/skills; use `-Strict` / `--strict` in CI to enforce the 200-line minimum. See [`docs/TOOLING.md`](TOOLING.md).
