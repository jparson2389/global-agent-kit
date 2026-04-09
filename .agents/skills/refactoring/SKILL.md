---
name: refactoring
description: >-
    Restructure code for clarity and maintainability without changing behavior;
    incremental steps, test-backed verification, and coordination with testing and
    implementation.
---

# Refactoring Skill

This skill improves **internal structure** while preserving **observable behavior**:
safer edits through **small steps**, **tests** or checks as guardrails, and explicit
**parity** definition. It follows **Agent Skills**
([agentskills.io](https://agentskills.io/what-are-skills)): YAML metadata for
**discovery**; full `SKILL.md` on **activation**; optional **`references/`** (team
refactor patterns, “strangler” migration notes) beside this folder.

## Scope

### In scope

- **Extract** functions, modules, classes; **rename** for clarity when behavior
  unchanged.
- **Remove duplication** by introducing shared helpers; **simplify** control flow.
- **Reorder** code for readability; **split** files that violate cohesion.
- **Introduce** interfaces or boundaries to **isolate** dependencies (without changing
  outcomes).
- **Mechanical** refactors supported by compiler/tests (e.g., **rename symbol** across
  codebase).

### Out of scope (hand off)

- **New features** or **bugfixes** mixed in → split PRs or use **implementation** +
  **planning**.
- **Behavior change** “while we’re here” → separate task; violates **same behavior**
  rule.
- **Large architecture** moves → **Architect** subagent + **planning** before multi-week
  refactors.
- **Performance** optimization that changes **complexity characteristics** →
  **Performance Investigator**; may overlap with refactor—**label** intent.
- **Data migrations** → **release** / **planning**; not a pure refactor.

**Golden rule:** If you cannot state **what behavior is preserved**, stop and clarify.

## Branching: refactor strategy

1. **Trivial / local** (single file, extract method)
    - **Fast** loop: edit → **test** → commit.

2. **Cross-file** (move module, rename public API)
    - Needs **compat** layer or **single** atomic rename; **compiler** / **grep**
      verification.

3. **Strangler / phased** (replace subsystem incrementally)
    - **Feature flags** or **parallel** implementations; **planning** required.

4. **Test-first rescue** (no tests)
    - Add **characterization** tests **before** refactor—or **very small** steps with
      **manual** checklist (weaker).

Choose strategy in output; **phased** refactors get **milestones** with verification.

## Evidence ladder (behavior safety)

Strongest first:

1. **Automated tests** pass before and after (same suite scope).
2. **Typechecker** / **compiler** clean for typed languages.
3. **Snapshot** tests only if already **repo norm**; avoid **snapshot churn** noise.
4. **Lint** rules prevent footguns (`no-unused`, etc.).
5. **Manual** checklist for **UI** when automation thin—explicit **steps**.

**Weakest:** “Looks the same” without tests—avoid unless risk is negligible and user
accepts.

## Failure modes and responses

<!-- prettier-ignore-start -->
| Symptom                     | Likely cause             | Response                                           |
|-----------------------------|--------------------------|----------------------------------------------------|
| Tests green but prod broken | Untested paths           | Add **coverage** for **branch**; **staging** smoke |
| Huge diff                   | Mixed refactor + feature | **Split PR**; **revert** scope                     |
| Rename missed references    | Cross-package            | Use **IDE** rename; **grep** residual              |
| Flaky tests after refactor  | Order dependence         | **debugging** skill; stabilize tests first         |
| Merge conflicts             | Long-lived branch        | **Smaller** steps; **rebase** often                |
<!-- prettier-ignore-end -->

## Cross-stack notes

- **JavaScript/TypeScript:** **type-aware** rename; watch **string** references to
  renamed **routes**.
- **Python:** **Optional** typing; run **mypy** if repo uses it.
- **Ruby:** **metaprogramming** and **send**—rename misses; **grep** dynamic strings.
- **Go:** **interface** satisfaction; run **`go test ./...`** for compile-time
  **unused** imports.
- **Rust:** **pub** visibility; **crate** boundaries; **clippy** after moves.
- **SQL in code:** **rename** queries with **integration** tests if present.

Prefer **mechanical** refactors when tools exist; **hand** edits for **semantic**
renames only when necessary.

## Worked example A — Extract method (local)

**Situation:** Function `processOrder` is 120 lines; **hard to test**.

1. **Identify** pure chunks (price calc, validation).
2. **Extract** with **same inputs/outputs**; no behavior change.
3. **Run** targeted tests + **typecheck**.
4. **Commit** small; optional follow-up **tests** for extracted **pure** functions.

## Worked example B — Rename module across monorepo

**Situation:** `legacy-utils` → `shared-formatters`.

1. **Planning:** list **import** sites; check **public** API surface.
2. **Tooling:** path-aware rename; **CI** full build.
3. **Compat:** temporary **re-export** file **deprecated** if external
   consumers—**release** notes.

## Worked example C — Strangler for old API

**Situation:** Replace **v1** parser with **v2** behind same public function.

1. **Introduce** `v2` **adapter**; **delegate** gradually by **flag** or **input**
   sniffing.
2. **Tests** for **parity** on **fixtures** (golden files).
3. **Remove** `v1` only after **metrics** show **zero** `v1` path—**planning**
   milestone.

## Composes-with

- **testing** — Run and interpret checks; widen scope when refactor touches many
  modules.
- **implementation** — When refactor **must** accompany a **small** behavior fix—prefer
  **split** PRs.
- **planning** — Phased refactors, **strangler**, **team** coordination.
- **debugging** — When refactor **exposes** latent bug—**stop**; fix bug with **clear**
  repro.
- **documentation** — **Public API** renames need **changelog** and **migration** notes.

Subagents: **Reviewer** (diff readability), **Architect** (boundary moves).

## Progressive disclosure (Agent Skills)

```text
refactoring/
├── SKILL.md
├── references/   # optional: team “big bang” lessons learned
└── scripts/      # optional: codemod runners
```

## Incremental steps discipline

- Prefer **PRs under ~400 lines** changed (team-dependent) or **one logical** move per
  PR.
- **Commit** messages: **refactor:** prefix; **no** `feat:` in pure refactors.
- After each step: **green** tests; **avoid** “fix tests later” piles.

## Parity checklist

- [ ] **Inputs/outputs** unchanged for **public** API
- [ ] **Side effects** order unchanged—or **documented** if intentionally equivalent
- [ ] **Errors** types and messages **unchanged** unless **release** allows **minor**
      wording cleanup (user-approved)
- [ ] **Performance** within **acceptable** band; if not, **label** as perf work

## Output contract

**Scope:** what changed internally; what **did not** change.

**Strategy:** local / cross-file / phased.

**Verification:** commands/tests run; **before/after** note.

**Risk:** areas with **weak** test coverage.

**Follow-ups:** optional **tests** to add; **docs** if **public** surface changed.

## Trigger phrases

- “refactor”, “extract”, “clean up”, “reduce duplication”, “same behavior”, “rename
  module”, “strangler”

## Completion checklist

- [ ] **No** accidental behavior change; **parity** explicit.
- [ ] **Tests** / **checks** run **after** each meaningful step.
- [ ] **Diff** reviewable; **mixed** concerns **split**.
- [ ] **Public API** changes **documented** and **released** per policy.

## Skill verification (meta)

- Did not **bundle** unrelated features; **refactor-only** diffs **read** as such.
- **Renames** **complete** (no **half-migrated** identifiers without **deprecation**
  path).

## When to pause and ask the user

- **Public API** or **OpenAPI** contract change implications.
- **Consumers** outside repo (downstream teams).
- **Performance** regression **acceptable** or not.

## Pairing with implementation

If a **bugfix** **requires** a small refactor, **two** commits or **two** PRs when
possible: **refactor** first (behavior unchanged), then **fix**—or **user** explicitly
allows **single** PR with **clear** sections.

## Codemods and automation

When **repetitive** changes span many files:

- Prefer **AST**-based **codemods** over **regex** for languages with rich syntax.
- **Review** diff by **sampling**; **run** full **tests** after.

## Technical debt framing

Refactoring **reduces** debt; track **why** (onboarding speed, bug risk). Avoid
**refactor** for **style** only when **lint** already enforces—unless **readability**
**materially** improves.

## Refactor vs rewrite

- **Refactor:** incremental steps, tests guard progress, same product scope.
- **Rewrite:** new module or service replacing old behavior—needs **planning**,
  migration, and **release**; not this skill alone.

When a rewrite is proposed as a “refactor,” pause and rename the initiative so
expectations match the risk.

## Legacy code tactics

- Read before you delete; comments may encode invariants nobody remembers.
- Preserve bug-for-bug compatibility when external integrations depend on quirks;
  document those quirks if behavior stays the same.

## Review expectations

Reviewers should see mechanical clarity: rename diffs isolated from logic changes. If
concerns are mixed, split PRs or label commits so history stays legible.

## Pairing with testing

Add tests when coverage is weak before large moves. Refactoring without safety nets
belongs in the **planning** risk register, not as a silent assumption.

## Tooling: IDE vs scripts

- Prefer IDE “rename symbol” for typed codebases first.
- Use codemods and checked-in scripts when the team will rerun the same transformation
  often or CI must repeat it.

## Conclusion

Refactoring succeeds when behavior parity is obvious to the next reader and automation
proves it—not when the author merely feels done.
