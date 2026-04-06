# Tooling map

How this kit lines up with common editors and agent setups. Use **repo-relative paths** in your project; link to this file from the project `AGENTS.md` if helpful.

**Authoritative matrix (paths, load behavior, projection policy):** **[IDE-ARTIFACTS.md](IDE-ARTIFACTS.md)** · **Install flags and examples:** **[INSTALL.md](INSTALL.md)** · Skills path summary: [awesome-agent-skills](https://github.com/VoltAgent/awesome-agent-skills).

## VS Code and VS Code Insiders

Same workspace folder, same files. Open the repo and use the **integrated terminal** to run `scripts/install.ps1` or `scripts/install.sh` as described in [INSTALL.md](INSTALL.md). You can optionally define [Tasks](https://code.visualstudio.com/docs/editor/tasks) in your own project—this kit does not ship `.vscode/tasks.json`.

## Cursor

- **Subagents, skills, and rules:** Cursor loads custom **[Subagents](https://cursor.com/docs/agent/subagents)** from **`.cursor/agents/`**, **[Cursor Skills](https://cursor.com/docs/context/skills)** from **`.cursor/skills/`**, and **[Rules for AI](https://cursor.com/docs/context/rules-for-ai)** from **`.cursor/rules/`**. The portable kit lives under **`.agents/`**; run the installer with **`--ide cursor`** (or **`vscode`** / **`code-insiders`**) so personas and skills/rules are **projected**—**`.agents/` alone does not populate** `.cursor/agents`, `.cursor/skills`, or `.cursor/rules` automatically.
- **Plans:** **`.cursor/plans/`** is a Cursor product path. General planning artifacts for all tools stay in **`tasks/`** or **`docs/`** unless you adopt Cursor plans explicitly.
- **Project instructions:** Root `AGENTS.md` plus rules/skills as above.
- **Docs:** [Customizing Agents](https://cursor.com/learn/customizing-agents), [Agent workflows](https://cursor.com/docs/cookbook/agent-workflows).

## Claude Code

- **Project memory:** Anthropic documents `CLAUDE.md` and related project paths for persistent instructions. See [Claude Code memory](https://docs.anthropic.com/en/docs/claude-code/memory).
- **Subagents:** Custom subagents are separate from this kit’s markdown layout; use `agents/*.md` as **source material** for prompts or subagent definitions rather than assuming a file path match. See [Subagents](https://code.claude.com/docs/en/sub-agents.md).
- **Routing:** For the full subagent list and selection guidance, see [`docs/SUBAGENTS.md`](SUBAGENTS.md).
- **Troubleshooting:** If an agent behaves unexpectedly, check that the agent file meets the 200-line minimum (run `scripts/validate-kit.ps1` or `validate-kit.sh`). Thin agent files produce thin behavior.

## AGENTS.md and Codex-style hierarchies

Some workflows merge multiple `AGENTS.md` files from repo root toward the current directory. This kit’s root `AGENTS.md` is written to compose with a **project-specific** `AGENTS.md` in the target repo (project wins on conflict). For Codex and similar tools, follow the product’s current documentation for search order and limits.

## Validation (`validate-kit`)

From the kit root:

- **PowerShell:** `powershell -NoProfile -File scripts/validate-kit.ps1` — checks **`.agents/agents/*.md`**, **`.agents/skills/**/SKILL.md`**, plus **rules** and **commands** under **`.agents/`** for frontmatter; warns on short agents/skills (default **200** lines); optional **skill quality** hints (absolute paths, vague descriptions).
- **Strict CI gate:** `... -Strict` — fails (exit **1**) when strict rules apply.
- **Optional layout:** `-ExpectIde cursor` / `claude` verifies projected folders exist (for repos that already ran install with projection).
- **bash:** `./scripts/validate-kit.sh` — same; `VALIDATE_KIT_STRICT=1` or `--strict`; `--expect-ide=cursor`. Optional: `VALIDATE_KIT_MIN_LINES=200`.

See also §The 200-line convention in [`KIT.md`](KIT.md).

## What not to duplicate here

Vendor UIs, quotas, and exact config filenames change. Prefer **links** and short mapping notes in this file over pasting upstream docs.
