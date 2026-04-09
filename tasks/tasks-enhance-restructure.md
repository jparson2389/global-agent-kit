# Tasks: Enhance & restructure kit install

Task list derived from `.cursor/plans/enhance-restructure.plan.md` (portable `.agents/` kit, root `docs/` / `scripts/` / `tasks/`, IDE-aware projection, validation, documentation).

**Status:** Completed in one implementation pass (2026-04-04). Branch task **0.0** skipped (workspace not a git repository yet).

**Sync rule:** The plan file [`.cursor/plans/enhance-restructure.plan.md`](../.cursor/plans/enhance-restructure.plan.md) has parallel YAML `todos` in its frontmatter. When you change this checklist (complete, reopen, or add phases), **update those `todos` statuses** so this file and the plan never disagree. A “completed” task list with a plan still showing `pending` (or the reverse) is a tracking bug.

## Relevant Files

- `scripts/install.sh` — Bash installer; dry-run, path normalization, `.agents/` copy/symlink, IDE flags and projection.
- `scripts/install.ps1` — PowerShell installer; parity with `install.sh` for Windows and non-interactive use.
- `scripts/validate-kit.sh` — Validates agents/skills/rules/commands under `.agents/`; layout and skill-quality checks.
- `scripts/validate-kit.ps1` — PowerShell counterpart for `validate-kit.sh`.
- `docs/TOOLING.md` — Tooling map; links to IDE matrix and install contract.
- `docs/IDE-ARTIFACTS.md` — Per-IDE artifact matrix and projection policy.
- `docs/INSTALL.md` — Install contract: flags, topologies, copy vs symlink, examples (Git Bash + PowerShell).
- `docs/KIT.md` — Handbook; `.agents/` layout and links.
- `AGENTS.md` — Repo-level agent index; paths updated to `.agents/agents/`.
- `README.md` — Onboarding links.
- `.agents/` — Canonical portable kit.
- `tasks/tasks-enhance-restructure.md` — This checklist.

### Notes

- This repository has **no Node/Jest** setup; verification is **manual** or **scripted** (install `--dry-run`, `validate-kit.*`). Optional: **Bats** / **Pester** later.
- **Stub path:** `AGENTS.kit-stub.md` is written at **target repo root** so `--mode symlink` never writes into the linked kit source tree.

## Instructions for Completing Tasks

**IMPORTANT:** As you complete each task, check it off by changing `- [ ]` to `- [x]`.

## Tasks

- [x] 0.0 Create feature branch
    - [x] 0.1 Skipped: workspace is not a git repository yet; run `git init` and branch when ready.
- [x] 1.0 Phase 0 — Per-IDE research and artifact matrix
    - [x] 1.1–1.7 Documented in `docs/IDE-ARTIFACTS.md`; linked from `docs/TOOLING.md`, `README.md`, `docs/KIT.md`.
- [x] 2.0 Phase 1 — Stabilize installer behavior (`install.sh` / `install.ps1`)
    - [x] 2.1–2.7 Dry-run has no mkdir/copy; kit from `$KIT_ROOT/.agents/`; `--with-docs` targets repo root `docs/`; verified via WSL/PowerShell dry-run.
- [x] 3.0 Phase 2 — IDE-aware installation (flags, prompt, auto-detect, multi-IDE projection)
    - [x] 3.1–3.8 `--ide`, `--ide-mode`, `--no-interactive`, `--auto-detect` / `--no-auto-detect`; projection in both scripts.
- [x] 4.0 Phase 3 — Copy vs symlink projection strategy
    - [x] 4.1–4.3 `--ide-mode`; documented in `docs/INSTALL.md`.
- [x] 5.0 Phase 4 — Validation and skill quality gates
    - [x] 5.1–5.5 `.agents/` roots; rules/commands; `--expect-ide` / `-ExpectIde`; skill quality warnings; validators pass on repo.
- [x] 6.0 Phase 5 — Documentation contract (`INSTALL.md` / `TOOLING.md`)
    - [x] 6.1–6.6 `INSTALL.md`, `TOOLING.md`, `KIT.md`, `README.md`, `AGENTS.md` updated.
