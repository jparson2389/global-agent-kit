# Per-IDE artifact matrix (global-agent-kit)

This document records **where each tool expects project-local artifacts** (skills, rules, agents, and related files), whether those paths are **loaded automatically** or **reference-only**, and **official documentation** used as the source of truth. It drives the **projection policy** for `scripts/install.sh` and `scripts/install.ps1`.

**Related:** [awesome-agent-skills](https://github.com/VoltAgent/awesome-agent-skills) (skills paths and quality guidance) · [TOOLING.md](TOOLING.md) · [INSTALL.md](INSTALL.md).

## Skills — project paths (summary)

<!-- prettier-ignore-start -->
| Tool / product | Project skills path | Global path                     | Doc                                                                                           |
|----------------|---------------------|---------------------------------|-----------------------------------------------------------------------------------------------|
| Antigravity    | `.agent/skills/`    | `~/.gemini/antigravity/skills/` | [Antigravity Skills](https://antigravity.google/docs/skills)                                  |
| Claude Code    | `.claude/skills/`   | `~/.claude/skills/`             | [Claude Code Skills](https://docs.anthropic.com/en/docs/claude-code/skills)                   |
| Codex          | `.agents/skills/`   | `~/.agents/skills/`             | [Codex Skills](https://developers.openai.com/codex/skills)                                    |
| Cursor         | `.cursor/skills/`   | `~/.cursor/skills/`             | [Cursor Skills](https://cursor.com/docs/context/skills)                                       |
| Gemini CLI     | `.gemini/skills/`   | `~/.gemini/skills/`             | [Gemini CLI Skills](https://geminicli.com/docs/cli/skills/)                                   |
| GitHub Copilot | `.github/skills/`   | `~/.copilot/skills/`            | [Copilot agent skills](https://docs.github.com/en/copilot/concepts/agents/about-agent-skills) |
| OpenCode       | `.opencode/skills/` | `~/.config/opencode/skills/`    | [OpenCode Skills](https://opencode.ai/docs/skills)                                            |
| Windsurf       | `.windsurf/skills/` | `~/.codeium/windsurf/skills/`   | [Windsurf Cascade Skills](https://docs.windsurf.com/windsurf/cascade/skills)                  |
<!-- prettier-ignore-end -->

Confirm field-level expectations (YAML shape, `SKILL.md`) in each vendor's skills doc before relying on automation.

## Artifact matrix by stack

Cells use: **Path** = recognized project path(s); **Load** = auto vs manual/reference; **Notes** = format or caveats.

### Cursor (Cursor agent / Rules / Skills)

<!-- prettier-ignore-start -->
| Artifact                   | Path                    | Load                           | Notes                                                                                                                                                                                                                                                        |
|----------------------------|-------------------------|--------------------------------|--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| **Subagents**              | `.cursor/agents/`       | Auto (Agent / subagent picker) | One markdown file per custom subagent; YAML frontmatter per [Subagents](https://cursor.com/docs/agent/subagents). The kit's personas live under **`.agents/agents/`**; the installer projects them here when `--ide cursor` (or `vscode` / `code-insiders`). |
| **Skills**                 | `.cursor/skills/`       | Auto (Skills feature)          | `SKILL.md` per skill folder; see [Cursor Skills](https://cursor.com/docs/context/skills).                                                                                                                                                                    |
| **Rules**                  | `.cursor/rules/`        | Auto                           | `.mdc` / markdown per [Rules for AI](https://cursor.com/docs/context/rules-for-ai).                                                                                                                                                                          |
| **Plans**                  | `.cursor/plans/`        | Product feature (Cursor)       | Cursor-specific; not a universal standard. Keep kit planning in `tasks/` / `docs/` for portability.                                                                                                                                                          |
| **Project instructions**   | Root `AGENTS.md`, rules | Auto                           | See Cursor docs on context.                                                                                                                                                                                                                                  |
| **Kit `docs/` (handbook)** | **Not** `.cursor/docs/` | **Do not mirror**              | No primary doc that loads arbitrary `.cursor/docs/` as handbook. Use **repo root `docs/`** in this kit.                                                                                                                                                      |
<!-- prettier-ignore-end -->

### VS Code and VS Code Insiders

Microsoft's VS Code docs do **not** define the same **`.cursor/skills/`** and **`.cursor/rules/`** layout as the Cursor app. Many teams still use **repo-level `.cursor/`** when they use **Cursor-compatible** tooling in the workspace (for example the Cursor extension or the same repo in Cursor and VS Code). The installer maps **`--ide vscode`** and **`--ide code-insiders`** to the **same projection as `cursor`** (rules + skills under **`.cursor/`**). If your stack does not read those paths, use **`none`** / **`generic`** and keep the kit only under **`.agents/`**.

### Claude Code

<!-- prettier-ignore-start -->
| Artifact             | Path                                  | Load              | Notes                                                                                                                                      |
|----------------------|---------------------------------------|-------------------|--------------------------------------------------------------------------------------------------------------------------------------------|
| **Skills**           | `.claude/skills/`                     | Auto              | See [Claude Code Skills](https://docs.anthropic.com/en/docs/claude-code/skills).                                                           |
| **Memory / project** | `CLAUDE.md`, `.claude/`               | Auto / configured | [Memory](https://docs.anthropic.com/en/docs/claude-code/memory).                                                                           |
| **Subagents**        | `.claude/agents/` (documented layout) | Auto              | Kit `agents/*.md` paths **do not** match 1:1; treat kit personas as **source material** for definitions. See [SUBAGENTS.md](SUBAGENTS.md). |
| **Kit `docs/`**      | **Not** `.claude/docs/` by default    | **Do not mirror** | Handbook stays at **repo root `docs/`** unless vendor docs prove a loaded path.                                                            |
<!-- prettier-ignore-end -->

### OpenAI Codex (CLI / IDE integrations)

<!-- prettier-ignore-start -->
| Artifact        | Path                   | Load              | Notes                                                                                                                                       |
|-----------------|------------------------|-------------------|---------------------------------------------------------------------------------------------------------------------------------------------|
| **Skills**      | `.agents/skills/`      | Auto              | Aligns with **canonical kit** layout; projection may be a no-op for skills. See [Codex Skills](https://developers.openai.com/codex/skills). |
| **Kit `docs/`** | **Not** `.codex/docs/` | **Do not mirror** | Use repo root `docs/`.                                                                                                                      |
<!-- prettier-ignore-end -->

### GitHub Copilot (agent skills)

<!-- prettier-ignore-start -->
| Artifact                 | Path                               | Load                           | Notes                                                                                            |
|--------------------------|------------------------------------|--------------------------------|--------------------------------------------------------------------------------------------------|
| **Skills**               | `.github/skills/`                  | Auto (when using agent skills) | See [About agent skills](https://docs.github.com/en/copilot/concepts/agents/about-agent-skills). |
| **Rules / instructions** | Varies (editor + Copilot settings) | Mixed                          | No single `rules/` path identical to Cursor; follow GitHub docs for your stack.                  |
<!-- prettier-ignore-end -->

### Windsurf, Gemini CLI, OpenCode, Antigravity

Use the **Skills** table above for **skills** paths. **Rules**, **commands**, and **plans** differ by product; if not documented for that stack, keep content **canonical under `.agents/`** only (reference or manual copy).

## Plans (portability)

<!-- prettier-ignore-start -->
| Environment      | Plans / planning artifacts                                                                                               |
|------------------|--------------------------------------------------------------------------------------------------------------------------|
| **Cursor**       | May use **`.cursor/plans/`** for product plan files.                                                                     |
| **Other stacks** | **No universal** vendor `plans/` path. Use **`tasks/`**, **`docs/`**, or `.agents/` as **canonical** planning locations. |
<!-- prettier-ignore-end -->

## Kit / repo documentation (`docs/`)

<!-- prettier-ignore-start -->
| Topic                     | Policy                                                                                                                                       |
|---------------------------|----------------------------------------------------------------------------------------------------------------------------------------------|
| **Handbook in this repo** | **`docs/`** at **repository root** (with `scripts/`, `tasks/`).                                                                              |
| **`.<vendor>/docs/`**     | **Default: do not create** (e.g. `.cursor/docs/`, `.claude/docs/`) — **not** a cross-tool convention and not assumed loaded.                 |
| **Exception**             | Only if **primary vendor documentation** states that path is read by the agent stack; cite the doc in [TOOLING.md](TOOLING.md) or this file. |
<!-- prettier-ignore-end -->

## Gaps and unknowns

Where official docs do not define a path, the matrix marks behavior as **unknown** or **not supported** for auto-load. The installer **must not** invent mirrored trees (especially `*/docs/`, `*/tasks/`) without evidence.

---

## Projection policy (installer)

**Canonical kit on disk (consumer repo):**

- **`TARGET/.agents/`** — portable kit: `agents/`, `skills/`, `rules/`, `commands/`, `templates/` (from kit source `$KIT_ROOT/.agents/`).

**Always installed first:** populate or symlink **`TARGET/.agents/`** before any IDE projection.

**Projected by `--ide` (from `.agents/`):**

<!-- prettier-ignore-start -->
| IDE flag                  | What we project                                                                                                   | Default mechanism                                 |
|---------------------------|-------------------------------------------------------------------------------------------------------------------|---------------------------------------------------|
| `cursor`                  | `.agents/agents` → `.cursor/agents/`; `.agents/rules` → `.cursor/rules/`; `.agents/skills` → `.cursor/skills/`    | `--ide-mode` (`copy` default; `symlink` optional) |
| `vscode`, `code-insiders` | Same as **`cursor`** (includes **`.cursor/agents/`** for subagents)                                               | same                                              |
| `claude`                  | `.agents/skills` → `.claude/skills/`                                                                              | same                                              |
| `copilot`                 | `.agents/skills` → `.github/skills/`                                                                              | same                                              |
| `codex`                   | Skills already at `.agents/skills/` (Codex canonical); no extra skills tree unless you choose copy mode elsewhere | —                                                 |
| `gemini`                  | `.agents/skills` → `.gemini/skills/`                                                                              | same                                              |
| `windsurf`                | `.agents/skills` → `.windsurf/skills/`                                                                            | same                                              |
| `opencode`                | `.agents/skills` → `.opencode/skills/`                                                                            | same                                              |
| `antigravity`             | `.agents/skills` → `.agent/skills/`                                                                               | same                                              |
| `none` / `generic`        | **No** vendor projection                                                                                          | —                                                 |
<!-- prettier-ignore-end -->

**Never projected by default (unless vendor doc proves auto-load):**

- Repo root **`docs/`**, **`scripts/`**, **`tasks/`** → stay at **target repo root** when using `--with-docs` / handbook copy — **not** into `.cursor/docs/` etc.
- **`commands/`**, **`templates/`**, **`agents/`** personas → remain under **`.agents/`** unless a future matrix row documents a supported vendor path.

**Refresh:** Re-run the installer with the same flags to refresh **copy** projections; **symlink** projections stay tied to `.agents/` automatically.
