---
name: plan
description: Turn the request into an execution plan.
---

# Plan Command

## Purpose

Transform a goal, feature request, or ambiguous task into a concrete, ordered, gated execution plan before any code is written.

## When to invoke

- The user asks for a plan, roadmap, or breakdown before implementation begins
- The task is multi-step with non-obvious dependencies
- The user wants to align on approach before committing work

## Agent delegation

<!-- prettier-ignore-start -->
| Step                             | Agent / Skill          | Input                                         | Output                                                   |
| -------------------------------- | ---------------------- | --------------------------------------------- | -------------------------------------------------------- |
| 1. Orient and decompose          | `agents/generalist.md` | Raw request                                   | Scoped goal, rough task breakdown, relevant file context |
| 2. Produce execution plan        | `agents/planner.md`    | Scoped goal + constraints                     | Ordered phases, gates, assumptions list, open questions  |
| 3. Challenge assumptions         | `agents/skeptic.md`    | Plan + assumption list                        | Revised assumptions, blockers, accepted risks            |
| 4. Structural review (if needed) | `agents/architect.md`  | Plan phases that involve structural decisions | ADR or interface contract for relevant phases            |
| 5. Finalize                      | `agents/planner.md`    | Plan + Skeptic output                         | Baselined plan with resolved or documented open items    |
<!-- prettier-ignore-end -->

Steps 3 and 4 are conditional: invoke Skeptic whenever the plan has Untested or Fragile assumptions; invoke Architect only if a phase requires a structural decision that has not yet been made.

## Steps

1. **Clarify the goal.** State what success looks like in one sentence. If unclear, ask before proceeding.
2. **Define scope.** What is explicitly in and out. Name deferred items.
3. **Orient.** Read the relevant repo area to understand constraints, conventions, and existing patterns. Route to Generalist if broad context-gathering is needed first.
4. **Decompose.** Break the goal into phases with dependencies mapped. Route to Planner.
5. **Surface assumptions.** Planner lists all embedded assumptions, classified (Validated / Reasonable / Untested / Fragile). Route Untested and Fragile items to Skeptic.
6. **Incorporate feedback.** Resolve Skeptic blockers; document accepted risks. Update plan.
7. **Structural review.** If any phase involves a design decision, route to Architect with the constraint context.
8. **Baseline.** Deliver the final plan with: goal, scope, phase list with gates, assumption list, risk register, open questions.

## Expected output

A plan document containing:

- **Goal** — one sentence
- **Scope** — in / out / deferred
- **Phases** — each with ordered steps, a verifiable gate, and a named execution owner
- **Assumptions** — classified; Fragile items noted
- **Risk register** — top 3–5 risks with mitigation and owner
- **Open questions** — unresolved items that must be answered before or during execution

## Verification

- Every phase has a gate with a concrete pass/fail criterion (not "check if it works")
- All Fragile assumptions have been reviewed by Skeptic or explicitly accepted with rationale
- The plan can be handed to an executor (agent or human) who can proceed without asking for clarification
