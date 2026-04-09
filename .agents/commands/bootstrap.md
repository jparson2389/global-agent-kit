---
name: bootstrap
description: Set up a new project quickly and safely.
---

# Bootstrap Command

## Purpose

Orient to a new or unfamiliar repository — understand its structure, conventions, and operational commands — so that subsequent work can be done correctly and without violating established patterns.

## When to invoke

- Starting work on an unfamiliar repo for the first time
- Onboarding a new team member or agent to a codebase
- Returning to a repo after a long gap
- Before beginning a significant change in an area of the codebase that has not been touched before

## Agent delegation

<!-- prettier-ignore-start -->
| Step                                | Agent                  | Input                         | Output                                                |
|-------------------------------------|------------------------|-------------------------------|-------------------------------------------------------|
| 1. Structural orientation           | `agents/generalist.md` | Repo root                     | Stack, entry points, directory map, key conventions   |
| 2. Deep research (if needed)        | `agents/researcher.md` | Specific unknowns from step 1 | Evidence on architecture, design decisions, or domain |
| 3. Risk scan (for significant work) | `agents/helicopter.md` | Repo + planned work           | Big-picture risks, known debt, blind spots            |
<!-- prettier-ignore-end -->

Steps 2 and 3 are conditional: invoke Researcher when the orientation surfaces significant unknowns about intent or design; invoke Helicopter when the upcoming work is large or cross-cutting.

## Steps

1. **Read the entry points.** `README`, `AGENTS.md`, `CLAUDE.md`, `CONTRIBUTING.md`, or equivalent. These state the project's own rules and setup steps.
2. **Map the structure.** Identify the primary directories and their roles. Note the language(s), framework(s), and major dependencies.
3. **Find the operational commands.** How do you install, build, run, test, and lint? Record the exact commands and any environment prerequisites.
4. **Read conventions.** How does this codebase name things, handle errors, structure tests, and organize modules? One well-chosen example file per layer is usually enough.
5. **Identify gaps.** What is missing or unclear from the docs? What would cause a first-time contributor to make a wrong assumption?
6. **Report.** Produce the orientation summary (see below).

## Expected output

An orientation summary containing:

- **Stack** — language(s), framework(s), key libraries
- **Directory map** — top-level directories and their roles (one line each)
- **Operational commands** — install, build, run, test, lint (exact commands)
- **Key conventions** — naming, error handling, test patterns, configuration approach
- **Entry points** — where the application or library starts; where the main configuration lives
- **Known gaps or risks** — undocumented areas, missing setup steps, areas of known complexity
- **Recommended first reads** — 2–3 files that would give a new contributor the most context fastest

## Verification

- Operational commands are verified (run at least one — typically the test or lint command)
- The orientation summary is accurate enough that a second agent or person could begin work without re-reading the whole repo
- Gaps and unknowns are named explicitly, not glossed over
