---
name: review
description: Review a change for correctness and quality.
---

# Review Command

## Purpose

Assess a code change for correctness, quality, security, and standards compliance. Produce a prioritized, actionable report.

## When to invoke

- A pull request or diff is ready for review
- A developer requests a pre-commit or pre-PR check
- A change touches security-sensitive paths (auth, secrets, external data)
- A completed feature needs a final quality pass before merging

## Agent delegation

<!-- prettier-ignore-start -->
| Step                               | Agent                         | Input                                  | Output                                                               |
|------------------------------------|-------------------------------|----------------------------------------|----------------------------------------------------------------------|
| 1. General quality and correctness | `agents/reviewer.md`          | Diff or changed files                  | Severity-ranked issue list, missing tests, style drift               |
| 2. Security review (conditional)   | `agents/security-reviewer.md` | Same diff, focused on security surface | Security findings: secrets, authz, input validation, dependency risk |
| 3. Craft polish (optional)         | `agents/perfectionist.md`     | Reviewed files                         | Naming, dead code, comment accuracy issues                           |
<!-- prettier-ignore-end -->

Step 2 is **required** when the change touches: authentication, authorization, session management, secrets or credentials, external input handling, dependency additions, or logging of sensitive data.

Step 3 is **optional** — invoke only if time permits and functionality is confirmed. Never block a merge on Perfectionist findings alone.

## Steps

1. **Identify scope.** What changed? Read the diff or the list of modified files. Note the change's stated purpose.
2. **Correctness pass.** Route to Reviewer. Focus: does the code do what it claims? Are edge cases handled? Are there logic errors or missing tests?
3. **Security pass.** If the change is security-relevant, route to Security Reviewer in parallel or immediately after. Focus: secrets exposure, authorization gaps, unsafe input handling, risky dependencies.
4. **Consolidate.** Merge findings from both agents. Deduplicate. Confirm severity rankings are consistent.
5. **Craft pass (optional).** If polish is requested, route to Perfectionist with the already-reviewed files.
6. **Produce report.** Structured output per the format below.

## Expected output

A review report containing:

- **Summary** — one sentence verdict (approve / approve with minor fixes / request changes)
- **Findings** — each issue with: severity (P1 blocker → P4 minor), location (file:line), description, and suggested fix
- **Missing coverage** — tests or documentation gaps
- **Security findings** — separate section if Security Reviewer was invoked; any P1 security issue blocks merge
- **Optional: craft notes** — from Perfectionist if invoked; non-blocking

## Severity guide

<!-- prettier-ignore-start -->
| Level | Meaning                                                  | Merge impact                                 |
|-------|----------------------------------------------------------|----------------------------------------------|
| P1    | Bug, security issue, or data loss risk                   | Blocks merge                                 |
| P2    | Significant logic flaw or missing critical test          | Blocks merge                                 |
| P3    | Style drift, imprecise naming, missing non-critical test | Fix preferred; mergeable with acknowledgment |
| P4    | Minor polish, cosmetic                                   | Non-blocking                                 |
<!-- prettier-ignore-end -->

## Verification

- All P1 and P2 findings are addressed or explicitly accepted with rationale before merge
- Security-relevant changes have been reviewed by Security Reviewer
- Report includes file:line references for every finding (not vague descriptions)
