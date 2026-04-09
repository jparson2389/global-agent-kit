---
name: test
description: Run the most useful validation checks.
---

# Test Command

## Purpose

Run the right validation checks in the right order to establish confidence in the current state of the code — efficiently, without over-testing.

## When to invoke

- After a change is implemented, before review or merge
- When a bug is suspected and a failing test would help isolate it
- As part of the ship command's pre-release gate
- When CI is failing and the failure needs to be reproduced locally

## Agent delegation

<!-- prettier-ignore-start -->
| Step                    | Agent / Skill                      | Input                         | Output                                      |
| ----------------------- | ---------------------------------- | ----------------------------- | ------------------------------------------- |
| 1. Identify test scope  | `agents/generalist.md` (if needed) | Changed files                 | Which test suites and commands are relevant |
| 2. Run and interpret    | `skills/testing/SKILL.md`          | Test commands + changed files | Pass/fail results, failure analysis         |
| 3. Diagnose failures    | `agents/debugger.md`               | Failing test + error output   | Root cause hypothesis                       |
| 4. Verify coverage gaps | `agents/reviewer.md`               | Changed files + test results  | Missing test cases for the change           |
<!-- prettier-ignore-end -->

Steps 3 and 4 are conditional: invoke Debugger only when a failure is non-obvious; invoke Reviewer for coverage gaps only when test completeness is explicitly in scope.

## Steps

1. **Identify the right checks.** Find the project's test, lint, and typecheck commands. If unknown, route to Generalist to read the repo's `README`, `package.json`, `Makefile`, or equivalent.
2. **Run narrow first.** Start with the tests most directly related to the changed files. Do not run the full suite if a targeted run is available and sufficient.
3. **Escalate if needed.** If the narrow run passes, run the broader suite. Run lint and typecheck last (they catch different things).
4. **Interpret failures.** For each failure: is it pre-existing, newly introduced, or flaky? Route novel failures to Debugger if the cause is non-obvious.
5. **Report clearly.** State: what was run, what passed, what failed, whether failures are pre-existing or new, and the next action.

## Test run order (default)

1. Unit tests for changed modules
2. Integration tests covering changed behavior
3. Full test suite (if narrow pass and time permits)
4. Lint / style checks
5. Type checking
6. Any project-specific checks (security scan, coverage threshold, etc.)

Adjust order based on what is fastest and most likely to catch the relevant failure. Never skip a check that the project treats as a merge gate.

## Expected output

- Pass/fail status for each check run
- For failures: file, test name, error message, and whether the failure is new or pre-existing
- Coverage assessment if gaps are in scope
- Recommended next action (fix and re-run / investigate with Debugger / acceptable pre-existing failure)

## Verification

- All merge-gate checks pass (or failures are documented and accepted)
- Newly introduced failures are investigated, not ignored
- The test scope covered the change (not just green on unrelated tests)
