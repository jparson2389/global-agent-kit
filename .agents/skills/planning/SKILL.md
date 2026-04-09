---
name: planning
description: >-
    Turn goals and constraints into ordered tasks with verification, risks, and handoffs
    to discovery, implementation, testing, and release skills.
---

# Planning Skill

This skill produces **actionable plans**: clear goals, **ordered** work units,
**verification** per step, **risks**, and explicit **unknowns**—so execution skills do
not improvise scope. It follows **Agent Skills**
([agentskills.io](https://agentskills.io/what-are-skills)): YAML `name`/`description`
support **discovery**; **activation** loads full instructions; optional
**`references/`** (templates for ADRs, RFCs) or **`assets/`** (checklist PDFs) can live
beside `SKILL.md` for org-specific planning norms.

## Scope

### In scope

- **Decomposing** multi-step work (features, refactors, migrations, investigations).
- Surfacing **decision points** and **dependencies** between tasks.
- Assigning **verification** criteria: tests, commands, sign-offs, or observable
  outcomes.
- **Risk and fallback** sections: what could go wrong, how to detect it early.
- **Sequencing**: what must happen before what; parallel vs serial work.

### Out of scope (hand off)

- **Writing production code** → **implementation** skill after plan approval.
- **Exploring an unfamiliar repo** with no goal yet → **discovery** skill first.
- **Debugging** a specific failure → **debugging** skill; planning may follow to
  structure a fix rollout.
- **Architecture decisions** that need deep tradeoff analysis → **Architect** subagent
  input feeding the plan.
- **Incident response** → **incident-responder** skill; planning for **post-incident**
  follow-ups is in scope once stable.

## Branching: type of plan

Choose early; state it in the output header.

1. **Greenfield / feature plan**
    - Needs: requirements slice, API or UX contract, **testing** strategy, **release**
      notes.

2. **Bugfix / hotfix plan**
    - Needs: **repro**, **rollback**, smallest safe change, verification on **staging**
      if applicable.

3. **Migration / data plan**
    - Needs: **backfill** order, **idempotency**, **downtime** window,
      **reconciliation** checks.

4. **Refactor plan**
    - Needs: **behavior parity** definition, incremental steps, **testing** after each
      slice.

5. **Research / spike plan**
    - Needs: time-box, **questions** to answer, **deliverable** (doc, prototype),
      **exit** criteria.

If the user mixes types, **split** into phases with different verification styles.

## Evidence ladder (planning quality)

Plans get stronger in this order:

1. **User goal** restated in one paragraph (shared understanding).
2. **Constraints** listed (time, stack, compliance, “must not break X”).
3. **Unknowns** explicitly named with **who** resolves them.
4. **Tasks** each have **verification**—not “done when it feels done.”
5. **Risks** have **mitigations** or **triggers** (“if Y, then Z”).
6. **Rollback** or **abort** path for high-risk steps.

Plans that skip (3) tend to fail in the middle; plans that skip (5) fail in production.

## Failure modes and responses

<!-- prettier-ignore-start -->
| Symptom                            | Likely cause          | Response                                       |
|------------------------------------|-----------------------|------------------------------------------------|
| Tasks too large (“implement auth”) | Missing decomposition | Break into verifiable slices                   |
| No owner for decisions             | Ambiguous roles       | Add **Decision:** lines or ask user            |
| Verification is vague (“works”)    | Untestable criteria   | Replace with command, test name, or observable |
| Plan ignores CI/deploy             | Ops blind spot        | Add **release** / **testing** steps            |
| Endless tasks                      | Scope creep           | **MVP** slice + **defer** list                 |
<!-- prettier-ignore-end -->

## Cross-stack notes

Planning is stack-agnostic, but **verification** should name **real** artifacts:

- **Web:** routes, feature flags, e2e suite names if they exist.
- **Mobile:** store submission, **versionCode**, staged rollout.
- **Data:** migration files, **batch job** names, **idempotency** keys.
- **APIs:** version bumps, **OpenAPI** diff, consumer notification.

Avoid generic “run tests” without pointing to **how this repo** runs them—use
**discovery** output when unknown.

## Worked example A — Feature with API + UI

**Goal:** Add “export CSV” to dashboard.

**Plan sketch:**

1. **Discovery** (if needed): locate export patterns, auth middleware, existing CSV
   utilities.
2. **Contract:** define endpoint, **pagination**, **max rows**, error shape;
   **Integrationist** if external.
3. **Backend:** implement handler + **tests**; verify with **testing** skill commands.
4. **Frontend:** wire button + **loading** + **errors**; verify manually or e2e.
5. **Docs:** user-facing blurb in help; **documentation** skill.
6. **Release:** changelog, **feature flag** if risky; **release** skill.

**Risks:** memory on large exports → **streaming**; authz → **Security Reviewer**
spot-check.

## Worked example B — Database migration

**Goal:** Add non-null column with default.

**Plan:**

1. **Phase 1:** Add nullable column + **backfill** job or **dual-write**; verify row
   counts.
2. **Phase 2:** Enforce **NOT NULL** after backfill complete; verify **constraint**
   migration.
3. **Rollback:** how to revert **without** data loss; **feature** off switch if app
   reads column.

**Verification:** SQL counts, **staging** dry-run, **application** reads correct
default.

## Worked example C — Time-boxed spike

**Goal:** “Can we use library L for parsing?”

**Plan:**

1. **Spike duration:** e.g. 4 hours.
2. **Deliverable:** small benchmark or **fixture** parser + **notes** on license and
   bundle size.
3. **Exit:** **go/no-go** criteria (performance floor, maintenance signal).
4. **Hand off:** if **go**, create **implementation** tasks; if **no-go**, document
   alternatives.

## Composes-with

- **discovery** — Facts before planning when repo is unfamiliar.
- **implementation** — Executes approved tasks; keeps diffs aligned with plan.
- **testing** — Verification hooks; defines what “green” means per task.
- **debugging** — When plan assumed wrong behavior; revise plan after root cause.
- **documentation** — Communicates plan outcomes to humans.
- **release** — Shipping, versioning, rollout when plan reaches “done.”

Subagents: **Architect** (boundaries), **Skeptic** (pre-mortem on risky plans),
**Planner** subagent alias in this kit.

## Progressive disclosure (Agent Skills)

Keep YAML `description` accurate: **ordering and verification**, not coding.

```text
planning/
├── SKILL.md
├── references/   # optional: ADR template, RFC outline
└── assets/       # optional: diagram sources
```

## Plan template (use in output)

**Goal:** …

**Constraints:** …

**Out of scope:** …

**Unknowns / decisions:**

<!-- prettier-ignore-start -->
| Item | Owner | Due |
| ---- | ----- | --- |
<!-- prettier-ignore-end -->

**Tasks (ordered):**

1. … — **Verify:** …
2. … — **Verify:** …

**Risks & mitigations:** …

**Rollback / abort:** …

**Follow-up (defer):** …

## Skeptic handoff (optional)

For high-stakes plans, add a **pre-mortem** prompt:

- “This plan fails most often because \_\_\_.”
- “Earliest signal of failure: \_\_\_.”

Aligns with **Skeptic** subagent without duplicating full persona prose.

## Output contract

Always end with:

**Summary:** One paragraph—what will be true when the plan succeeds.

**Tasks:** Numbered with **Verify** lines.

**Risks:** Bulleted; include **triggers**.

**Next skill:** Which skill activates first (often **discovery** or **implementation**).

## Trigger phrases

- “plan this”, “break this down”, “ordered steps”, “roadmap”, “what first”, “phases”

## Completion checklist

- [ ] Every task has **testable** or **observable** verification.
- [ ] **Unknowns** are explicit, not smuggled as assumptions.
- [ ] **Rollback** or **abort** exists for risky steps.
- [ ] **Scope** boundaries clear (MVP vs later).
- [ ] Handoffs to other skills named where needed.

## Skill verification (meta)

- Plan does not **invent** repo facts—**discovery** cited or marked TBD.
- Verification strings are **specific** enough that another agent can execute without
  telepathy.

## When to pause and ask the user

Ask before finalizing when:

- **Priority** conflicts (speed vs correctness vs scope).
- **Legal/compliance** constraints unclear.
- **Breaking changes** affect external customers without a comms owner.

Offer a **default plan** and risks if the user wants to move fast.

## Pairing with implementation

Plans should be **stable** enough to implement without constant renegotiation. When
reality **invalidates** a task:

- **Revise** the plan explicitly; do not silently expand scope in **implementation**.

## Metrics for “good enough” planning

- **Hours saved** from avoided rework (subjective but real).
- **Fewer** “what did we mean?” questions mid-implementation.
- **Predictable** verification: CI matches plan’s definition of done.
