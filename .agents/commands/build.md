---
name: build
description: Implement the requested change.
---

# Build Command

## Purpose

Implement a requested change correctly, minimally, and in keeping with the repo's conventions — then verify it works.

## When to invoke

- The user asks to implement a feature, fix, or modification
- A plan phase is ready for execution
- A specific, scoped change needs to be made

## Agent delegation

<!-- prettier-ignore-start -->
| Step                  | Agent / Skill                     | Input                       | Output                                   |
| --------------------- | --------------------------------- | --------------------------- | ---------------------------------------- |
| 1. Orient (if needed) | `agents/generalist.md`            | Request + repo              | Relevant files, conventions, constraints |
| 2. Implement          | `skills/implementation/SKILL.md`  | Scoped change + conventions | Working code change                      |
| 3. Verify             | `agents/reviewer.md` (quick pass) | Changed files               | Obvious issues caught before handoff     |
| 4. Escalate if needed | Route to specialist (see below)   | Specific concern            | Specialist assessment                    |
<!-- prettier-ignore-end -->

Escalation routes:

- Bug discovered during build → `agents/debugger.md`
- Security concern surfaces → `agents/security-reviewer.md`
- Structural decision needed → `agents/architect.md`
- Change is larger than scoped → stop, report scope creep, route back to `agents/planner.md`

## Steps

1. **Confirm scope.** What exactly is changing? What is not changing? If the scope is ambiguous, clarify before writing code.
2. **Orient.** Read the target files and the surrounding area. Identify the conventions in use (naming, error handling, test patterns). Route to Generalist if broad context is needed.
3. **Implement.** Make the smallest change that satisfies the requirement. Follow existing patterns exactly. Do not refactor unrelated code.
4. **Self-check.** Before declaring done: does it do what was asked? Does it introduce obvious side effects? Are related files (tests, docs, config) updated as needed?
5. **Quick review.** Route to Reviewer for a fast pass on the changed files. Resolve any P1/P2 findings before handing off.
6. **Report.** State: what was changed, what was not changed, what the caller should verify.

## Expected output

- Working implementation of the requested change
- Updated tests (or a note explaining why no test change was needed)
- Updated documentation if the change affects public behavior or configuration
- A brief change summary: files modified, approach taken, anything the caller should verify

## Verification

- The change does what was requested and nothing else
- Existing tests pass (or new tests cover the change)
- No unrelated files were modified
- No conventions were violated without explicit justification
