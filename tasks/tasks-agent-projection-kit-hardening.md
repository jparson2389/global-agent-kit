> **Rule — check off as you go (required):** While doing this work, **mark each finished sub-task in this file** by changing `- [ ]` to `- [x]` **as soon as that step is complete**, not only when a whole parent task (e.g. 1.0) is done. Treat this checklist as the live ledger; update the file in the same session as the code/doc change when possible.

# Tasks: Agent projection, rules, CI, templates (precious-purring-muffin plan)

**Plan reference:** [`.cursor/plans/precious-purring-muffin.plan.md`](../.cursor/plans/precious-purring-muffin.plan.md)  
**Research contract:** [`docs/IDE-AGENTS-RESEARCH.md`](../docs/IDE-AGENTS-RESEARCH.md)

## Relevant Files

- `scripts/install.sh` — `project_ide()` / per-`--ide` agent + skill projection; add `install_agents_copilot()` and branches for `claude`, `copilot`, `gemini`, `opencode`.
- `scripts/install.ps1` — Mirror Bash behavior; `Install-AgentsCopilot` for `.md` → `.agent.md`.
- `scripts/validate-kit.sh` — `check_layout()`, `--expect-ide` expectations for new agent paths.
- `scripts/validate-kit.ps1` — Mirror validate-kit.sh.
- `tests/validate-kit.Tests.ps1` — Pester tests for validator behavior (extend if new flags/paths need coverage).
- `tests/validate-kit.bats.sh` — Optional bash test coverage for validate-kit.sh.
- `docs/IDE-ARTIFACTS.md` — Projection policy table (agents column); limitations (Codex, Windsurf, Gemini `experimental.enableAgents`, Antigravity agents skipped).
- `docs/IDE-AGENTS-RESEARCH.md` — Source of truth for paths; re-read before coding (no code edits required if already current).
- `docs/KIT.md` — New “Future direction: rich skill structure” section (Item 6).
- `docs/INSTALL.md` — Only if you document Gemini settings or install behavior (optional).
- `.agents/rules/safety.md`, `universal.md`, `code-quality.md`, `output-format.md`, `project-onboarding.md` — Deepen to 60–100 lines each (order: safety → … → project-onboarding).
- `.agents/templates/agent-template.md`, `.agents/templates/rule-template.md` — Expanded templates.
- `.github/workflows/validate.yml` — **Create**; run `./scripts/validate-kit.sh --strict` (and `VALIDATE_KIT_MIN_RULE_LINES` when rules meet threshold).

### Notes

- **Implementation order** (per plan): **1 → agent projection** · **2 → rules + validator** · **3 → CI** · **4 → templates** · **5 → KIT.md** doc section.
- **Validation:** Run `./scripts/validate-kit.sh --strict` locally; run `tests/validate-kit.Tests.ps1` with Pester as documented in repo (not Jest).
- **Antigravity:** Do **not** add `.agent/agents/` projection; skills to `.agent/skills/` only per `IDE-ARTIFACTS.md`.
- **Copilot agents:** Always **copy** with rename to `*.agent.md` — no directory-level symlink for that step.
- **Gemini:** Plan for `.gemini/settings.json` merge or documented manual step for `experimental.enableAgents`.

## Tasks

- [ ] 0.0 Create feature branch
    - [ ] 0.1 Sync default branch and pull latest.
    - [ ] 0.2 Create and checkout a feature branch (e.g. `git checkout -b feature/agent-projection-kit-hardening`).
    - [ ] 0.3 Push branch to `origin` when ready for CI/PR (optional until first push).

- [ ] 1.0 Agent projection + Copilot rename + validate expectations + IDE-ARTIFACTS
    - [ ] 1.1 Re-read `docs/IDE-AGENTS-RESEARCH.md`: summary table, per-tool **Installer decision**, Antigravity skip, Gemini `experimental.enableAgents`, Codex skip.
    - [ ] 1.2 In `install.sh`, add `install_agents_copilot()` — `mkdir -p` dest, `find` `*.md` in source agents dir, `cp` to `$dst/${basename}.agent.md`, respect `DRY_RUN`, log each copy; **no** symlink in this function.
    - [ ] 1.3 In `install.sh`, extend **`copilot`** branch: call `install_agents_copilot` for agents; keep existing `.github/skills/` projection; ensure symlink mode does not apply to Copilot agent copy path.
    - [ ] 1.4 In `install.sh`, extend **`claude`**: `install_dir_copy_or_link` `.agents/agents` → `.claude/agents` and skills → `.claude/skills` (match existing patterns for `cursor`).
    - [ ] 1.5 In `install.sh`, extend **`gemini`**: agents → `.gemini/agents/`, skills → `.gemini/skills/`.
    - [ ] 1.6 In `install.sh`, extend **`opencode`**: agents → `.opencode/agents/`, skills → `.opencode/skills/`.
    - [ ] 1.7 Confirm **`antigravity`** branch does **not** gain `.agent/agents/`; skills-only projection unchanged per `IDE-ARTIFACTS.md`.
    - [ ] 1.8 **Gemini settings:** implement JSON merge for `.gemini/settings.json` (`experimental.enableAgents: true`) **or** add a short **INSTALL.md** / **IDE-ARTIFACTS** note for a manual one-time step — pick one and document the other as fallback.
    - [ ] 1.9 Mirror all of the above in `install.ps1`: `Install-AgentsCopilot`, parallel `case`/function branches, `DRY_RUN` parity.
    - [ ] 1.10 `validate-kit.sh`: extend `check_layout` / `--expect-ide` (or equivalent) so `claude`, `copilot`, `gemini`, `opencode` can validate expected agent dirs when flags are used.
    - [ ] 1.11 `validate-kit.ps1`: mirror 1.10.
    - [ ] 1.12 Update `tests/validate-kit.Tests.ps1` (and/or `validate-kit.bats.sh`) if new behavior needs regression coverage.
    - [ ] 1.13 `docs/IDE-ARTIFACTS.md`: add **agents** to projection table; **Limitations** for Codex (TOML), Windsurf (AGENTS.md), Gemini (enable flag + frontmatter), Antigravity (no agent projection).
    - [ ] 1.14 Smoke: run installer against a temp `--target` for each of `claude`, `copilot`, `gemini`, `opencode`; list dirs; confirm Copilot outputs `*.agent.md`.
    - [ ] 1.15 Run `./scripts/validate-kit.sh` (and `--strict` if applicable) on the kit repo after changes.

- [ ] 2.0 Deepen rules + validator rule-line check
    - [ ] 2.1 **safety.md:** expand to ~60–100 lines — Scope; When this rule applies; Required behaviors (with examples); Prohibited behaviors; Edge cases; Conflict resolution; Rationale; Verification checklist.
    - [ ] 2.2 **universal.md:** same section pattern as 2.1.
    - [ ] 2.3 **code-quality.md:** same section pattern.
    - [ ] 2.4 **output-format.md:** same section pattern.
    - [ ] 2.5 **project-onboarding.md:** same section pattern.
    - [ ] 2.6 `validate-kit.sh`: implement `check_rule_lines` (or equivalent), read `VALIDATE_KIT_MIN_RULE_LINES` (default **40**), iterate rule files, fail in `--strict` when below threshold.
    - [ ] 2.7 `validate-kit.ps1`: mirror 2.6.
    - [ ] 2.8 Document `VALIDATE_KIT_MIN_RULE_LINES` in `INSTALL.md` or validator help text if not already present.
    - [ ] 2.9 Run `./scripts/validate-kit.sh --strict` until green; fix any rule length or content issues.

- [ ] 3.0 CI workflow (validate strict)
    - [ ] 3.1 Create `.github/workflows/validate.yml` with `workflow_dispatch` optional if useful.
    - [ ] 3.2 Trigger on `push` and `pull_request` to `main` (adjust if default branch differs).
    - [ ] 3.3 Job on `ubuntu-latest`: `actions/checkout@v4`, run `chmod +x scripts/validate-kit.sh` if needed, then `./scripts/validate-kit.sh --strict`.
    - [ ] 3.4 Add `env: VALIDATE_KIT_MIN_RULE_LINES: 40` **only when** Item 2 is complete and local strict passes (otherwise document why env is omitted).
    - [ ] 3.5 Open a PR or push to a branch and confirm Actions green.

- [ ] 4.0 Template improvements
    - [ ] 4.1 `agent-template.md`: add top comment referencing `docs/KIT.md` and 200-line convention; expand to ~120–150 lines.
    - [ ] 4.2 `agent-template.md`: add Core philosophy; Scenario bank (2 skeletons); Handoffs; Anti-patterns; Success metrics; Completion checklist (align with plan).
    - [ ] 4.3 `rule-template.md`: expand to ~50 lines — When this rule applies; Required behaviors; Prohibited behaviors; Edge cases; Conflict resolution.
    - [ ] 4.4 Run `./scripts/validate-kit.sh --strict` (templates may be referenced by validator — confirm no regressions).

- [ ] 5.0 Rich skill structure — documentation only
    - [ ] 5.1 In `docs/KIT.md`, add section **Future direction: rich skill structure** with ASCII or bullet tree (`SKILL.md`, `scripts/`, `references/`, `assets/`, etc.).
    - [ ] 5.2 State explicitly **Not implemented — documentation only** and that recursive copy in installer is already sufficient for a future migration.
    - [ ] 5.3 Cross-link from `docs/IDE-ARTIFACTS.md` or `INSTALL.md` only if it helps discoverability (optional).

---

_Plan: `precious-purring-muffin` · Research: `IDE-AGENTS-RESEARCH.md` · Remember the check-off rule at the top of this file._
