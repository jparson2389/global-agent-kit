---
name: ship
description: Prepare the work to merge or release.
---

# Ship Command

## Purpose

Confirm that a piece of work is genuinely ready to merge or release — not just done from the author's perspective, but verifiably complete, safe, and documented.

## When to invoke

- Work is claimed complete and the next step is merge, deploy, or release
- A release checklist needs verification before go-live
- The team wants a pre-ship safety gate

## Agent delegation

<!-- prettier-ignore-start -->
| Step                                    | Agent                         | Input                                                | Output                                          |
|-----------------------------------------|-------------------------------|------------------------------------------------------|-------------------------------------------------|
| 1. Completion verification              | `agents/auditor.md`           | Acceptance criteria, task list, or release checklist | Per-item verified / unverified / dropped status |
| 2. Final review (if not already done)   | `agents/reviewer.md`          | Changed files                                        | Any blocking quality issues                     |
| 3. Security check                       | `agents/security-reviewer.md` | Changed files (security-relevant paths)              | Secrets, authz, and logging sign-off            |
| 4. Risk scan (for significant releases) | `agents/helicopter.md`        | Release scope and active work streams                | Now / Soon / Watch risk map                     |
<!-- prettier-ignore-end -->

Steps 2 and 3 are conditional: skip if a full review was already completed and signed off in this cycle. Step 4 is conditional: invoke for significant releases, migrations, or changes with cross-team impact; skip for routine merges.

## Steps

1. **Confirm the artifact.** Identify the acceptance criteria, task list, or release checklist that defines "done." If none exists, stop and ask — the Auditor cannot verify against nothing.
2. **Verify completion.** Route to Auditor with the artifact. Confirm every item is verified with a traceable artifact (commit, CI pass, document). Flag unverified or dropped items.
3. **Address gaps.** Any Auditor-flagged unverified items must be resolved or explicitly accepted before proceeding.
4. **Final review.** If a full review has not been completed in this cycle, route to Reviewer (and Security Reviewer if applicable).
5. **Risk scan.** For significant releases, route to Helicopter for a pre-ship risk map. Address any Now items before proceeding.
6. **Stray check.** Confirm: no uncommitted changes, no stray debug code, no secrets in the diff, no TODO/FIXME introduced without a ticket.
7. **Deliver ship summary.** State: what is shipping, what was verified, any accepted risks, and the recommended next action (merge / deploy / tag).

## Expected output

A ship summary containing:

- **Scope** — what is included in this merge or release
- **Completion status** — Auditor results: N/N items verified (with proof tier)
- **Review status** — Reviewer sign-off or "not required" with rationale
- **Security status** — Security Reviewer sign-off or "not applicable" with rationale
- **Risk status** — Helicopter findings (if invoked) and disposition of any Now items
- **Accepted risks** — any known gaps explicitly accepted, with rationale
- **Recommendation** — ready to ship / blocked by [specific item]

## Verification

- All acceptance criteria are verified with T1–T2 proof (automated or direct artifact) where possible
- No P1/P2 review findings are open
- No secrets or credentials appear in the diff
- The ship summary is specific enough that a second person could confirm readiness without re-investigating
