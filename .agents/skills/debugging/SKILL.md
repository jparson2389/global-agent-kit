---
name: debugging
description: >-
    Reproduce failures, narrow hypotheses with evidence, apply minimal fixes, and verify
    with regression checks; pairs with testing and implementation skills.
---

# Debugging Skill

This skill defines a **repeatable debugging workflow**: turn “something is wrong” into a
**reproducible signal**, isolate **root cause** with evidence, ship a **minimal fix**,
and prove resolution without reintroducing regressions. It follows the **Agent Skills**
model ([agentskills.io](https://agentskills.io/what-are-skills)): YAML
`name`/`description` support **discovery**; full instructions load on **activation**;
optional **`references/`** (e.g. stack-specific traps) can extend this folder without
bloating `SKILL.md`.

## Scope

### In scope

- **Failing tests**, **runtime errors**, **incorrect behavior**, **flaky** symptoms, and
  **regressions** after changes.
- Building a **minimal repro** (test case, script, or logged sequence).
- **Root-cause explanation** tied to code paths, data, timing, or environment—not
  guesses.
- **Minimal fix** plus **verification** (tests, lint, targeted runtime check).

### Out of scope (hand off)

- **Production outage** with active user impact → **incident-responder** skill first
  (stabilize, communicate), then return here for deep diagnosis.
- **Systemic performance** investigation (p99, profiling) → **Performance Investigator**
  subagent.
- **Security incidents** or suspected exploit paths → **Security Reviewer** subagent; do
  not build attack payloads.
- **Ambiguous product requirements** → **planning** skill or user clarification before
  coding.
- **Large refactors** framed as “debugging” → **refactoring** skill with an explicit
  plan.

## Branching: pick a debugging lane

1. **Can you reproduce at all?**
    - **No** → gather **version**, **config**, **inputs**, **logs**; reproduce in
      **clean** env or CI log first.
    - **Yes** → continue.

2. **Is the failure deterministic?**
    - **Yes** → binary search: **recent commits**, **feature flags**, **data** subsets.
    - **No (flaky)** → see **Flaky and non-deterministic** branch below.

3. **Is the bug in your code vs dependency vs environment?**
    - Reproduce with **smallest** code path; **isolate** dependency version; compare
      **local vs CI**.

4. **Did something external change?** (API, DB, clock, locale)
    - Capture **timestamps** and **contract** assumptions; involve **Integrationist** if
      wire/protocol.

Document your lane in the output so the next agent does not repeat dead ends.

## Evidence ladder (debugging-specific)

Strongest first; stop when cause is actionable:

1. **Failing automated test** with assertion message (or add one).
2. **Stack trace** with symbols and line numbers (not minified-only in prod—use source
   maps or reproduce locally).
3. **Structured logs** with correlation/request IDs across services.
4. **Reversible experiments**: one variable at a time (config toggle, stub, smaller
   input).
5. **Binary search** on history (`git bisect` when git history applies and scope is
   commit-level).
6. **Debugger breakpoints** / step-through when logic is complex and tests are thin.

Weak evidence (“I think it’s caching”) requires **measurement** (timing, cache key,
second request) before editing.

## Failure modes and responses

<!-- prettier-ignore-start -->
| Symptom                        | Likely cause               | Response                                                         |
| ------------------------------ | -------------------------- | ---------------------------------------------------------------- |
| Fix “works” but test still red | Wrong test or wrong fix    | Re-read assertion; ensure test matches user intent               |
| Cannot reproduce locally       | Env, data, timing          | Match CI matrix, seed, time zone, feature flags                  |
| Flaky pass/fail                | Race, shared state, async  | **testing** skill for isolation; deterministic waits; quarantine |
| Error only in prod             | Data scale, config, deploy | Compare configs; use **discovery** for runtime paths             |
| Bug returns after weeks        | Missing regression test    | Add regression test; document invariant                          |
| OOM or timeout                 | Hot path, N+1, deadlock    | **Performance Investigator** or **Integrationist**               |
<!-- prettier-ignore-end -->

## Cross-stack notes

- **Web frontends:** Reproduce in **one browser** first; check **network tab** for
  4xx/5xx and CORS; verify **build** vs **dev** differences.
- **Node / JS:** Watch **async** errors swallowed by promises; unhandled rejection logs.
- **Python:** Virtualenv mismatch; import order; **warnings** as errors in CI.
- **Ruby / Rails:** Check **logs/test.log**, **Spring** preloading, **order-dependent**
  examples.
- **Go:** Race detector (`-race`) for concurrency bugs; **context** cancellation.
- **Rust:** `assert_eq!` vs **floating**; **unsafe** blocks—escalate review.
- **Mobile:** Device-specific; **permissions**; **background** threads.

Always prefer **repo’s own test commands** from README or CI config over generic
guesses.

## Worked example A — Red test after refactor

**Situation:** Unit test fails with assertion on returned DTO shape.

1. **Reproduce:** Run single test file; capture full diff in assertion.
2. **Isolate:** Compare expected fixture to actual serializer output; grep for renamed
   field.
3. **Fix:** Update mapper **or** test—only if product says rename is intentional; else
   fix mapper.
4. **Verify:** Run module tests + **testing** skill narrow suite.
5. **Output:** Cause (field rename), files touched, verification commands.

## Worked example B — 500 only in staging

**Situation:** Endpoint works locally, fails in staging with 500.

1. **Gather:** Staging **logs**, **release** version, **migration** status, **secrets**
   presence.
2. **Hypothesize:** Missing env var, DB migration not applied, wrong **feature flag**.
3. **Verify:** Compare **staging** config to docs; read deploy pipeline for migration
   step.
4. **Fix:** Config or migration order—minimal change; coordinate **release** if deploy
   process gap.
5. **Output:** Root cause class (env/deploy), not “staging is weird.”

## Worked example C — Flaky CI test

**Situation:** Test passes locally, fails 10% in CI.

1. **Capture:** CI log snippet with **seed** or **order** if available.
2. **Look for:** shared **global** state, **time** dependence, **port** collisions,
   **parallel** examples without isolation.
3. **Mitigate:** **testing** skill—fix isolation, freeze clock, retry policy only if
   root cause fixed.
4. **Verify:** Run flaky test in loop locally or stress job; document **quarantine**
   only as last resort with owner.

## Composes-with

- **discovery** — When you lack repo layout, test commands, or service map.
- **testing** — How to run the right checks; flaky test policy; CI parity.
- **implementation** — Minimal fix once cause is proven; avoid scope creep.
- **planning** — When fix requires phased rollout or multiple owners.
- **documentation** — If user-facing behavior or troubleshooting steps change.
- **release** — When fix requires coordinated deploy, migrations, or flags.

Subagents: **Debugger** (alias workflow in this kit), **Performance Investigator**,
**Integrationist**, **Incident Responder**, **Security Reviewer** (security-sensitive
bugs).

## Progressive disclosure (Agent Skills)

- Keep YAML `description` honest: this skill is for **diagnosis and minimal fix**, not
  greenfield design.
- Optional `references/` for **team-specific** failure catalogs (e.g. “known queue stuck
  states”).

```text
debugging/
├── SKILL.md
├── references/   # optional: playbooks, stack quirks
└── scripts/      # optional: repro helpers (non-destructive)
```

## Hypothesis matrix (template)

<!-- prettier-ignore-start -->
| #   | Hypothesis             | Would show as…         | Falsify with…         |
| --- | ---------------------- | ---------------------- | --------------------- |
| 1   | Wrong input validation | 4xx on edge payload    | Minimal repro request |
| 2   | Regression in dep      | Passes on lockfile pin | Diff lockfile test    |
| 3   | Race in async          | Rare failure           | Stress test, `-race`  |
<!-- prettier-ignore-end -->

Update the matrix as you learn; delete rows when falsified.

## Flaky and non-deterministic branch

- **Separate** flaky from **environmental** (slow CI) vs **logic** (race).
- Prefer **deterministic** tests: fake clock, controlled I/O, no real network.
- **Concurrency:** reproduce with **parallelism** locally; use tooling (`-race`, thread
  sanitizer) where available.
- **Quarantine:** only with **ticket**, **owner**, and **deadline**—never silent skip.

## Output contract

**Issue:** What failed and how you reproduced it (commands, inputs).

**Cause:** Mechanism-level explanation (which code path, which assumption broke).

**Fix:** Files changed and why minimal.

**Verified:** Commands run; before/after test names or log markers.

**Follow-ups:** Tests to add, **monitoring** gaps, **docs** updates, other skills.

## Trigger phrases

- “failing test”, “stack trace”, “bug”, “regression”, “flaky”, “why does this fail”,
  “works on my machine”

## Completion checklist

- [ ] Repro is **minimal** or fully **documented** if environment-heavy.
- [ ] Cause is **evidence-backed**, not a hunch.
- [ ] Fix is **minimal**; no bundled refactors.
- [ ] **Regression** guard in place (test or monitored invariant).
- [ ] Verification commands **listed** with outcomes.
- [ ] Handoffs noted when scope exceeds debugging.

## Skill verification (meta)

- Repro steps match what a peer could replay.
- Cause links to **specific** lines or configs when possible.
- Flaky issues are **not** “fixed” by only increasing retries without addressing cause.

## When to pause and ask the user

Stop and ask rather than shipping a speculative fix when:

- **Business rules** are ambiguous (who is allowed to do what; money calculations).
- **Data repair** could destroy production information (mass updates, destructive
  migrations).
- **Security** implications are unclear (auth bypass, privilege escalation).
- You need **credentials**, **VPN**, or **production-only** access you do not have.

Record the **question**, a **default** if they want speed, and what **evidence** would
resolve it.

## Observability shortcuts (when logs exist)

- Correlate **request ID** across services before reading random log chunks.
- Compare **error rate** and **latency** dashboards around the **first failure
  timestamp**.
- For **feature flags**, log **flag state** at decision points—not only at startup.

These shortcuts support debugging but do not replace a **minimal repro** when code must
change.

## Pairing with implementation

After root cause is clear, **implementation** should:

- Keep the **smallest** diff that fixes the mechanism you proved.
- Add or tighten **tests** that fail on regression.
- Avoid **opportunistic** refactors in the same PR unless requested.

Debugging owns **truth about failure**; implementation owns **safe delivery** of the
fix.
