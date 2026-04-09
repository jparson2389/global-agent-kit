# **Master Matrix: IDE × Agent Configuration Standards**

<!-- prettier-ignore-start -->
| IDE                  | Agent             | Compatibility | Evidence Class       | User-level Path (Win/Mac/Lin)            | Project-level Path | Agent File Naming | Plan File Naming      | Skill File Naming | Symlink Status      |
|:---------------------|:------------------|:--------------|:---------------------|:-----------------------------------------|:-------------------|:------------------|:----------------------|:------------------|:--------------------|
| **VS Code**          | **Codex**         | Supported     | Official Docs        | %USERPROFILE%\\.codex\\ / \~/.codex/     | .codex/            | none documented   | PLAN.md 1             | SKILL.md          | Supported           |
| **VS Code**          | **Copilot**       | Supported     | Official Docs        | %USERPROFILE%\\.copilot\\ / \~/.copilot/ | .github/           | \*.agent.md 2     | \*.instructions.md 4  | SKILL.md          | Partially Supported |
| **VS Code**          | **Claude**        | Supported     | Official Docs        | %USERPROFILE%\\.claude\\ / \~/.claude/   | .claude/           | \*.md             | \*.md                 | SKILL.md          | Supported           |
| **VS Code**          | **Gemini**        | Supported     | Official Docs        | none documented / \~/.gemini/            | .gemini/           | none documented   | \*.md                 | none documented   | Unclear             |
| **VS Code**          | **Cursor**        | Unsupported   | Inference            | not applicable                           | not applicable     | not applicable    | not applicable        | not applicable    | not applicable      |
| **VS Code Insiders** | **Codex**         | Supported     | Official Docs        | Same as Stable                           | .codex/            | none documented   | PLAN.md               | SKILL.md          | Supported           |
| **VS Code Insiders** | **Copilot**       | Supported     | Release Notes        | %APPDATA%\\Code \- Insiders\\User\\      | .github/           | \*.agent.md       | \*.instructions.md    | SKILL.md          | Partially Supported |
| **VS Code Insiders** | **Claude**        | Supported     | Inference            | Same as Stable                           | .claude/           | \*.md             | \*.md                 | SKILL.md          | Supported           |
| **VS Code Insiders** | **Gemini**        | Supported     | Official Docs        | none documented / \~/.gemini/            | .gemini/           | none documented   | \*.md                 | none documented   | Unclear             |
| **VS Code Insiders** | **Cursor**        | Unsupported   | Inference            | not applicable                           | not applicable     | not applicable    | not applicable        | not applicable    | not applicable      |
| **OpenCode**         | **Codex**         | Supported     | Official Docs        | none documented / \~/.config/opencode/   | .opencode/         | \*.md 5           | PLAN.md               | SKILL.md          | Supported           |
| **OpenCode**         | **Copilot**       | Supported     | Official Docs        | none documented / \~/.config/opencode/   | .opencode/         | \*.md 5           | none documented       | SKILL.md          | Supported           |
| **OpenCode**         | **Claude**        | Supported     | Official Docs        | none documented / \~/.config/opencode/   | .opencode/         | \*.md 5           | none documented       | SKILL.md          | Supported           |
| **OpenCode**         | **Gemini**        | Supported     | Official Docs        | none documented / \~/.config/opencode/   | .opencode/         | \*.md 5           | none documented       | SKILL.md          | Supported           |
| **OpenCode**         | **Cursor**        | Unsupported   | No reliable evidence | not applicable                           | not applicable     | not applicable    | not applicable        | not applicable    | not applicable      |
| **Cursor**           | **Codex**         | Supported     | Official Docs        | %USERPROFILE%\\.cursor\\ / \~/.cursor/   | .cursor/           | none documented   | none documented       | SKILL.md          | Partially Supported |
| **Cursor**           | **Copilot**       | Supported     | Inference            | %USERPROFILE%\\.cursor\\ / \~/.cursor/   | .cursor/           | none documented   | none documented       | SKILL.md          | Partially Supported |
| **Cursor**           | **Claude**        | Supported     | Official Docs        | %USERPROFILE%\\.cursor\\ / \~/.cursor/   | .cursor/           | none documented   | none documented       | SKILL.md          | Partially Supported |
| **Cursor**           | **Gemini**        | Supported     | Official Docs        | %USERPROFILE%\\.cursor\\ / \~/.cursor/   | .cursor/           | none documented   | none documented       | SKILL.md          | Partially Supported |
| **Cursor**           | **Cursor agents** | Supported     | User Example         | %USERPROFILE%\\.cursor\\ / \~/.cursor/   | .cursor/           | \*.md 6           | \*.plan.md \[User\]   | SKILL.md 7        | Partially Supported |
| **Antigravity**      | **Codex**         | Supported     | Official Docs        | %USERPROFILE%\\.gemini\\ / \~/.gemini/   | .agents/           | none documented   | none documented       | SKILL.md          | Unclear             |
| **Antigravity**      | **Copilot**       | Supported     | Inference            | none documented                          | .agents/           | none documented   | none documented       | SKILL.md          | Unclear             |
| **Antigravity**      | **Claude**        | Supported     | Official Docs        | %USERPROFILE%\\.gemini\\ / \~/.gemini/   | .agents/           | none documented   | none documented       | SKILL.md          | Unclear             |
| **Antigravity**      | **Gemini**        | Supported     | Official Docs        | %USERPROFILE%\\.gemini\\ / \~/.gemini/   | .agents/           | none documented   | Implementation Plan 8 | SKILL.md          | Unclear             |
| **Antigravity**      | **Cursor**        | Unsupported   | No reliable evidence | not applicable                           | not applicable     | not applicable    | not applicable        | not applicable    | not applicable      |
| **GitHub**           | **Codex**         | Supported     | Inference            | none documented / \~/.copilot/           | .github/           | none documented   | none documented       | SKILL.md          | Supported           |
| **GitHub**           | **Copilot**       | Supported     | Official Docs        | none documented / \~/.copilot/           | .github/           | \*.agent.md 2     | \*.instructions.md 4  | SKILL.md          | Supported           |
| **GitHub**           | **Claude**        | Supported     | Official Docs        | none documented / \~/.copilot/           | .github/           | \*.agent.md 2     | none documented       | SKILL.md          | Supported           |
| **GitHub**           | **Gemini**        | Supported     | Inference            | none documented / \~/.copilot/           | .github/           | none documented   | none documented       | SKILL.md          | Supported           |
| **GitHub**           | **Cursor**        | Unsupported   | No reliable evidence | not applicable                           | not applicable     | not applicable    | not applicable        | not applicable    | not applicable      |
| **Zed**              | **Codex**         | Supported     | Official Docs        | none documented / \~/.config/zed/        | .zed/              | settings.json     | PLAN.md 9             | none documented   | Unclear             |
| **Zed**              | **Copilot**       | Supported     | Official Docs        | none documented / \~/.config/zed/        | .zed/              | settings.json     | PLAN.md 9             | none documented   | Unclear             |
| **Zed**              | **Claude**        | Supported     | Official Docs        | none documented / \~/.config/zed/        | .zed/              | settings.json     | PLAN.md 9             | none documented   | Unclear             |
| **Zed**              | **Gemini**        | Supported     | Official Docs        | none documented / \~/.config/zed/        | .zed/              | settings.json     | PLAN.md 9             | none documented   | Unclear             |
| **Zed**              | **Cursor**        | Unsupported   | Community Report     | not applicable                           | not applicable     | not applicable    | not applicable        | not applicable    | not applicable      |
| **Windsurf**         | **Codex**         | Supported     | Official Docs        | none documented / \~/.codeium/           | .windsurf/         | none documented   | none documented       | SKILL.md          | Supported           |
| **Windsurf**         | **Copilot**       | Supported     | Inference            | none documented / \~/.codeium/           | .windsurf/         | none documented   | none documented       | SKILL.md          | Supported           |
| **Windsurf**         | **Claude**        | Supported     | Official Docs        | none documented / \~/.codeium/           | .windsurf/         | none documented   | none documented       | SKILL.md          | Supported           |
| **Windsurf**         | **Gemini**        | Supported     | Official Docs        | none documented / \~/.codeium/           | .windsurf/         | none documented   | none documented       | SKILL.md          | Supported           |
| **Windsurf**         | **Cursor**        | Unsupported   | Community Report     | not applicable                           | not applicable     | not applicable    | not applicable        | not applicable    | not applicable      |
<!-- prettier-ignore-end -->

---

## 1. VS Code

### Agent:Codex\*\*

- **Compatibility status**: Supported (multi-surface agent).10
- **User-level folder/path**: Windows: %USERPROFILE%\\.codex\\; macOS/Linux: \~/.codex/.10
- **Project-level folder/path**: .codex/ at root.10
- **Expected manifest/config files**: config.toml, AGENTS.md.10
- **Agent file naming convention**: none documented.
- **Plan file naming convention**: PLAN.md.1
- **Skill file naming convention**: .agents/skills/{skill-name}/SKILL.md .
- **Expected YAML frontmatter**: For skills: name, description .
- **Symlink compatibility**: Supported .
- **Notes / caveats**: Windows SQLite databases (state_5.sqlite) can cause app restart loops if they exceed 500MB .
- **Confidence level**: High.

### Agent:Copilot\*\*

- **Compatibility status**: Supported (Native Extension).11
- **User-level folder/path**: Windows: %USERPROFILE%\\.copilot\\; macOS/Linux: \~/.copilot/ .
- **Project-level folder/path**: .github/.3
- **Expected manifest/config files**: .github/copilot-instructions.md, config.json .
- **Agent file naming convention**: .github/agents/{name}.agent.md.2
- **Plan file naming convention**: \*.instructions.md 4 or plan-template.md .
- **Skill file naming convention**: .github/skills/{skill-name}/SKILL.md .
- **Expected YAML frontmatter**: For agents: name, description, prompt, tools, mcp-servers .
- **Symlink compatibility**: Partially supported; broken on Windows unless Developer Mode is enabled .
- **Notes / caveats**: Agent profiles migrate from legacy .chatmode.md to .agent.md.12
- **Confidence level**: High.

### Agent:Claude\*\*

- **Compatibility status**: Supported (Claude Code CLI / Extensions) .
- **User-level folder/path**: Windows: %USERPROFILE%\\.claude\\; macOS/Linux: \~/.claude/ .
- **Project-level folder/path**: .claude/ or root (for CLAUDE.md) .
- **Expected manifest/config files**: settings.json, CLAUDE.md, CLAUDE.local.md .
- **Agent file naming convention**: .claude/agents/{name}.md .
- **Plan file naming convention**: Plain \*.md files .
- **Skill file naming convention**: .claude/skills/{skill-name}/SKILL.md .
- **Expected YAML frontmatter**: For skills: name, description, disable-model-invocation, user-invocable, allowed-tools .
- **Symlink compatibility**: Supported .
- **Notes / caveats**: CLAUDE.md from \--add-dir directories are not loaded by default without environment variables .
- **Confidence level**: High.

### Agent:Gemini\*\*

- **Compatibility status**: Supported (Gemini Code Assist).
- **User-level folder/path**: Windows: none documented; macOS/Linux: \~/.gemini/ .
- **Project-level folder/path**: .gemini/ .
- **Expected manifest/config files**: settings.json (user), config.yaml (project), GEMINI.md .
- **Agent file naming convention**: none documented.
- **Plan file naming convention**: Plain \*.md files .
- **Skill file naming convention**: none documented.
- **Expected YAML frontmatter**: none documented.
- **Symlink compatibility**: Unclear.
- **Notes / caveats**: Uses .geminiignore for custom context exclusions .
- **Confidence level**: High.

### Agent:Cursor agents\*\*

- **Compatibility status**: Unsupported.
- **Evidence Class**: Inference.
- **Notes / caveats**: Feature set is unique to Cursor's VS Code fork; no documented compatibility with standard VS Code.
- **Confidence level**: High.

---

## 2. VS Code Insiders

### Agent: Codex

- **Compatibility status**: Supported .
- **User-level folder/path**: Same as Stable .
- **Project-level folder/path**: Same as Stable.
- **Expected manifest/config files**: Same as Stable.
- **Agent file naming convention**: Same as Stable.
- **Plan file naming convention**: Same as Stable.
- **Skill file naming convention**: Same as Stable.
- **Expected YAML frontmatter**: Same as Stable.
- **Symlink compatibility**: Same as Stable.
- **Notes / caveats**: none documented.
- **Confidence level**: High.

### Agent: Copilot

- **Compatibility status**: Supported (Early access to Agent Mode) .
- **User-level folder/path**: Windows: %APPDATA%\\Code \- Insiders\\User\\; macOS/Linux: Same as Stable .
- **Project-level folder/path**: Same as Stable.
- **Expected manifest/config files**: Same as Stable.
- **Agent file naming convention**: Same as Stable.
- **Plan file naming convention**: Same as Stable.
- **Skill file naming convention**: Same as Stable.
- **Expected YAML frontmatter**: Same as Stable.
- **Symlink compatibility**: Same as Stable.
- **Notes / caveats**: Version 1.110 (Feb 2026\) introduced granular agent controls to Insiders.13
- **Confidence level**: High.

### Agent: Claude

- **Compatibility status**: Supported.
- **Evidence Class**: Inference.
- **Notes / caveats**: Extension-based logic mirrors Stable.
- **Confidence level**: High.

### Agent: Gemini

- **Compatibility status**: Supported.
- **Evidence Class**: Official Docs.
- **User-level folder/path**: Same as Stable.
- **Project-level folder/path**: Same as Stable.
- **Expected manifest/config files**: Same as Stable.
- **Agent file naming convention**: Same as Stable.
- **Plan file naming convention**: Same as Stable.
- **Skill file naming convention**: Same as Stable.
- **Expected YAML frontmatter**: Same as Stable.
- **Symlink compatibility**: Same as Stable.
- **Confidence level**: High.

### Agent: Cursor agents

- **Compatibility status**: Unsupported.
- **Evidence Class**: Inference.
- **Notes / caveats**: Incompatible with VS Code base.
- **Confidence level**: High.

---

## 3. OpenCode

### Agent: Codex

- **Compatibility status**: Supported.
- **User-level folder/path**: Windows: none documented; macOS/Linux: \~/.config/opencode/ .
- **Project-level folder/path**: .opencode/ .
- **Expected manifest/config files**: opencode.json, AGENTS.md .
- **Agent file naming convention**: \*.md in agents/ folder.5
- **Plan file naming convention**: PLAN.md (Built-in mode artifact) .
- **Skill file naming convention**: .opencode/skills/{skill-name}/SKILL.md.
- **Expected YAML frontmatter**: For agents: description, mode, model, temperature, steps, permission.15
- **Symlink compatibility**: Supported.16
- **Notes / caveats**: Supports fallback to .claude/skills/ and .agents/skills/.
- **Confidence level**: High.

### Agent: Copilot

- **Compatibility status**: Supported.18
- **Evidence Class**: Official Docs.
- **Agent file naming convention**: .opencode/agents/\*.md.5
- **Skill file naming convention**: .opencode/skills/\*/SKILL.md.
- **Symlink compatibility**: Supported.17
- **Confidence level**: High.

### Agent: Claude

- **Compatibility status**: Supported.
- **Evidence Class**: Official Docs.
- **Project-level folder/path**: .opencode/ (scans .claude/ as fallback).
- **Agent file naming convention**: \*.md.5
- **Skill file naming convention**: SKILL.md.
- **Symlink compatibility**: Supported.17
- **Confidence level**: High.

### Agent: Gemini

- **Compatibility status**: Supported.
- **Evidence Class**: Official Docs.
- **Project-level folder/path**: .opencode/ (scans .agents/ as fallback).
- **Agent file naming convention**: \*.md.5
- **Skill file naming convention**: SKILL.md.
- **Symlink compatibility**: Supported.17
- **Confidence level**: High.

### Agent: Cursor agents

- **Compatibility status**: Unsupported.
- **Evidence Class**: No reliable evidence.
- **Confidence level**: High.

---

## 4. Cursor

### Agent: Codex

- **Compatibility status**: Supported (Legacy compatibility) .
- **User-level folder/path**: Windows: %USERPROFILE%\\.cursor\\; macOS/Linux: \~/.cursor/.19
- **Project-level folder/path**: .cursor/ (scans .codex/ for skills) .
- **Expected manifest/config files**: .cursorrules, AGENTS.md.
- **Agent file naming convention**: none documented.
- **Plan file naming convention**: none documented.
- **Skill file naming convention**: .cursor/skills/{name}/SKILL.md.7
- **Expected YAML frontmatter**: For skills: name, description .
- **Symlink compatibility**: Partially supported; known issues with skills not being discovered after restart.21
- **Notes / caveats**: Scans \~/.codex/skills/ for user-level legacy skills.7
- **Confidence level**: High.

### Agent: Copilot

- **Compatibility status**: Supported.
- **Evidence Class**: Inference.
- **Notes / caveats**: Cursor is a VS Code fork; supports standard VS Code extension integrations.
- **Confidence level**: High.

### Agent: Claude

- **Compatibility status**: Supported (Legacy compatibility) .
- **Evidence Class**: Official Docs.
- **Project-level folder/path**: .cursor/ (scans .claude/ for skills) .
- **Skill file naming convention**: SKILL.md .
- **Symlink compatibility**: Partially supported.21
- **Confidence level**: High.

### Agent: Gemini

- **Compatibility status**: Supported.
- **Evidence Class**: Official Docs.
- **Notes / caveats**: Uses the standard Cursor rules and skill system for context.
- **Confidence level**: High.

### Agent: Cursor agents

- **Compatibility status**: Supported (Subagents feature).6
- **Evidence Class**: User Example / Official Docs.
- **Project-level folder/path**: .cursor/agents/.6
- **Agent file naming convention**: \*.md 6 or \*.mdc (rules).24
- **Plan file naming convention**: .cursor/plans/{name}.plan.md \[User Example\].
- **Skill file naming convention**: SKILL.md .
- **Expected YAML frontmatter**: For agents: name, description, model.6 For rules (.mdc): description, globs, alwaysApply.24
- **Symlink compatibility**: Partially supported; reported context duplication bugs in monorepos.25
- **Notes / caveats**: Subagents are a "Nightly" channel feature.27
- **Confidence level**: High.

---

## 5. Antigravity (Google)

### Agent: Codex

- **Compatibility status**: Supported.28
- **Evidence Class**: Official Docs.
- **Skill file naming convention**: .agents/skills/\*/SKILL.md .
- **Confidence level**: High.

### Agent: Copilot

- **Compatibility status**: Supported.
- **Evidence Class**: Inference.
- **Notes / caveats**: Antigravity is a VS Code fork; inherits core extension support.
- **Confidence level**: High.

### Agent: Claude

- **Compatibility status**: Supported (Claude Sonnet 4.5 support).28
- **Evidence Class**: Official Docs.
- **User-level folder/path**: Windows: %USERPROFILE%\\.gemini\\antigravity\\; macOS/Linux: \~/.gemini/antigravity/ .
- **Project-level folder/path**: .agents/ .
- **Confidence level**: High.

### Agent: Gemini

- **Compatibility status**: Supported (Native primary agent) .
- **Evidence Class**: Official Docs.
- **User-level folder/path**: Windows: %USERPROFILE%\\.gemini\\antigravity\\; macOS/Linux: \~/.gemini/antigravity/ .
- **Project-level folder/path**: .agents/ .
- **Expected manifest/config files**: GEMINI.md (Global), .agents/rules/\*.md (Workspace) .
- **Agent file naming convention**: none documented.
- **Plan file naming convention**: Implementation Plan (UI artifact name) .
- **Skill file naming convention**: .agents/skills/{name}/SKILL.md .
- **Expected YAML frontmatter**: For skills: name, description .
- **Symlink compatibility**: Unclear.
- **Notes / caveats**: Backward support maintained for singular .agent/ folder .
- **Confidence level**: High.

### Agent Cursor agents

- **Compatibility status**: Unsupported.
- **Evidence Class**: No reliable evidence.
- **Confidence level**: High.

---

## 6. GitHub (CLI / Environment)

### Agent: Codex

- **Compatibility status**: Supported.
- **Evidence Class**: Inference.
- **Notes / caveats**: Contextual data used by GitHub Copilot CLI often mirrors Codex definitions.
- **Confidence level**: Medium.

### Agent: Copilot

- **Compatibility status**: Supported (Copilot CLI) .
- **Evidence Class**: Official Docs.
- **User-level folder/path**: Windows: none documented; macOS/Linux: \~/.copilot/ .
- **Project-level folder/path**: .github/.3
- **Expected manifest/config files**: copilot-instructions.md, AGENTS.md, config.json .
- **Agent file naming convention**: .github/agents/{name}.agent.md.2
- **Plan file naming convention**: \*.instructions.md 4 or plan-template.md .
- **Skill file naming convention**: .github/skills/{name}/SKILL.md .
- **Expected YAML frontmatter**: For agents: name, description, prompt, tools .
- **Symlink compatibility**: Supported on Unix-like systems .
- **Notes / caveats**: CLI supports /fleet command to run multiple agents.31
- **Confidence level**: High.

### Agent: Claude

- **Compatibility status**: Supported (Third-party agent support).3
- **Evidence Class**: Official Docs.
- **Agent file naming convention**: .github/agents/\*.md.3
- **Symlink compatibility**: Supported .
- **Confidence level**: High.

### Agent: Gemini

- **Compatibility status**: Supported.
- **Evidence Class**: Inference.
- **Notes / caveats**: GitHub environment scans for GEMINI.md as context .
- **Confidence level**: Medium.

### Agent: Cursor agents

- **Compatibility status**: Unsupported.
- **Evidence Class**: No reliable evidence.
- **Confidence level**: High.

---

## 7. Zed

### Agent: Codex

- **Compatibility status**: Supported (via ACP) .
- **User-level folder/path**: Windows: none documented; macOS/Linux: \~/.config/zed/ .
- **Project-level folder/path**: .zed/ .
- **Expected manifest/config files**: settings.json, .rules, PLAN.md .
- **Agent file naming convention**: Defined in agent_servers within settings.json .
- **Plan file naming convention**: PLAN.md .
- **Skill file naming convention**: none documented.
- **Expected YAML frontmatter**: none documented for native Zed.
- **Symlink compatibility**: Unclear for rules; supported for venv aliases .
- **Notes / caveats**: Version 0.208 introduced native support for Codex threads .
- **Confidence level**: High.

### Agent: Copilot

- **Compatibility status**: Supported .
- **Evidence Class**: Official Docs.
- **Plan file naming convention**: PLAN.md.9
- **Notes / caveats**: Zed supports Copilot and Codestral explicitly .
- **Confidence level**: High.

### Agent: Claude

- **Compatibility status**: Supported (via Claude Agent ACP) .
- **Evidence Class**: Official Docs.
- **Project-level folder/path**: Scans root .claude/ for instructions .
- **Plan file naming convention**: PLAN.md.9
- **Notes / caveats**: Installs @zed-industries/claude-agent-acp managed adapter .
- **Confidence level**: High.

### Agent: Gemini

- **Compatibility status**: Supported (Gemini CLI ACP) .
- **Evidence Class**: Official Docs.
- **Plan file naming convention**: PLAN.md.9
- **Notes / caveats**: Gemini CLI is the reference implementation for Zed's ACP .
- **Confidence level**: High.

### Agent: Cursor agents

- **Compatibility status**: Unsupported.
- **Evidence Class**: Community Report.
- **Notes / caveats**: Community discussions focus on converting .mdc rule formats for Zed use, rather than native execution.
- **Confidence level**: High.

---

## 8. Windsurf

### Agent: Codex

- **Compatibility status**: Supported.
- **User-level folder/path**: Windows: none documented; macOS/Linux: \~/.codeium/windsurf/ .
- **Project-level folder/path**: .windsurf/ .
- **Expected manifest/config files**: .windsurfrules, AGENTS.md .
- **Agent file naming convention**: none documented.
- **Plan file naming convention**: none documented.
- **Skill file naming convention**: .windsurf/skills/{name}/SKILL.md .
- **Expected YAML frontmatter**: For skills: name, description .
- **Symlink compatibility**: Supported.
- **Notes / caveats**: Automatically scans .agents/skills/ for cross-agent compatibility .
- **Confidence level**: High.

### Agent: Copilot

- **Compatibility status**: Supported.
- **Evidence Class**: Inference.
- **Notes / caveats**: Windsurf provides an "Import from VS Code" flow that brings Copilot extensions/settings .
- **Confidence level**: High.

### Agent: Claude

- **Compatibility status**: Supported .
- **Evidence Class**: Official Docs.
- **Project-level folder/path**: Scans .claude/skills/ if Claude config reading is enabled .
- **Skill file naming convention**: SKILL.md .
- **Confidence level**: High.

### Agent: Gemini

- **Compatibility status**: Supported .
- **Evidence Class**: Official Docs.
- **Project-level folder/path**: Scans .agents/skills/ (shared with Gemini CLI) .
- **Skill file naming convention**: SKILL.md .
- **Confidence level**: High.

### Agent: Cursor agents

- **Compatibility status**: Unsupported.
- **Evidence Class**: Community Report.
- **Notes / caveats**: Users report needing manual conversion tools to adapt Cursor's .mdc rules for Windsurf.
- **Confidence level**: Medium.

---

## Gap Report: Unsupported or Unverified Combinations

### 1. Unsupported Combinations (Confirmed)

- **Cursor Agents in non-Cursor IDEs**: There is no documented native support for the specific .cursor/agents/ subagent folder structure in VS Code, OpenCode, or Windsurf. These remain ecosystem-locked features.
- **Standard VS Code Extensions in Windsurf**: While mostly compatible, extensions with deep VS Code API dependencies are explicitly flagged as incompatible .

### 2. Unverified Evidence / Gaps

- **Gemini User-level Paths on Windows**: While macOS/Linux use \~/.gemini/, there is no official confirmation if Windows uses %APPDATA%\\Gemini\\ or %USERPROFILE%\\.gemini\\ for Gemini Code Assist.
- **Antigravity Symlink Resolution**: Official documentation is silent on whether Antigravity follows symlinks for Rules or Workflows.
- **Agent File Extensions for Gemini/Codex**: Neither tool documents a specific extension like .agent.md for custom user agents at the repository level; they appear to rely strictly on primary instruction files (GEMINI.md, AGENTS.md).

### **3\. Community vs. Official Discrepancies**

- **Cursor Plan Naming**: The .plan.md convention for plans in Cursor comes from **User-provided examples** and community threads; official documentation focuses on .cursor/agents/ and .cursor/rules/ without naming a specific "Plan" folder convention.
- **Zed Symlink Support**: Official documentation only confirms symlinks for virtual environments ; symlink support for .rules files remains unverified by official sources.

#### **Works cited**

1. Configure GitHub Copilot CLI, accessed April 6, 2026, [https://docs.github.com/en/copilot/how-tos/copilot-cli/set-up-copilot-cli/configure-copilot-cli](https://docs.github.com/en/copilot/how-tos/copilot-cli/set-up-copilot-cli/configure-copilot-cli)
2. Cascade Skills \- Windsurf Docs, accessed April 6, 2026, [https://docs.windsurf.com/windsurf/cascade/skills](https://docs.windsurf.com/windsurf/cascade/skills)
3. Extend Claude with skills \- Claude Code Docs, accessed April 6, 2026, [https://code.claude.com/docs/en/skills](https://code.claude.com/docs/en/skills)
4. cursor-agents-md | Skills Marketplace \- LobeHub, accessed April 6, 2026, [https://lobehub.com/bg/skills/trotsky1997-my-claude-agent-skills-cursor-agents-md](https://lobehub.com/bg/skills/trotsky1997-my-claude-agent-skills-cursor-agents-md)
5. Google Antigravity Documentation, accessed April 6, 2026, [https://antigravity.google/docs/home](https://antigravity.google/docs/home)
6. Rules \- Cline Documentation, accessed April 6, 2026, [https://docs.cline.bot/customization/cline-rules](https://docs.cline.bot/customization/cline-rules)
7. Rules / Workflows \- Google Antigravity Documentation, accessed April 6, 2026, [https://antigravity.google/docs/rules-workflows](https://antigravity.google/docs/rules-workflows)
8. Best practices for GitHub Copilot CLI, accessed April 6, 2026, [https://docs.github.com/copilot/how-tos/copilot-cli/cli-best-practices](https://docs.github.com/copilot/how-tos/copilot-cli/cli-best-practices)
9. Adding custom instructions for GitHub Copilot CLI, accessed April 6, 2026, [https://docs.github.com/en/copilot/how-tos/copilot-cli/customize-copilot/add-custom-instructions](https://docs.github.com/en/copilot/how-tos/copilot-cli/customize-copilot/add-custom-instructions)
10. AGENTS.md \- Windsurf Docs, accessed April 6, 2026, [https://docs.windsurf.com/windsurf/cascade/agents-md](https://docs.windsurf.com/windsurf/cascade/agents-md)
11. How to write a great agents.md: Lessons from over 2,500 repositories \- The GitHub Blog, accessed April 6, 2026, [https://github.blog/ai-and-ml/github-copilot/how-to-write-a-great-agents-md-lessons-from-over-2500-repositories/](https://github.blog/ai-and-ml/github-copilot/how-to-write-a-great-agents-md-lessons-from-over-2500-repositories/)
12. GitHub Copilot CLI configuration directory, accessed April 6, 2026, [https://docs.github.com/en/copilot/reference/copilot-cli-reference/cli-config-dir-reference](https://docs.github.com/en/copilot/reference/copilot-cli-reference/cli-config-dir-reference)
13. Custom agents in VS Code, accessed April 6, 2026, [https://code.visualstudio.com/docs/copilot/customization/custom-agents](https://code.visualstudio.com/docs/copilot/customization/custom-agents)
14. Claude Code Frontmatter Schemas \- Agent Skills \- MCP Market, accessed April 6, 2026, [https://mcpmarket.com/tools/skills/claude-code-frontmatter-schemas](https://mcpmarket.com/tools/skills/claude-code-frontmatter-schemas)
15. Cursor no longer can follow symlinks to rules .mdc files \- Bug Reports, accessed April 6, 2026, [https://forum.cursor.com/t/cursor-no-longer-can-follow-symlinks-to-rules-mdc-files/146010](https://forum.cursor.com/t/cursor-no-longer-can-follow-symlinks-to-rules-mdc-files/146010)
16. Agent Skills \- Claude API Docs, accessed April 6, 2026, [https://platform.claude.com/docs/en/agents-and-tools/agent-skills/overview](https://platform.claude.com/docs/en/agents-and-tools/agent-skills/overview)
17. How to Set Up and Use Google Antigravity \- Codecademy, accessed April 6, 2026, [https://www.codecademy.com/article/how-to-set-up-and-use-google-antigravity](https://www.codecademy.com/article/how-to-set-up-and-use-google-antigravity)
18. Windsurf IDE Guide: Cascade Agent, Setup & Deployment | DeployHQ, accessed April 6, 2026, [https://www.deployhq.com/guides/windsurf](https://www.deployhq.com/guides/windsurf)
19. Agent Skills | Cursor Docs, accessed April 6, 2026, [https://cursor.com/docs/skills](https://cursor.com/docs/skills)
20. Agents | OpenCode, accessed April 6, 2026, [https://opencode.ai/docs/agents/](https://opencode.ai/docs/agents/)
21. Use Agent Skills in VS Code, accessed April 6, 2026, [https://code.visualstudio.com/docs/copilot/customization/agent-skills](https://code.visualstudio.com/docs/copilot/customization/agent-skills)
22. skill-antigravity | Skills Marketplace \- LobeHub, accessed April 6, 2026, [https://lobehub.com/pt-BR/skills/neversight-skills_feed-skill-antigravity](https://lobehub.com/pt-BR/skills/neversight-skills_feed-skill-antigravity)
23. Use tools with agents \- Visual Studio Code, accessed April 6, 2026, [https://code.visualstudio.com/docs/copilot/agents/agent-tools](https://code.visualstudio.com/docs/copilot/agents/agent-tools)
24. Supported Agents \- Skills \- Mintlify, accessed April 6, 2026, [https://mintlify.com/vercel-labs/skills/guides/supported-agents](https://mintlify.com/vercel-labs/skills/guides/supported-agents)
25. GitHub Copilot Agents | Microsoft Learn, accessed April 6, 2026, [https://learn.microsoft.com/en-us/agent-framework/agents/providers/github-copilot](https://learn.microsoft.com/en-us/agent-framework/agents/providers/github-copilot)
26. Config | OpenCode, accessed April 6, 2026, [https://opencode.ai/docs/config/](https://opencode.ai/docs/config/)
27. Getting Started with Google Antigravity, accessed April 6, 2026, [https://codelabs.developers.google.com/getting-started-google-antigravity](https://codelabs.developers.google.com/getting-started-google-antigravity)
28. About custom agents \- GitHub Docs, accessed April 6, 2026, [https://docs.github.com/en/copilot/concepts/agents/coding-agent/about-custom-agents](https://docs.github.com/en/copilot/concepts/agents/coding-agent/about-custom-agents)
29. Practical Guide to Evaluating and Testing Agent Skills \- Philschmid, accessed April 6, 2026, [https://www.philschmid.de/testing-skills](https://www.philschmid.de/testing-skills)
30. Writing a good CLAUDE.md | HumanLayer Blog, accessed April 6, 2026, [https://www.humanlayer.dev/blog/writing-a-good-claude-md](https://www.humanlayer.dev/blog/writing-a-good-claude-md)
31. Custom Instructions | Roo Code Documentation, accessed April 6, 2026, [https://docs.roocode.com/features/custom-instructions](https://docs.roocode.com/features/custom-instructions)
