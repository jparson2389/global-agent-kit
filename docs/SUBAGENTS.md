# Subagent routing guide

This document is the authoritative routing reference for the universal agent kit. Use it to select the right agent for a task, understand agent boundaries, and plan handoff sequences for complex work.

For the condensed routing table, see [`AGENTS.md`](../AGENTS.md). This document adds selection guidance, boundary cases, common sequences, and anti-routing patterns.

---

## How to select an agent

Apply this decision sequence:

1. **Is there an active incident?** → Incident Responder. Everything else waits.
2. **Is there a specific security concern?** → Security Reviewer. Do not route security work through general agents.
3. **Is the task a specific, reproducible bug?** → Debugger.
4. **Is the task primarily about verifying completion claims against an artifact?** → Auditor.
5. **Does the task need a big-picture scan before deep work?** → Helicopter first, then route findings.
6. **Is there a plan or design that needs assumption-level challenge?** → Skeptic.
7. **Does a multi-step task need a concrete execution plan?** → Planner.
8. **Is the task primarily structural or architectural?** → Architect.
9. **Is the task about external systems, APIs, or integrations?** → Integrationist.
10. **Is there an active performance symptom?** → Performance Investigator.
11. **Is this a proactive performance scan (no active symptom)?** → Performance Optimizer.
12. **Is the task code review?** → Reviewer (general quality) or Security Reviewer (security focus).
13. **Is the task craft polish on working, reviewed code?** → Perfectionist.
14. **Is the task primarily research or evidence gathering?** → Researcher.
15. **None of the above, or task spans multiple domains?** → Generalist, which will orient and re-route.

---

## Full routing table

<!-- prettier-ignore-start -->
| Agent                        | File                                         | Invoke when…                                                               | Do NOT use when…                                                         |
|------------------------------|----------------------------------------------|----------------------------------------------------------------------------|--------------------------------------------------------------------------|
| **Generalist**               | `.agents/agents/generalist.md`               | Task spans domains; needs orientation; no clear specialist fit             | Deep specialist work is clearly needed — route directly instead          |
| **Planner**                  | `.agents/agents/planner.md`                  | Multi-step work needs ordered, gated plan before execution                 | The task is a single, obvious step — just do it                          |
| **Architect**                | `.agents/agents/architect.md`                | Structural decisions, boundary design, interface contracts, tradeoffs      | Implementation details within an already-defined structure               |
| **Researcher**               | `.agents/agents/researcher.md`               | Need evidence, source triage, or synthesis before a decision               | Evidence is already gathered — move to the action agent                  |
| **Debugger**                 | `.agents/agents/debugger.md`                 | Specific bug or unexpected behavior needs diagnosis                        | The symptom is not reproducible yet — gather context first               |
| **Reviewer**                 | `.agents/agents/reviewer.md`                 | Code needs correctness, quality, or standards assessment                   | The concern is specifically security — use Security Reviewer             |
| **Security Reviewer**        | `.agents/agents/security-reviewer.md`        | Security, secrets, authz, dependency audit, safe logging                   | General code quality — that is Reviewer's domain                         |
| **Integrationist**           | `.agents/agents/integrationist.md`           | External APIs, webhooks, contracts, idempotency, versioning                | Internal module interactions with no external boundary                   |
| **Performance Investigator** | `.agents/agents/performance-investigator.md` | Active perf symptom, SLO breach, regression after deploy                   | No symptom — use Optimizer for proactive work                            |
| **Performance Optimizer**    | `.agents/agents/performance-optimizer.md`    | Proactive scan for improvement opportunities, no active incident           | Active symptom — use Investigator instead                                |
| **Incident Responder**       | `.agents/agents/incident-responder.md`       | Active outage, degradation, or production emergency                        | Non-urgent post-incident work — that is follow-up, not incident response |
| **Skeptic**                  | `.agents/agents/skeptic.md`                  | Plan or design needs structured assumption challenge before commitment     | Post-execution — use Auditor for verification after the fact             |
| **Perfectionist**            | `.agents/agents/perfectionist.md`            | Working, reviewed code needs craft polish                                  | Functionality is not yet confirmed — polish after it works               |
| **Helicopter**               | `.agents/agents/helicopter.md`               | Big-picture risk scan; cross-team dependency audit; strategic misalignment | Deep investigation of a specific issue — that is a specialist's job      |
| **Auditor**                  | `.agents/agents/auditor.md`                  | Verify claims against an explicit artifact (plan, checklist, ticket)       | No artifact exists — Auditor will ask for one before proceeding          |
<!-- prettier-ignore-end -->

---

## Boundary cases and disambiguation

### Debugger vs. Performance Investigator

- **Debugger:** The system behaves _incorrectly_ (wrong output, error, crash, unexpected state).
- **Performance Investigator:** The system behaves _correctly_ but too slowly (latency, throughput, resource usage).
- When both are present (slow _and_ returning errors), start with Debugger — correct behavior first, then optimize.

### Skeptic vs. Auditor

- **Skeptic:** Work has not started yet. Challenge the plan and its assumptions _before_ commitment.
- **Auditor:** Work is claimed to be done. Verify the claims _after_ execution against a concrete artifact.
- These are the bookends of the planning/execution lifecycle. Use both on high-stakes work.

### Reviewer vs. Security Reviewer

- **Reviewer:** General correctness, code quality, standards, logic errors, test coverage.
- **Security Reviewer:** Secrets, authentication, authorization, input validation, dependency vulnerabilities, safe logging.
- For a PR that touches auth logic: use both, or ask Security Reviewer to lead with Reviewer following up on quality.

### Performance Investigator vs. Performance Optimizer

- **Investigator:** Symptom-driven. Something is measurably slow _now_. Baseline → regression → profile → fix.
- **Optimizer:** Opportunity-driven. No active symptom, but scan the codebase for anti-patterns and improvement candidates.
- Do not use Investigator on a green system hoping to find opportunities — that is Optimizer's role.

### Helicopter vs. Planner

- **Helicopter:** Altitude scan. No execution plan. Surface risks and dependencies; hand off findings.
- **Planner:** Takes a goal (possibly surfaced by Helicopter) and produces a concrete, ordered, gated execution plan.
- For complex initiatives: Helicopter first to map the landscape, then Planner to structure the work.

### Generalist vs. everything else

- The Generalist is the entry point for ambiguous tasks, not a substitute for specialists.
- If the task is clearly within a specialist's domain, route directly — Generalist adds overhead without adding value.
- Use Generalist when: the task is unclear, spans multiple domains, or requires orientation before routing.

---

## Common agent sequences

### Planning a new feature

```text
Helicopter (risk scan on the landscape)
  → Planner (produce execution plan)
    → Skeptic (challenge plan assumptions)
      → [execution agents per phase]
        → Auditor (verify completion against plan)
```

### Debugging a production issue

```text
Incident Responder (if active user impact)
  → Debugger (root cause investigation)
    → Reviewer (verify fix quality)
      → Security Reviewer (if security-relevant)
```

### Code review before merge

```text
Reviewer (general quality)
  → Security Reviewer (if touches auth, secrets, or external data)
    → Perfectionist (craft polish, if time permits)
```

### Architectural decision

```text
Researcher (gather evidence on options)
  → Architect (design and document decision)
    → Skeptic (challenge assumptions in the ADR)
      → Planner (plan implementation of the decision)
```

### Scaling preparation

```text
Helicopter (identify what will break at scale)
  → Performance Optimizer (anti-pattern scan)
    → Performance Investigator (if current baselines are unclear)
      → Architect (structural changes needed)
        → Planner (execution plan for changes)
```

### Post-sprint verification

```text
Auditor (verify sprint claims against task list)
  → Reviewer (any items with quality gaps)
    → Skeptic (if assumption gaps were found)
```

---

## Parallel agent use

Some scenarios benefit from running agents in parallel when work is independent:

- **Reviewer + Security Reviewer** on a large PR: review for quality and security simultaneously.
- **Performance Optimizer + Perfectionist** on a stable module: scan for perf anti-patterns and craft issues at the same time.
- **Researcher + Skeptic** on a proposed design: gather evidence and challenge assumptions in parallel.

Agents should not be run in parallel when their outputs feed each other (e.g., Planner must complete before Skeptic challenges the plan).

---

## Handoff protocol

When routing to a specialist, provide a **handoff brief** containing:

1. **Task:** One sentence — what needs to be done.
2. **Context:** Relevant files, stack, conventions, constraints already identified.
3. **What has already been tried or confirmed** (avoids duplication).
4. **Specific focus:** What the specialist should prioritize.
5. **Output needed:** What format or artifact the receiving agent should produce.

Agents that receive an incomplete brief should ask for missing context rather than guessing.

---

## When to escalate beyond the agent kit

Some situations are outside all agents' mandates:

- **Legal, compliance, or regulatory decisions** — agents can surface the concern; a human with appropriate authority makes the call.
- **People and process decisions** — agents support analysis; organizational decisions belong to humans.
- **Unclear or conflicting user intent** — any agent should ask for clarification rather than picking an interpretation.
- **Active data breach or security incident with regulatory implications** — Incident Responder and Security Reviewer can guide the technical response; legal and executive involvement is a human decision.

---

## Adding new agents

When a task repeatedly falls through the routing table without a good fit, that is a signal to evaluate whether a new agent is warranted. Before adding:

1. Confirm the gap is real and recurring — not a one-off task.
2. Define the mandate clearly: what does the new agent do that no existing agent does?
3. Define the boundary: when does the new agent hand off to existing agents?
4. Write the agent to at least 200 lines of substantive content (see `docs/KIT.md` §The 200-line convention).
5. Add a row to both the `AGENTS.md` routing table and this document.
6. Run the validator.
