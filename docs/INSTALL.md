# Installing the kit into another project

The install scripts place the **portable kit** under **`TARGET/.agents/`** (from this repo’s `.agents/` tree). Optional **`--with-docs`** / **`-WithDocs`** copies the **handbook** to the **target repo root**: `docs/`, plus root `AGENTS.md` and `README.md` when present (not under `.agents/`).

Use **`--ide`** / **`-Ide`** to **project** into each tool’s documented paths—see **[IDE-ARTIFACTS.md](IDE-ARTIFACTS.md)**. For **Cursor**, **`.agents/` alone is not enough** for native **subagents**, **skills**, and **rules**; you need projection to **`.cursor/agents/`**, **`.cursor/skills/`**, and **`.cursor/rules/`** (or symlink/copy there). Subagents are documented in Cursor’s [Subagents](https://cursor.com/docs/agent/subagents) guide.

Each run creates or updates **`AGENTS.kit-stub.md` at the target repo root** (not inside `.agents/`) so **`--mode symlink`** never writes into the linked kit source.

## Prerequisites

- **PowerShell 5.1+** (Windows) or **bash** (macOS/Linux/Git Bash/WSL).
- Write access to the target directory.
- **Symlinks on Windows** may require Developer Mode or an elevated shell; if symlinks fail, use **copy** mode.

## Concepts

<!-- prettier-ignore-start -->
| Term           | Meaning                                                                                                                                                |
|----------------|--------------------------------------------------------------------------------------------------------------------------------------------------------|
| **Kit mode**   | `--mode` / `-Mode`: how **`TARGET/.agents/`** is created—**copy** (default) or **symlink** to this kit’s `.agents/`.                                   |
| **IDE mode**   | `--ide-mode` / `-IdeMode`: how **projected** vendor folders (e.g. `.cursor/skills/`) are created—**copy** (default) or **symlink** back to `.agents/`. |
| **Dry run**    | No directories created, no files written, no symlinks—safe preview.                                                                                    |
| **Projection** | Copy or link from `.agents/rules` and `.agents/skills` into paths like `.cursor/rules` and `.cursor/skills` per IDE.                                   |
<!-- prettier-ignore-end -->

Re-run the installer with the same flags to **refresh** copy-based projections after kit updates.

## PowerShell

From the kit root (parent of `scripts/`):

```powershell
cd path\to\global-agent-kit
# Preview only (no filesystem changes, including no new folders)
.\scripts\install.ps1 -Target 'C:\path\to\other-repo' -DryRun -Ide none -NoInteractive
# Default: copy kit into .agents/, then choose IDE (or use -Ide)
.\scripts\install.ps1 -Target 'C:\path\to\other-repo' -Ide cursor -NoInteractive
# Symlink the whole .agents tree to this kit (advanced)
.\scripts\install.ps1 -Target 'C:\path\to\other-repo' -Mode Symlink -Ide none -NoInteractive
# Project with symlinks (single source of truth under .agents/)
.\scripts\install.ps1 -Target 'C:\path\to\other-repo' -Ide cursor -IdeMode Symlink -NoInteractive
# Replace existing destinations
.\scripts\install.ps1 -Target 'C:\path\to\other-repo' -Ide cursor -Force -NoInteractive
# Handbook at consumer repo root
.\scripts\install.ps1 -Target 'C:\path\to\other-repo' -WithDocs -Ide none -NoInteractive
```

### Parameters (summary)

<!-- prettier-ignore-start -->
| Parameter        | Meaning                                                                                                                                                                         |
|------------------|---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| `-Target`        | Destination repo root (required).                                                                                                                                               |
| `-Mode`          | `Copy` or `Symlink` for **`TARGET/.agents/`** (default `Copy`).                                                                                                                 |
| `-IdeMode`       | `Copy` or `Symlink` for **projected** `.cursor/`, `.claude/`, etc. (default `Copy`).                                                                                            |
| `-Ide`           | `none`, `generic`, `codex`, `cursor`, `vscode`, `code-insiders` (same `.cursor/` projection as `cursor`), `claude`, `copilot`, `gemini`, `windsurf`, `opencode`, `antigravity`. |
| `-NoInteractive` | Do not prompt; use `none` or set `GLOBAL_AGENT_KIT_IDE`.                                                                                                                        |
| `-NoAutoDetect`  | When `-Ide` is omitted, do not infer IDE from env/folders.                                                                                                                      |
| `-DryRun`        | Print actions only; **no** mkdir, copy, or symlink.                                                                                                                             |
| `-Force`         | Overwrite existing kit/projection/stub.                                                                                                                                         |
| `-WithDocs`      | Copy `docs/` and root `AGENTS.md` / `README.md` to **target root**.                                                                                                             |
<!-- prettier-ignore-end -->

## Bash

```bash
cd /path/to/global-agent-kit
chmod +x scripts/install.sh   # once
./scripts/install.sh --target /path/to/other/repo --dry-run --ide none --no-interactive
./scripts/install.sh --target /path/to/other/repo --ide cursor --no-interactive
./scripts/install.sh --target /path/to/other/repo --mode symlink --ide none --no-interactive
./scripts/install.sh --target /path/to/other/repo --ide cursor --ide-mode symlink --no-interactive
./scripts/install.sh --target /path/to/other/repo --force --ide cursor --no-interactive
./scripts/install.sh --target /path/to/other/repo --with-docs --ide none --no-interactive
```

Git Bash on Windows accepts both **`/z/...`** and **`Z:/...`**-style `--target` values; the script normalizes drive letters.

### Environment (non-interactive)

<!-- prettier-ignore-start -->
| Variable               | Purpose                                                            |
|------------------------|--------------------------------------------------------------------|
| `GLOBAL_AGENT_KIT_IDE` | Default IDE when `--ide` is omitted and `--no-interactive` is set. |
<!-- prettier-ignore-end -->

## Validate this kit (development)

```powershell
.\scripts\validate-kit.ps1
.\scripts\validate-kit.ps1 -Strict
.\scripts\validate-kit.ps1 -ExpectIde cursor   # optional layout check
```

```bash
./scripts/validate-kit.sh
VALIDATE_KIT_STRICT=1 ./scripts/validate-kit.sh
./scripts/validate-kit.sh --expect-ide=cursor
```

Validators scan **`.agents/agents`**, **`.agents/skills/**/SKILL.md`**, **`.agents/rules/_.md`**, and **`.agents/commands/_.md`**. See script headers for **skill quality\*\* warnings (absolute paths, short descriptions).

## After install

1. Merge **`AGENTS.kit-stub.md`** into the target’s **`AGENTS.md`** or delete the stub after editing.
2. For **Cursor**, confirm **`.cursor/rules`** and **`.cursor/skills`** exist if you used `--ide cursor`.
3. Prefer **project** instructions over kit defaults when they conflict.

See **[TOOLING.md](TOOLING.md)** and **[IDE-ARTIFACTS.md](IDE-ARTIFACTS.md)** for editor-specific behavior and projection policy.
