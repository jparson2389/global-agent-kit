# global-agent-kit — AGENTS.md

> **You are working on the kit itself, not a project that uses it.**
> The `.agents/`, `.claude/`, `.cursor/`, `.codex/` directories in this repo are the **product being authored and maintained** — they are not dev tools for this repo. Don't treat them as instructions that apply to your current work here. This file is what governs your behavior in this repo.

## What this repo is

`global-agent-kit` is a **kit authorship repo**. It produces a portable set of markdown instructions — agents, skills, rules, commands, and templates — that can be installed into any other project via `scripts/install.*`. Once installed, those artifacts live under `TARGET/.agents/` and are projected into IDE-native paths (`.cursor/`, `.claude/`, `.codex/`, `.github/`, etc.) depending on which tools the target repo uses.

**Your job here is to author, improve, and validate those artifacts.** You are not a user of the kit; you are a contributor to it.

## Repository layout

```text
.agents/            ← The portable kit (this is what gets installed into other repos)
  agents/           — Persona definitions (15 agents, 200-line minimum each)
  skills/           — Focused workflows (SKILL.md per skill, 200-line minimum)
  rules/            — Always-on constraints (safety, quality, output format, etc.)
  commands/         — Named operational playbooks (build, plan, ship, test, review)
  templates/        — Starters for new agent/skill/rule/command files

.claude/            ← Claude Code projection of kit skills (product artifact, not your instructions)
.cursor/            ← Cursor projection of kit agents/skills/rules (product artifact)
.codex/             ← Codex projection of kit rules (product artifact)
.github/workflows/  ← CI (markdown lint)

docs/               — Handbook: KIT.md, INSTALL.md, SUBAGENTS.md, IDE-ARTIFACTS.md, TOOLING.md
scripts/            — install.ps1, install.sh, validate-kit.ps1, validate-kit.sh
tasks/              — Planning checklists for ongoing work
tests/              — validate-kit.Tests.ps1 (Pester), validate-kit.bats.sh (bats)
```

## Setup

```bash
npm install          # installs markdownlint-cli2 and prettier (markdown tooling only)
```

No other runtime dependencies. Node/npm is only needed for markdown linting and formatting.

## Validation (run this after any kit change)

The validator checks frontmatter, line counts, and structural requirements across `.agents/`.

```bash
# Bash (macOS / Linux / Git Bash / WSL)
./scripts/validate-kit.sh            # warnings on issues
./scripts/validate-kit.sh --strict   # exit non-zero on any warning (use in CI)

# PowerShell (Windows)
.\scripts\validate-kit.ps1
.\scripts\validate-kit.ps1 -Strict
```

Always run the validator before committing changes to `.agents/`.

## Linting and formatting

```bash
npm run lint:md          # lint all markdown (kit + handbook)
npm run lint:md:fix      # auto-fix lint issues
npm run format:md        # prettier format all markdown
npm run check:md         # prettier check + lint (CI-style, no writes)
```

Run `npm run check:md` before committing handbook or kit markdown changes.

## Testing

```bash
# PowerShell — Pester test suite for the validator scripts
Invoke-Pester tests/validate-kit.Tests.ps1

# Bash — bats test suite
bash tests/validate-kit.bats.sh
```

Tests cover validator behavior (line count enforcement, frontmatter checks, IDE path expectations). Add or update tests when changing `scripts/validate-kit.*`.

## Authoring standards

### 200-line minimum

Every file in `.agents/agents/` and every `SKILL.md` in `.agents/skills/` must be at least **200 lines of substantive content**. This is a depth requirement, not padding. The validator warns on short files; `--strict` fails the run.

A compliant file includes: mandate + philosophy, key responsibilities, a phase-by-phase workflow, a scenario bank (3–6 examples), handoffs, anti-patterns, and a completion checklist.

### Frontmatter

All kit files require YAML frontmatter with at minimum `name` and `description`. Agents also include `version` in the root `AGENTS.md`. The validator checks for missing frontmatter.

### Templates

Use the starters in `.agents/templates/` when creating new files. They enforce consistent section order and required fields across agents, skills, rules, and commands.

### Markdown tables

This repo uses a **Markdown table prettifier** (e.g. the VS Code Markdown Table extension) to align table columns. Prettier must not reformat those tables — it collapses the padding and breaks the alignment.

**Always wrap tables with prettier-ignore comments:**

```markdown
<!-- prettier-ignore-start -->
| Column A | Column B |
|----------|----------|
| value    | value    |
<!-- prettier-ignore-end -->
```

Apply this to every table in `.agents/`, `docs/`, `tasks/`, and any other markdown file in the repo. The existing tables in `docs/IDE-AGENTS-RESEARCH.md` and `docs/IDE-ARTIFACTS.md` demonstrate the correct pattern.

## Adding new content

### New agent

1. Copy `.agents/templates/agent-template.md` → `.agents/agents/<name>.md`
2. Fill every section; meet the 200-line minimum with real content
3. Add a row to the routing table in `docs/SUBAGENTS.md`
4. Link the agent in related agents' **Handoffs** sections
5. Run `./scripts/validate-kit.sh --strict`

### New skill

1. Create `.agents/skills/<name>/SKILL.md` from `.agents/templates/skill-template.md`
2. Include: scope, trigger condition, branching paths, evidence ladder, failure modes, worked examples (2–3), composes-with links, completion checklist
3. Reference the skill from any agent whose mandate overlaps
4. Run `./scripts/validate-kit.sh --strict`

### New rule

1. Copy `.agents/templates/rule-template.md` → `.agents/rules/<name>.md`
2. Expand to 60–100 lines: Scope, When it applies, Required behaviors (with examples), Prohibited behaviors, Edge cases, Rationale, Verification checklist
3. Run `./scripts/validate-kit.sh --strict`

### New command

1. Copy `.agents/templates/command-template.md` → `.agents/commands/<name>.md`
2. Include: Purpose, Command steps, Expected result, Verification

## Versioning

Track kit version in the `version` field of this file's frontmatter. Bump **minor** when adding agents or skills; bump **patch** for corrections and clarifications.

Current version: **0.2.1**

## Before committing

- `./scripts/validate-kit.sh --strict` — exits 0
- `npm run check:md` — no errors
- If you changed validator scripts: run `Invoke-Pester tests/validate-kit.Tests.ps1`

## Installing the kit into another repo

This is documented in `docs/INSTALL.md`. The short version:

```bash
# Bash
./scripts/install.sh --target /path/to/other-repo --ide cursor

# PowerShell
.\scripts\install.ps1 -Target 'C:\path\to\other-repo' -Ide cursor -NoInteractive
```

## Key docs

```markdown
<!-- prettier-ignore-start -->
| Doc                     | Purpose                                                                   |
|-------------------------|---------------------------------------------------------------------------|
| `docs/KIT.md`           | Full layout, read order, portability model, 200-line convention rationale |
| `docs/SUBAGENTS.md`     | Agent routing table and selection guide                                   |
| `docs/IDE-ARTIFACTS.md` | Per-IDE projection paths and limitations table                            |
| `docs/INSTALL.md`       | Install script flags, dry-run, symlink caveats                            |
| `docs/TOOLING.md`       | How the kit maps to VS Code, Cursor, Claude Code, Codex                   |
<!-- prettier-ignore-end -->
```
