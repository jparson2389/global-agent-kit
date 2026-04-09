# IDE Agent/Subagent Format Research

**Purpose:** Auditable, live-fetched research for agent file format requirements per tool. Used to determine which `--ide` targets in the installer should project agent files and in what format.

**Fetched:** 2026-04-06
**Method:** Context7 MCP + WebFetch on official documentation URLs
**Reviewer:** [You — please check URLs and flag any that 404 or contradict your own testing]

---

## Confidence key

<!-- prettier-ignore-start -->
| Rating         | Meaning                                                        |
|----------------|----------------------------------------------------------------|
| **HIGH**       | Explicit quote from official docs; URL confirmed 200 OK        |
| **MEDIUM**     | Official docs accessed but statement is inferred, not explicit |
| **LOW**        | Rate-limited, 404'd, or no relevant content found              |
| **UNVERIFIED** | Not fetched; carried over from prior research                  |
<!-- prettier-ignore-end -->
---

## Claude Code

**Source URL:** <https://code.claude.com/docs/en/sub-agents>
**HTTP status:** 200 OK (confirmed by Context7)
**Confidence: HIGH**
<!-- prettier-ignore-start -->
| Field                | Finding                                                                                                                                                                     | Quote / Note                                                                                                                  |
|----------------------|-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------|-------------------------------------------------------------------------------------------------------------------------------|
| Project agent path   | `.claude/agents/`                                                                                                                                                           | "Project subagents located in `.claude/agents/` are ideal for team collaboration and should be checked into version control." |
| User-level path      | `~/.claude/agents/`                                                                                                                                                         | Priority 4 in documented priority system                                                                                      |
| File naming          | `{name}.md`                                                                                                                                                                 | Consistent across all examples; file extension not stated explicitly but all examples use `.md`                               |
| Required frontmatter | `name`, `description`                                                                                                                                                       | "Only `name` and `description` are required."                                                                                 |
| Optional frontmatter | `tools`, `disallowedTools`, `model`, `permissionMode`, `maxTurns`, `skills`, `mcpServers`, `hooks`, `memory`, `background`, `effort`, `isolation`, `color`, `initialPrompt` | Comprehensive table in official docs                                                                                          |
| Symlink (agents/)    | **Not explicitly stated**                                                                                                                                                   | Docs confirm symlinks in `.claude/rules/` only; `.claude/agents/` symlink behavior not documented                             |
| Symlink (rules/)     | **Yes, supported**                                                                                                                                                          | Explicit quote + examples in memory docs                                                                                      |
<!-- prettier-ignore-end -->

**Installer decision:** Project `.agents/agents/*.md` → `.claude/agents/` using copy or symlink. Symlink mode is untested for agents specifically — copy is safer default.

---

## GitHub Copilot

**Context7 library IDs:** `/websites/github_en_copilot` (GitHub Docs — Copilot, indexed); `/github/awesome-copilot` (community [github/awesome-copilot](https://github.com/github/awesome-copilot), supplementary only)

**Source URLs (official):**

- [VS Code — Custom agents](https://code.visualstudio.com/docs/copilot/customization/custom-agents) — 200 OK
- [GitHub Docs — Copilot CLI command reference](https://docs.github.com/en/copilot/reference/copilot-cli-reference/cli-command-reference) — 200 OK (canonical path; older `.../reference/cli-command-reference` redirects here)
- Legacy bookmark (do not use as primary): `https://docs.github.com/en/copilot/customization/custom-agents-for-github-copilot` — **404 NOT FOUND**

**Source URLs (community, non-authoritative):**

- [github/awesome-copilot](https://github.com/github/awesome-copilot) — templates and examples; does **not** replace VS Code or GitHub Docs for requirements

**Confidence: HIGH** (vendor: VS Code + GitHub Docs above; awesome-copilot is supplementary)

<!-- prettier-ignore-start -->
| Field                | Finding                                                                                                                                        | Quote / Note                                                                                                             |
|----------------------|------------------------------------------------------------------------------------------------------------------------------------------------|--------------------------------------------------------------------------------------------------------------------------|
| Project agent path   | `.github/agents/`                                                                                                                              | Confirmed from VS Code docs and GitHub CLI reference                                                                     |
| Claude-compat path   | `.claude/agents/`                                                                                                                              | Also scanned per GitHub docs                                                                                             |
| User-level path      | `~/.copilot/agents/`; CLI also documents `~/.claude/agents/` for user-scoped discovery in some flows                                           | VS Code user row emphasizes `~/.copilot/agents/`; GitHub CLI reference lists both — cite the doc you rely on per surface |
| File naming          | **`.agent.md`** (primary)                                                                                                                      | "Custom agent files are written in Markdown and must use the `.agent.md` extension." — VS Code docs                      |
| File naming (alt)    | `.md` also supported                                                                                                                           | "Supported file extensions for custom agent definitions are `.agent.md` or `.md`." — GitHub docs                         |
| Required frontmatter | `description`                                                                                                                                  | "Only `description` is truly required; all others optional with sensible defaults."                                      |
| Optional frontmatter | `name`, `tools`, `model`, `infer`, `mcp-servers`, `argument-hint`, `agents`, `user-invocable`, `disable-model-invocation`, `handoffs`, `hooks` | Full table in VS Code docs                                                                                               |
| `name` default       | Filename (without extension) if omitted                                                                                                        | Explicit in docs                                                                                                         |
| Symlink              | **Not documented**                                                                                                                             | No mention in either source                                                                                              |
<!-- prettier-ignore-end -->

**Installer decision:** Project `.agents/agents/*.md` → `.github/agents/{name}.agent.md` using per-file copy with rename. Directory-level symlink cannot be used (filename transform required). Symlink mode falls back to copy for Copilot agents.

---

## Cursor

**Context7 library ID:** `/websites/cursor`  
**Primary sources (indexed in Context7):** [Custom subagents](https://cursor.com/docs/subagents), [Agent frontmatter (plugins reference)](https://cursor.com/docs/reference/plugins)  
**Direct HTTP note:** Automated requests to `cursor.com` sometimes return **429** (e.g. bot mitigation). Content below is from the **Context7** corpus for `/websites/cursor`, which mirrors official docs.

**Confidence: HIGH** (vendor docs via Context7)

<!-- prettier-ignore-start -->
| Field                | Finding                                                    | Quote / Note                                                                                                                                                                                                                                                                                                                          |
|----------------------|------------------------------------------------------------|---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Format               | Markdown with **YAML frontmatter** + body                  | [Subagents](https://cursor.com/docs/subagents): custom subagents are markdown files with frontmatter                                                                                                                                                                                                                                  |
| Project storage      | **`.cursor/agents/`** (this kit / installer path)          | [Plugins reference](https://cursor.com/docs/reference/plugins): agent definitions are stored under an **`agents/`** directory in the project. [Subagents — file locations](https://cursor.com/docs/subagents): within project locations, **`.cursor/`** takes priority over **`.claude/`** or **`.codex/`** when definitions overlap. |
| User vs project      | Both scopes                                                | Subagents can be **project-level** (repo only) or **user-level** (all projects); **project wins** on name conflicts. Within project dirs, **`.cursor/`** takes priority over **`.claude/`** or **`.codex/`** for overlapping definitions ([subagents — file locations](https://cursor.com/docs/subagents)).                           |
| Required frontmatter | `name`, `description`                                      | Subagent examples and agent frontmatter table: `name` (lowercase kebab-case id), `description`                                                                                                                                                                                                                                        |
| Optional / advanced  | `model` (e.g. `inherit`), `readonly`, background execution | Shown in subagent template on [subagents doc](https://cursor.com/docs/subagents)                                                                                                                                                                                                                                                      |
| Symlink              | **Not documented** for `agents/`                           | Same practical default as other tools: prefer **copy** unless you validate locally                                                                                                                                                                                                                                                    |
<!-- prettier-ignore-end -->

**Installer decision:** Project `.agents/agents/*.md` → `.cursor/agents/` remains aligned with documented layout. Keep installer behavior; optional manual spot-check in browser if you need to confirm redirects from legacy URLs.

---

## OpenCode

**Source URLs:**

- <https://opencode.ai/docs/agents/> — 200 OK
- <https://opencode.ai/docs/config/> — 200 OK
  **Confidence: HIGH**
    <!-- prettier-ignore-start -->
    | Field                | Finding                                                                                                             | Quote / Note                                                  |
    | -------------------- | ------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------- |
    | Project agent path   | `.opencode/agents/`                                                                                                 | Confirmed from official docs                                  |
    | Global path          | `~/.config/opencode/agents/`                                                                                        | Confirmed                                                     |
    | File naming          | `{name}.md`                                                                                                         | "The markdown file name becomes the agent name" — exact quote |
    | Required frontmatter | `description`                                                                                                       | Required per docs                                             |
    | Optional frontmatter | `mode` (primary/subagent/all), `model`, `temperature`, `permission` (edit/bash/webfetch), `tools` (write/edit/bash) | From official docs                                            |
    | Symlink              | **Not documented**                                                                                                  | No mention in fetched content                                 |
    | Fallback paths       | `.claude/skills/` and `.agents/skills/` scanned for skills                                                          | Noted in docs as fallback                                     |
    <!-- prettier-ignore-end -->
    **Installer decision:** Project `.agents/agents/*.md` → `.opencode/agents/` using copy or symlink.

---

## Windsurf

**Source URLs:**

- <https://docs.windsurf.com/windsurf/cascade/agents-md> — 200 OK
- <https://docs.windsurf.com/windsurf/cascade/skills> — 200 OK
  **Confidence: HIGH**
    <!-- prettier-ignore-start -->
    | Field                      | Finding                                        | Quote / Note                                                                                                                                         |
    | -------------------------- | ---------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------- |
    | Agent file format          | **AGENTS.md** — plain markdown, no frontmatter | "Simply create a file named `AGENTS.md` or `agents.md` in the desired directory. The file uses plain markdown with no special frontmatter required." |
    | Placement                  | Root (global) or any subdirectory (scoped)     | Root AGENTS.md applies universally; subdirectory AGENTS.md applies to that directory's files only                                                    |
    | Per-agent files            | **Not supported**                              | Windsurf does not use individual per-agent `.md` files; all context lives in AGENTS.md                                                               |
    | Skill path                 | `.windsurf/skills/{skill-name}/SKILL.md`       | Confirmed                                                                                                                                            |
    | Skill required frontmatter | `name`, `description`                          | Explicit in docs                                                                                                                                     |
    | Symlink                    | **Not documented**                             | No mention in fetched content                                                                                                                        |
    <!-- prettier-ignore-end -->
    **Installer decision:** **No agent file projection.** Windsurf's instruction model is AGENTS.md at repo root — already the canonical kit artifact. Individual agent files from `.agents/agents/` cannot be projected in any meaningful way for Windsurf.

---

## Gemini CLI

**Context7 library ID:** `/websites/geminicli` (Gemini CLI docs corpus)  
**Primary sources (from Context7):** [Subagents](https://geminicli.com/docs/core/subagents.md), [Remote subagents](https://geminicli.com/docs/core/remote-agents)  
**Confidence: HIGH** (paths and format stated explicitly in indexed docs)

Custom **subagents** are **Markdown files (`.md`) with YAML frontmatter**. Project-level agents live under **`.gemini/agents/*.md`** (team sharing); user-level agents under **`~/.gemini/agents/*.md`**. Remote/experimental subagents use the same file shape and placement pattern per the remote-agents doc.

**Enablement:** Custom subagents require **`experimental.enableAgents`: `true`** in **`settings.json`** (workspace **`.gemini/settings.json`** or user **`~/.gemini/settings.json`**) before they are used ([subagents doc](https://geminicli.com/docs/core/subagents.md)).

**Example frontmatter (illustrative):** `name`, `description`, `kind` (e.g. `local`), optional `tools`, `model`, `temperature`, `max_turns`, plus body instructions below the frontmatter.

**Relation to prior RESEARCH.md:** Older “no naming convention” notes referred to gaps in **Google Cloud / ai.google.dev** landing pages, not **Gemini CLI’s** first-party **`geminicli.com`** documentation, which **does** define `.gemini/agents/*.md`.

**Installer decision:** **Project** `.agents/agents/*.md` → **`.gemini/agents/{name}.md`** via copy or symlink **is plausible** (same broad pattern: Markdown + YAML frontmatter). **Caveats:** (1) turn on **`experimental.enableAgents`** in `.gemini/settings.json` where the installer or docs prescribe it; (2) align frontmatter keys with Gemini CLI’s expected fields where they differ from this kit’s agent templates; (3) symlink support for `.gemini/agents/` is **not** called out in the snippets reviewed—**copy** remains the safer default unless you validate symlinks locally.

**Note (Google stack):** Evidence-backed **subagent file conventions** for terminal **Gemini CLI** come from [geminicli.com](https://geminicli.com/docs/core/subagents.md) and Context7 `/websites/geminicli`. That is **not** automatic proof that other Google IDE surfaces (e.g. **Antigravity**) use the same paths or formats.

---

## Antigravity (Google)

**Confidence: LOW** — **no conclusive, quotable vendor documentation** has been found in this research pass for **Antigravity-specific** subagent definitions (paths, extensions, frontmatter) comparable to other sections.

What we **can** say safely:

- This **kit** already uses **`.agents/`** at the repository root for canonical content; that is a **project convention**, not a verified Antigravity runtime contract.
- **Gemini CLI** (above) documents **`.gemini/agents/*.md`** and related settings; treat **Antigravity** as **unproven** for the same layout unless official Antigravity docs or in-product help state it explicitly.

**Action needed:** When Google publishes clear Antigravity agent/subagent file specs, add URLs and upgrade confidence.

**Installer decision:** **Skip dedicated Antigravity projection** until sourced. Do not infer Antigravity behavior from Gemini CLI alone. Revisit when documentation exists.

---

## Codex (OpenAI)

**Primary source:** <https://developers.openai.com/codex/subagents>  
**In-repo notes (curated from official Codex docs):** [`docs/codex/SUBAGENTS.md`](codex/SUBAGENTS.md), [`docs/codex/AGENTS.md`](codex/AGENTS.md)  
**HTTP status:** 200 OK (subagents page; spot-check in browser if automations return 403)  
**Confidence: HIGH**

Codex uses **two different mechanisms**; do not conflate them in installer design:

<!-- prettier-ignore-start -->
| Mechanism                | Role                                                                               | Format / location                                                                                                             |
|--------------------------|------------------------------------------------------------------------------------|-------------------------------------------------------------------------------------------------------------------------------|
| **Custom subagents**     | Spawnable agents with their own instructions and optional model/sandbox/MCP/skills | **Standalone `.toml` files** — `~/.codex/agents/` (personal) or **`.codex/agents/`** (project). One file per agent.           |
| **Project instructions** | Default guidance for every run (scoped merge root → CWD)                           | **`AGENTS.md`** / `AGENTS.override.md` in `~/.codex/` and in repo directories (see [`docs/codex/AGENTS.md`](codex/AGENTS.md)) |
<!-- prettier-ignore-end -->

### Custom agent (TOML) — required fields

<!-- prettier-ignore-start -->
| Field                    | Required |
|--------------------------|----------|
| `name`                   | Yes      |
| `description`            | Yes      |
| `developer_instructions` | Yes      |
<!-- prettier-ignore-end -->

Optional keys include `nickname_candidates`, `model`, `model_reasoning_effort`, `sandbox_mode`, `mcp_servers`, `skills.config`, and other supported `config.toml`-style keys. Global caps for subagent workflows live under **`[agents]`** in `.codex/config.toml` (e.g. `max_threads`, `max_depth`); see subagents doc.

**Naming:** The agent’s identity is the `name` field; matching the **filename** to that name is the usual convention, not a separate extension rule like `.agent.md`.

**Relation to this kit:** Kit persona files are **Markdown** (e.g. under `.agents/agents/`). Codex **custom subagents** are **TOML**, not drop-in copies of those `.md` files. **`AGENTS.md`** at the repo root is already the right shape for Codex _instructions_, but that is not the same as projecting per-tool persona files into `.codex/agents/*.toml`.

**Installer decision:** **Do not project** kit `.agents/agents/*.md` into `.codex/agents/` as-is. Treat Codex subagents as **TOML-first** (manual authoring or a future converter). Optionally document that teams can maintain parallel `.toml` definitions or rely on root **`AGENTS.md`** + global `~/.codex/AGENTS.md` for shared guidance.

---

## Summary table

<!-- prettier-ignore-start -->

| Tool           | Project agent path                                                   | File naming                    | Required fields                                                                       | Confidence                         | Project agents?                                                    |
| -------------- | -------------------------------------------------------------------- | ------------------------------ | ------------------------------------------------------------------------------------- | ---------------------------------- | ------------------------------------------------------------------ |
| Claude Code    | `.claude/agents/`                                                    | `{name}.md`                    | Frontmatter: `name`, `description`                                                    | HIGH                               | **Yes**                                                            |
| GitHub Copilot | `.github/agents/`                                                    | `{name}.agent.md`              | Frontmatter: `description`                                                            | HIGH                               | **Yes — with rename**                                              |
| Cursor         | `.cursor/agents/`                                                    | `{name}.md`                    | Frontmatter: `name`, `description`                                                    | HIGH (Context7 `/websites/cursor`) | **Yes**                                                            |
| OpenCode       | `.opencode/agents/`                                                  | `{name}.md`                    | Frontmatter: `description`                                                            | HIGH                               | **Yes**                                                            |
| Windsurf       | n/a (AGENTS.md model)                                                | AGENTS.md                      | none                                                                                  | HIGH                               | **No**                                                             |
| Gemini CLI     | `.gemini/agents/` (project); `~/.gemini/agents/` (user)              | `{name}.md` + YAML frontmatter | Frontmatter: at least `name`, `description` (see docs for `kind`, tools, model, etc.) | HIGH                               | **Yes — enable `experimental.enableAgents`; validate frontmatter** |
| Antigravity    | **Not established** (kit uses `.agents/`; not vendor-proven for IDE) | n/a                            | n/a                                                                                   | LOW                                | **Skip — no sourced subagent format**                              |
| Codex          | `.codex/agents/` (project); `~/.codex/agents/` (user)                | `{name}.toml` (convention)     | TOML: `name`, `description`, `developer_instructions`                                 | HIGH                               | **No — `.md` kit agents ≠ TOML subagents**                         |

## <!-- prettier-ignore-end -->

## URLs that returned 404

- <https://docs.github.com/en/copilot/customization/custom-agents-for-github-copilot> → **404**

## URLs that were rate-limited

- <https://cursor.com/docs/agent/subagents> → **429** (legacy path; current doc is [cursor.com/docs/subagents](https://cursor.com/docs/subagents))
- <https://docs.cursor.com/agent/subagents> → **429** (may redirect; use `/docs/subagents` + Context7 if automated fetch fails)

## Items still needing verification

1. **Cursor** — subagent format and paths **confirmed via Context7** `/websites/cursor`; optional: open [cursor.com/docs/subagents](https://cursor.com/docs/subagents) in a browser if raw `curl` still returns 429
2. **Gemini CLI** — paths/format confirmed via Context7 `/websites/geminicli` + [geminicli.com subagents](https://geminicli.com/docs/core/subagents.md); re-verify if vendor docs move
3. **Antigravity** — still **no conclusive** public spec for IDE subagents; do not treat kit `.agents/` as vendor contract until documented
4. **Codex** — subagent paths and TOML schema confirmed via developers.openai.com + [`docs/codex/SUBAGENTS.md`](codex/SUBAGENTS.md); re-verify if vendor pages change
5. **Symlink behavior** — none of the tools explicitly document symlink support for agent directories; copy is the safer default for all

---

_This document is the source of truth for installer projection decisions. Update the "Fetched" date and re-verify when vendor docs may have changed._
