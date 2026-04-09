# Task list: Universal agent kit

Implementation checklist for evolving `.global-agents` into a portable agent kit (local-only; **no git / no feature branch**). **`.vscode/tasks.json` is out of scope**—use Terminal for scripts and validation.

## Relevant Files

- `AGENTS.md` — Root contract: layout, loading order, overrides, cross-IDE notes, version in frontmatter.
- `docs/KIT.md` — Canonical deep entry for the kit (folder roles, read order, portability).
- `README.md` — Short pointer to `docs/KIT.md`.
- `docs/TOOLING.md` — Maps kit folders to VS Code family, Cursor, Claude Code, AGENTS.md-style flows (links, not pasted vendor docs).
- `docs/INSTALL.md` — How to run install scripts from PowerShell and bash; no Run Task section.
- `scripts/install.ps1` — Windows: `-Target`, `-Mode Copy|Symlink`, `-DryRun`, `-Force`, `-WithDocs`.
- `scripts/install.sh` — Unix: `--target`, `--mode`, `--dry-run`, `--force`, `--with-docs`.
- `templates/agent-template.md` — Full agent template.
- `templates/skill-template.md` — Full skill template.
- `templates/rule-template.md` — Full rule template.
- `templates/command-template.md` — Full command template.
- `agents/*.md` — Aligned with agent template (incl. Verification).
- `skills/*/SKILL.md` — Aligned with skill template (incl. Trigger phrases + Verification).
- `scripts/validate-kit.ps1`, `scripts/validate-kit.sh` — Frontmatter checks.

### Notes

- This repo is **not** a git project; **task 0.0 (feature branch) is omitted** by request.
- **Do not add** `.vscode/tasks.json` for this effort.
- Verification: **`install -DryRun`**, **`validate-kit.ps1` / `validate-kit.sh`** exit 0, spot-read `AGENTS.md` / `docs/KIT.md` / `docs/TOOLING.md`.
- Check off sub-tasks as you complete them (`- [ ]` → `- [x]`).

## Instructions for Completing Tasks

As you complete each sub-task, change `- [ ]` to `- [x]` in this file. Update after each sub-task, not only after whole parent tasks.

## Tasks

- [x] 1.0 **Documentation contract and root `AGENTS.md`**
    - [x] 1.1 Create `docs/` and add `docs/KIT.md` with: kit purpose; what `agents/`, `skills/`, `rules/`, `commands/`, `templates/` are for; suggested read order for an AI; note that project-specific rules live **in the target repo** after install (not in this kit copy).
    - [x] 1.2 Rewrite root `AGENTS.md`: keep/update YAML frontmatter; add `version` if useful; short index that points to `docs/KIT.md` for detail; state **portable repo-relative paths**; list standards (clarity, verify conventions, small changes, safety).
    - [x] 1.3 In `AGENTS.md`, document **precedence**: kit as source → install copies/links into a target repo → target repo’s own `AGENTS.md` / rules override (conceptual—no absolute paths).
    - [x] 1.4 In `AGENTS.md`, add a **Cross-IDE** paragraph: same folder opens in VS Code, VS Code Insiders, and Cursor; scripts run in integrated terminal; **no** `.vscode/tasks.json` in this effort.
    - [x] 1.5 Optional: add minimal `README.md` at kit root with one paragraph + link to `docs/KIT.md` (skip if you want `AGENTS.md` + `docs/KIT.md` only).

- [x] 2.0 **Deep templates** (agent, skill, rule, command)
    - [x] 2.1 Replace `templates/agent-template.md` with a full template: frontmatter (`name`, `description`); sections Purpose, Use When, Behavior, Do Not, Verification; `[optional]` placeholders where needed.
    - [x] 2.2 Replace `templates/skill-template.md` with: frontmatter; When to use; Trigger phrases; Steps; Output; Verification.
    - [x] 2.3 Replace `templates/rule-template.md` with: frontmatter; scope; rules list; Verification / how to tell it’s applied.
    - [x] 2.4 Replace `templates/command-template.md` with: frontmatter; Purpose; Command steps; Expected result; Verification.
    - [x] 2.5 Align naming and section order across the four templates so a new file “feels” like the same kit.

- [x] 3.0 **`docs/TOOLING.md`** (VS Code / Insiders, Cursor, Claude Code, AGENTS.md chains)
    - [x] 3.1 **VS Code / Insiders:** workspace folder is shared; Terminal runs `scripts/install.*`; link to VS Code Tasks docs only if you mention tasks as an optional future enhancement (do **not** add tasks.json now).
    - [x] 3.2 **Cursor:** how `rules/` relates to `.cursor/rules` or project rules; point to Cursor docs via links; `AGENTS.md` at project root.
    - [x] 3.3 **Claude Code:** `CLAUDE.md` / `.claude/` as parallel instructions; kit markdown as source material for prompts/subagents—no invented paths.
    - [x] 3.4 **AGENTS.md / Codex-style:** short note on hierarchical / merged `AGENTS.md` in target repos; link to a reputable reference; keep portable paths.
    - [x] 3.5 Keep the doc short; **no** long paste from vendor documentation.

- [x] 4.0 **Install scripts** (`install.ps1`, `install.sh`) and **`docs/INSTALL.md`**
    - [x] 4.1 Implement `scripts/install.ps1`: parameters `-Target`, `-Mode` (`Copy`|`Symlink`), `-DryRun`, `-Force`; copy or link `agents`, `skills`, `rules`, `commands`, `templates` into target; refuse overwrites without `-Force`; print actions in dry-run.
    - [x] 4.2 Implement `scripts/install.sh` with analogous behavior and the same semantics for flags (use `getopts` or long-form parsing as you prefer; document exact invocation).
    - [x] 4.3 Optionally emit or append a small **stub** snippet for the target repo’s `AGENTS.md` (instructions only—don’t auto-merge blindly); document behavior in `docs/INSTALL.md`.
    - [x] 4.4 Write `docs/INSTALL.md`: prerequisites; examples for PowerShell and bash; dry-run first; symlink caveats on Windows.
    - [x] 4.5 Run **`install.ps1 -DryRun`** (or equivalent) against a temp folder and confirm the printed plan looks correct. _(Run locally if sandbox blocks shell.)_

- [x] 5.0 **Optional kit validator** and hygiene checks
    - [x] 5.1 Choose one: `scripts/validate-kit.ps1`, `scripts/validate-kit.sh`, or both with shared checks.
    - [x] 5.2 Validate: each `agents/*.md` and `skills/*/SKILL.md` has frontmatter with `name` and `description` (or your chosen required keys).
    - [x] 5.3 Fail non-zero on missing frontmatter or empty template bodies in `templates/` (if still placeholder after Unit 2, adjust rule).
    - [x] 5.4 Document validator usage in `docs/INSTALL.md` or a line in `docs/KIT.md`.

- [x] 6.0 **Content pass** — align existing `agents/` and `skills/` to the new template shape
    - [x] 6.1 For each file in `agents/` (`generalist`, `planner`, `researcher`, `reviewer`, `debugger`), add/adjust sections to match `templates/agent-template.md` without changing intent (Purpose, Use When, Behavior, Do Not, Verification).
    - [x] 6.2 For each `skills/*/SKILL.md`, align to `templates/skill-template.md` (When to use, steps, output, verification).
    - [x] 6.3 Re-run validator (Unit 5) and fix any issues. _(Run `scripts/validate-kit.ps1` locally if sandbox blocks shell.)_
