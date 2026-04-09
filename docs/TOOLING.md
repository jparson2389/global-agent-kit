# Tooling map

How this kit lines up with common editors and agent setups. Use **repo-relative paths** in your project; link to this file from the project `AGENTS.md` if helpful.

**Authoritative matrix (paths, load behavior, projection policy):** **[IDE-ARTIFACTS.md](IDE-ARTIFACTS.md)** · **Install flags and examples:** **[INSTALL.md](INSTALL.md)** · Skills path summary: [awesome-agent-skills](https://github.com/VoltAgent/awesome-agent-skills).

## VS Code and VS Code Insiders

Same workspace folder, same files. Open the repo and use the **integrated terminal** to run `scripts/install.ps1` or `scripts/install.sh` as described in [INSTALL.md](INSTALL.md). This repo also ships **`.vscode/tasks.json`** with shared Markdown lint/format tasks.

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

- **PowerShell:** `powershell -NoProfile -File scripts/validate-kit.ps1` — checks **`.agents/agents/*.md`**, **`.agents/skills/**/SKILL.md`**, plus **rules** and **commands** under **`.agents/`** for frontmatter; warns on short agents/skills (default **200** lines); optional **skill quality\*\* hints (absolute paths, vague descriptions).
- **Strict CI gate:** `... -Strict` — fails (exit **1**) when strict rules apply.
- **Optional layout:** `-ExpectIde cursor` / `claude` verifies projected folders exist (for repos that already ran install with projection).
- **Cursor agent parity:** `-CheckCursorParity` (PowerShell) or `--check-cursor-parity` / `VALIDATE_KIT_CHECK_CURSOR_PARITY=1` (bash) — each **`.agents/agents/*.md`** must exist under **`.cursor/agents/`** with identical content (SHA-256). CI runs this after **`npm run check:md`**.
- **bash:** `./scripts/validate-kit.sh` — same; `VALIDATE_KIT_STRICT=1` or `--strict`; `--expect-ide=cursor`; `--check-cursor-parity`. Optional: `VALIDATE_KIT_MIN_LINES=200`.

See also §The 200-line convention in [`KIT.md`](KIT.md).

## Markdown lint and format

From the kit root:

- **Install:** `npm ci`
- **Lint (all):** `npm run lint:md` — runs **kit** lint, then **handbook** lint
- **Lint kit only:** `npm run lint:md:kit` — **`.agents/`**, **`.cursor/`**, **`.claude/`**, **`.codex/`** (installer-shaped globs). Kit rules live in [`.markdownlint.kit.jsonc`](../.markdownlint.kit.jsonc); each kit tree has a nested `.markdownlint.jsonc` that **`extends`** that file so markdownlint-cli2 overrides the repo-root handbook config (passing `--config .markdownlint.kit.jsonc` alone did not, because the root config merged on top).
- **Lint handbook only:** `npm run lint:md:handbook` — repo root `*.md`, **`docs/`**, **`tasks/`** using [`.markdownlint.handbook.jsonc`](../.markdownlint.handbook.jsonc)
- **Auto-fix (where rules support it):** `npm run lint:md:fix`
- **Format:** `npm run format:md` — Prettier (explicit globs include kit and projection folders, not only `**/*.md`). **[`.prettierrc`](../.prettierrc)** uses **`proseWrap: "preserve"`** for handbook-style docs; **agents and skills** under **`.agents/agents/`**, **`.agents/skills/**`**, and matching **`.cursor/agents/`** / **`.cursor/skills/**`** paths use **`proseWrap: "always"`** (**`printWidth` 88**) so long body paragraphs wrap for readability while YAML frontmatter (including **`description: >-`**) stays stable.
- **Check (CI-style):** `npm run check:md`

**Projection parity:** treat **`.agents/agents/*.md`** as canonical for Cursor agent definitions. After editing those files, refresh **`.cursor/agents/`** with the same content (for example PowerShell: `Copy-Item -Path .agents/agents/*.md -Destination .cursor/agents/ -Force` from the repo root) so `npm run lint:md:kit` and IDE lint stay aligned.

**Editor default:** `.markdownlint.jsonc` matches the **handbook** profile so VS Code does not apply stricter kit rules to every file while you edit. Files under **`.agents/`** and **`.cursor/`** (and other kit paths with a nested config) still resolve the **kit** profile when the extension lints those paths. CI and `npm run lint:md` enforce both.

Recommended editor extensions:

- **Prettier** (`esbenp.prettier-vscode`)
- **Markdownlint** (`DavidAnson.vscode-markdownlint`)

Editor notes:

- The **repo config is authoritative**: **`.prettierrc`**, **`.markdownlint.kit.jsonc`** / **`.markdownlint.handbook.jsonc`**, **`.editorconfig`**, npm scripts, and CI define expected results.
- Personal **Cursor / VS Code** settings can layer on convenience features such as **format on save**, but contributors should align those settings with the committed repo config.
- If your editor uses **`prettier.requireConfig`**, formatting still works here because the repo now provides **`.prettierrc`**.
- Editor markdownlint fixes are optional convenience only; **`npm run lint:md`** and CI remain the shared gate.

Optional shared editor helpers:

- **`.vscode/tasks.json`** provides **Format Markdown**, **Lint Markdown**, and **Check Markdown** tasks that mirror the npm scripts.
- **`.vscode/launch.json`** is allowed by **`.gitignore`** if you later want to add shared debug configurations, but this repo does not require it for Markdown tooling.

## What not to duplicate here

Vendor UIs, quotas, and exact config filenames change. Prefer **links** and short mapping notes in this file over pasting upstream docs.
