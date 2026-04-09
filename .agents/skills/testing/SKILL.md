---
name: testing
description: >-
    Discover and run the right lint, typecheck, and test commands for the repo;
    interpret failures, narrow scope, and coordinate with debugging and implementation.
---

# Testing Skill

This skill turns “verify the change” into a **repeatable, evidence-first** routine:
discover **how this repo tests**, run **narrow** checks first, **escalate** scope when
appropriate, and **report** failures in a way **debugging** can act on. It aligns with
**Agent Skills** ([agentskills.io](https://agentskills.io/what-are-skills)):
**discovery** uses YAML `name`/`description`; **activation** loads full instructions;
optional **`scripts/`** (e.g. `ci-local.sh`) or **`references/`** (CI job YAML excerpts)
belong beside `SKILL.md` when teams want portable, version-controlled verification.

## Scope

### In scope

- Finding **authoritative** test/lint/typecheck commands from README, `package.json`,
  `Makefile`, CI config, etc.
- Running **targeted** checks (single file, single test name, one package) before
  whole-suite runs.
- **Interpreting** failures: first meaningful error, not thousands of lines of noise.
- **CI parity**: matching local commands to pipeline steps when feasible.
- **Flaky test** handling policy: isolation, quarantine rules, ownership—coordinated
  with **debugging**.

### Out of scope (hand off)

- **Root-cause code fix** for a bug → **debugging** skill after a failing signal exists.
- **Writing production code** → **implementation** skill.
- **Designing a test strategy** for a multi-month initiative → **planning** skill.
- **Performance benchmarking** and profiling → **Performance Investigator** subagent.
- **Security testing** (penetration, exploit validation) → **Security Reviewer**; this
  skill covers **automated** security linters only if already in repo.

## Branching: choose verification depth

1. **What changed?**
    - **Single module** → run narrowest tests touching that module first.
    - **Shared library / API surface** → run broader **contract** tests or package
      suite.

2. **Is the repo multi-package / monorepo?**
    - **Yes** → identify **workspace** tool (Nx, Turborepo, Cargo workspace, etc.) and
      use **filter** flags.
    - **No** → still prefer **file-scoped** runs when available.

3. **Did CI fail but local pass?**
    - Branch to **environment parity**: OS, Node version, DB, env vars, parallelism,
      **timezone**.

4. **Lint vs test failure?**
    - **Lint first** when cheap—fast signal; **tests** for behavior. **Typecheck** when
      types are the contract.

Record the branch in output so reruns are predictable.

## Evidence ladder (testing-specific)

1. **Command source cited** (file path: e.g. `.github/workflows/ci.yml`, `Makefile`).
2. **Smallest** command that could fail (single test, one directory).
3. **Full** or **default** suite when risk warrants (release branch, lockfile change,
   codegen).
4. **Artifacts**: if integration tests need services, note **docker-compose** or
   **skipped** with reason.

Avoid “tests passed” without naming **which** command; CI and local differ.

## Failure modes and responses

<!-- prettier-ignore-start -->
| Symptom                        | Likely cause             | Response                                                       |
| ------------------------------ | ------------------------ | -------------------------------------------------------------- |
| Thousands of lines of failures | Cascading compile error  | Scroll to **first** compiler/type error                        |
| Only CI fails                  | Env, flake, parallelism  | Reproduce job container or matrix                              |
| Timeout in CI                  | Slow suite, deadlocks    | Split job, mark slow tests, **debugging**                      |
| Lint fails everywhere          | Formatter drift          | Run formatter **once** if repo standard; avoid unrelated files |
| “No tests found”               | Wrong cwd or pattern     | Re-read README; **discovery** for layout                       |
| Pass locally, fail in PR       | Merge base, shared state | Rebase; check **order** of migrations                          |
<!-- prettier-ignore-end -->

## Cross-stack notes

- **JavaScript / TypeScript:** `npm test`, `pnpm test`, `yarn test`; **Vitest/Jest**
  file filters; **ESLint** + **Prettier** separation.
- **Python:** `pytest` path limits; **`tox`** / **`nox`** matrices; **ruff** vs
  **flake8** per project.
- **Ruby:** `bin/rspec` path; **Spring** issues; **parallel_tests** nondeterminism.
- **Go:** `go test ./...` vs package path; **`-race`** for concurrency-sensitive
  changes.
- **Rust:** `cargo test` **package** or **test name** filter; **integration** tests in
  `tests/`.
- **.NET:** `dotnet test` **solution**/**project** filters.
- **Docker-first:** Tests may run **inside** container—read `docker-compose` or
  `justfile`.

Prefer **exact** commands from repo docs over generic stack defaults.

## Worked example A — Frontend change, one component

**Situation:** Edited `Button.tsx`; need confidence before merge.

1. **Discover:** Read `package.json` `scripts` for `test` and `lint`.
2. **Narrow:** Run **unit** tests for component folder if pattern exists
   (`jest src/ui/Button` or equivalent).
3. **Widen:** Run `lint` on touched paths if supported (`eslint --max-warnings 0`
   scoped).
4. **Report:** Pass/fail with **exact** commands; if fail, paste **first** error block.

## Worked example B — Backend change with migration

**Situation:** PR touches migration + model; CI runs integration tests.

1. **Discover:** CI workflow for **integration** job (services, env).
2. **Local:** If `docker-compose` exists, run documented **integration** command; else
   note **CI-only** and run **unit** + **typecheck** locally.
3. **Escalate:** Full suite when migration touches **many** call sites or **data
   backfill**.

## Worked example C — Flaky test in CI

**Situation:** Intermittent red on unrelated PRs.

1. **Capture:** Job log with **seed**/**order** if printed.
2. **Policy:** No blind **retry** without **debugging** hypothesis; document flake in
   output.
3. **Hand off:** **debugging** for race/isolation; **testing** for quarantine **only**
   with owner + ticket.

## Composes-with

- **discovery** — Find entrypoints and scripts when README is thin.
- **debugging** — When tests fail and code must change; provide **first error** and
  command.
- **implementation** — After green checks; keeps scope tight.
- **planning** — When test strategy spans multiple PRs or teams.
- **release** — When verification includes **staging** smoke or **canary** gates.

Subagents: **Reviewer** (test quality in PR), **Performance Investigator** (perf test
budgets).

## Progressive disclosure (Agent Skills)

Keep YAML `description` accurate: this skill is about **running and interpreting**
checks, not inventing new CI from scratch.

Optional layout:

```text
testing/
├── SKILL.md
├── references/   # optional: copy-paste of CI job snippets
└── scripts/      # optional: wrapper to run ci-local parity
```

## Command discovery checklist

- [ ] Opened **README** and/or **CONTRIBUTING**
- [ ] Checked **package.json** / **pyproject** / **Makefile** / **Cargo.toml**
- [ ] Checked **CI** config (`.github/workflows`, `.gitlab-ci`, etc.)
- [ ] Noted **default** vs **full** suite and **time** cost

## Reporting failures (for debugging)

Include:

- **Exact command** (copy-pasteable)
- **First** error block (not entire log)
- **Environment** note (OS, language version) if non-obvious
- **Whether** failure is **deterministic** on repeat

## Flaky test policy (team defaults)

When repo has no policy, prefer:

1. **Fix** isolation or determinism.
2. **Quarantine** with visibility (ticket, owner, deadline).
3. **Avoid** infinite CI retries masking bugs.

## Output contract

**Commands run:** Ordered list with cwd if not repo root.

**Results:** Lint / typecheck / tests with **pass-fail** and scope (e.g. `12 files`,
`42 tests`).

**Failures:** First error summary + pointer to log path if local file.

**Follow-ups:** **debugging** if red; **full suite** if not run and why.

## Trigger phrases

- “run tests”, “lint”, “typecheck”, “CI”, “green build”, “pre-merge checks”, “verify”

## Completion checklist

- [ ] Commands match **repo** conventions (not generic stack only).
- [ ] Narrow checks **before** full suite when appropriate.
- [ ] Failures reported with **actionable** first error.
- [ ] CI/local **parity** gaps called out explicitly.
- [ ] Flaky behavior **not** hidden as green.

## Skill verification (meta)

- Named at least one **real** config file used to pick commands.
- Did not claim “all tests pass” when only a **subset** ran—state clearly.

## Coverage and proportionality

Not every change needs full **coverage** reports. Use judgment:

- **Bugfix:** Prefer a **regression** test that would have failed before the fix.
- **Refactor:** Prefer **characterization** tests or **snapshot** tests only when they
  match repo norms.
- **Generated code:** Do not chase coverage on generated files unless policy
  requires—document exclusion.

Escalate to **planning** when **test strategy** spans multiple systems or teams.

## Pre-merge sanity (non-exhaustive)

When acting as a gate before merge:

- [ ] **Lint** clean for touched paths (or repo-wide if that is the standard).
- [ ] **Typecheck** passes when the stack uses types.
- [ ] **Tests** relevant to behavior change passed.
- [ ] **Migrations** or **fixtures** included in the same PR when required by repo
      practice.

## Windows vs Unix command notes

Many docs assume `export FOO=1` or `./script.sh`. On Windows:

- Prefer **repo-documented** commands (often `npm`/`pnpm`/`npx` are cross-platform).
- For **Make**/**bash**, note **WSL** or **Git Bash** when the README is Unix-only.
- State **cwd** explicitly when scripts assume a subdirectory.

## Pairing with debugging

When tests fail:

- Paste **first failure** with **file:line** if available.
- Note whether failure is **deterministic** on repeat.
- Do not “fix” tests by **deleting** assertions without **debugging** agreement on
  intent.
