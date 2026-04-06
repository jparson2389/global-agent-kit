#!/usr/bin/env bash
# Installs the portable kit into TARGET/.agents/ and optionally projects skills/rules into IDE-native paths.
# See docs/INSTALL.md and docs/IDE-ARTIFACTS.md.
set -euo pipefail

usage() {
  cat <<'USAGE' >&2
Usage:
  install.sh --target <dir> [options]

Kit install:
  --mode copy|symlink     Install portable kit under TARGET/.agents (default: copy).
  --with-docs             Copy handbook docs/ to TARGET/docs and root AGENTS.md, README.md when present.
  --dry-run               Print actions only; no filesystem changes (including no mkdir).
  --force                 Replace existing destinations.

IDE projection (after .agents/):
  --ide none|cursor|vscode|code-insiders|claude|copilot|codex|gemini|windsurf|opencode|antigravity|generic
                          Project rules/skills into vendor paths (default: prompt or env).
  --ide-mode copy|symlink How to create projected trees (default: copy).
  --no-interactive        Do not prompt; use GLOBAL_AGENT_KIT_IDE or "none".
  --auto-detect           When IDE unset, try to detect from env/target (default: on).
  --no-auto-detect        Skip auto-detection.

Environment:
  GLOBAL_AGENT_KIT_IDE    Used with --no-interactive when --ide omitted (default: none).
USAGE
  exit 1
}

TARGET=""
MODE="copy"
IDE_MODE="copy"
DRY_RUN=0
FORCE=0
WITH_DOCS=0
IDE=""
NO_INTERACTIVE=0
AUTO_DETECT=1

while [[ $# -gt 0 ]]; do
  case "$1" in
    --target) TARGET="${2:-}"; shift 2 ;;
    --mode) MODE="${2:-}"; shift 2 ;;
    --ide-mode) IDE_MODE="${2:-}"; shift 2 ;;
    --dry-run) DRY_RUN=1; shift ;;
    --force) FORCE=1; shift ;;
    --with-docs) WITH_DOCS=1; shift ;;
    --ide) IDE="${2:-}"; shift 2 ;;
    --no-interactive) NO_INTERACTIVE=1; shift ;;
    --auto-detect) AUTO_DETECT=1; shift ;;
    --no-auto-detect) AUTO_DETECT=0; shift ;;
    -h|--help) usage ;;
    *) echo "Unknown option: $1" >&2; usage ;;
  esac
done

[[ -n "$TARGET" ]] || usage

MODE_LC=$(printf '%s' "$MODE" | tr '[:upper:]' '[:lower:]')
IDE_MODE_LC=$(printf '%s' "$IDE_MODE" | tr '[:upper:]' '[:lower:]')
if [[ "$MODE_LC" != "copy" && "$MODE_LC" != "symlink" ]]; then
  echo "--mode must be copy or symlink" >&2
  exit 1
fi
if [[ "$IDE_MODE_LC" != "copy" && "$IDE_MODE_LC" != "symlink" ]]; then
  echo "--ide-mode must be copy or symlink" >&2
  exit 1
fi

KIT_ROOT=$(cd "$(dirname "$0")/.." && pwd)
KIT_AGENTS="$KIT_ROOT/.agents"

[[ -d "$KIT_AGENTS" ]] || {
  echo "Missing kit portable tree: $KIT_AGENTS" >&2
  exit 1
}

log() {
  if [[ "$DRY_RUN" -eq 1 ]]; then echo "[dry-run] $*" >&2; else echo "$*" >&2; fi
}

# Normalize Windows/Git Bash paths (Z:/path -> /z/path). Does not create directories.
normalize_path_string() {
  local p="$1"
  p="${p//\\//}"
  if [[ "$p" =~ ^([A-Za-z]):(/.*)?$ ]]; then
    local d
    d=$(printf '%s' "${BASH_REMATCH[1]}" | tr '[:upper:]' '[:lower:]')
    p="/${d}${BASH_REMATCH[2]:-}"
  fi
  printf '%s' "$p"
}

# Resolve TARGET to absolute path. When DRY_RUN=1, never mkdir; if path missing, return normalized string.
finalize_target() {
  local raw t
  raw="$1"
  t=$(normalize_path_string "$raw")
  if [[ "$DRY_RUN" -eq 1 ]]; then
    if [[ -d "$t" ]]; then
      (cd "$t" && pwd)
    else
      printf '%s\n' "$t"
    fi
  else
    mkdir -p "$t"
    (cd "$t" && pwd)
  fi
}

TARGET=$(finalize_target "$TARGET")

install_remove_if_needed() {
  local dst="$1"
  if [[ -e "$dst" || -L "$dst" ]]; then
    if [[ "$FORCE" -ne 1 ]]; then
      echo "Destination exists (use --force): $dst" >&2
      exit 1
    fi
    log "Remove $dst"
    if [[ "$DRY_RUN" -ne 1 ]]; then rm -rf "$dst"; fi
  fi
}

# Install entire portable kit: copy tree, or single symlink TARGET/.agents -> KIT_AGENTS
install_portable_kit() {
  local dst="$TARGET/.agents"
  install_remove_if_needed "$dst"
  if [[ "$MODE_LC" == "symlink" ]]; then
    log "Symlink $dst -> $KIT_AGENTS"
    if [[ "$DRY_RUN" -ne 1 ]]; then
      mkdir -p "$(dirname "$dst")"
      ln -sfn "$KIT_AGENTS" "$dst"
    fi
  else
    log "Copy $KIT_AGENTS -> $dst"
    if [[ "$DRY_RUN" -ne 1 ]]; then
      mkdir -p "$(dirname "$dst")"
      mkdir -p "$dst"
      (cd "$KIT_AGENTS" && cp -R . "$dst/")
    fi
  fi
}

install_dir_copy_or_link() {
  local src="$1" dst="$2" use_link="$3"
  [[ -d "$src" ]] || { echo "Missing source: $src" >&2; exit 1; }
  install_remove_if_needed "$dst"
  if [[ "$use_link" == "symlink" ]]; then
    log "Symlink $dst -> $src"
    if [[ "$DRY_RUN" -ne 1 ]]; then
      mkdir -p "$(dirname "$dst")"
      ln -sfn "$src" "$dst"
    fi
  else
    log "Copy $src -> $dst"
    if [[ "$DRY_RUN" -ne 1 ]]; then
      mkdir -p "$(dirname "$dst")"
      mkdir -p "$dst"
      (cd "$src" && cp -R . "$dst/")
    fi
  fi
}

install_with_docs() {
  local dsrc="$KIT_ROOT/docs" ddst="$TARGET/docs"
  if [[ -d "$dsrc" ]]; then
    install_dir_copy_or_link "$dsrc" "$ddst" "copy"
  fi
  local f
  for f in AGENTS.md README.md; do
    if [[ -f "$KIT_ROOT/$f" ]]; then
      local fd="$TARGET/$f"
      if [[ -f "$fd" && "$FORCE" -ne 1 ]]; then
        echo "Destination exists (use --force): $fd" >&2
        exit 1
      fi
      log "Copy $KIT_ROOT/$f -> $fd"
      if [[ "$DRY_RUN" -ne 1 ]]; then cp -f "$KIT_ROOT/$f" "$fd"; fi
    fi
  done
}

ide_lc() {
  printf '%s' "$1" | tr '[:upper:]' '[:lower:]'
}

detect_ide() {
  if [[ -n "${CURSOR_TRACE_ID:-}" || -n "${CURSOR_AGENT:-}" ]]; then
    echo cursor
    return
  fi
  if [[ -d "$TARGET/.cursor" ]]; then
    echo cursor
    return
  fi
  if [[ -d "$TARGET/.claude" ]]; then
    echo claude
    return
  fi
  if [[ -d "$TARGET/.github/skills" ]]; then
    echo copilot
    return
  fi
  echo generic
}

prompt_ide() {
  echo "Which IDE or agent stack should receive projected skills/rules?" >&2
  echo "  none generic codex cursor vscode code-insiders claude copilot gemini windsurf opencode antigravity" >&2
  local a
  read -r -p "> " a || true
  ide_lc "${a:-none}"
}

resolve_ide() {
  local i
  i="${IDE:-}"
  if [[ -z "$i" && "$AUTO_DETECT" -eq 1 ]]; then
    local det
    det=$(detect_ide)
    if [[ "$det" != "generic" ]]; then
      log "Auto-detected IDE: $det"
      i="$det"
    fi
  fi
  if [[ -z "$i" ]]; then
    if [[ "$NO_INTERACTIVE" -eq 1 ]]; then
      i=$(ide_lc "${GLOBAL_AGENT_KIT_IDE:-none}")
    else
      i=$(prompt_ide)
    fi
  fi
  i=$(ide_lc "$i")
  [[ -z "$i" ]] && i="none"
  printf '%s' "$i"
}

# Project from installed TARGET/.agents (never from kit source when symlinked .agents — same paths).
project_ide() {
  local id="$1"
  local use_link="$2"
  local base="$TARGET/.agents"
  case "$id" in
    none|generic|codex)
      # Codex: canonical skills live under .agents/skills; no extra projection required.
      ;;
    cursor|vscode|code-insiders)
      # Cursor subagents: https://cursor.com/docs/agent/subagents — .cursor/agents/
      install_dir_copy_or_link "$base/agents" "$TARGET/.cursor/agents" "$use_link"
      install_dir_copy_or_link "$base/rules" "$TARGET/.cursor/rules" "$use_link"
      install_dir_copy_or_link "$base/skills" "$TARGET/.cursor/skills" "$use_link"
      ;;
    claude)
      install_dir_copy_or_link "$base/skills" "$TARGET/.claude/skills" "$use_link"
      ;;
    copilot)
      install_dir_copy_or_link "$base/skills" "$TARGET/.github/skills" "$use_link"
      ;;
    gemini)
      install_dir_copy_or_link "$base/skills" "$TARGET/.gemini/skills" "$use_link"
      ;;
    windsurf)
      install_dir_copy_or_link "$base/skills" "$TARGET/.windsurf/skills" "$use_link"
      ;;
    opencode)
      install_dir_copy_or_link "$base/skills" "$TARGET/.opencode/skills" "$use_link"
      ;;
    antigravity)
      install_dir_copy_or_link "$base/skills" "$TARGET/.agent/skills" "$use_link"
      ;;
    *)
      echo "Unknown --ide: $id" >&2
      exit 1
      ;;
  esac
}

install_portable_kit

if [[ "$WITH_DOCS" -eq 1 ]]; then
  install_with_docs
fi

RESOLVED_IDE=$(resolve_ide)
USE_LINK="$IDE_MODE_LC"
if [[ "$RESOLVED_IDE" != "none" && "$RESOLVED_IDE" != "generic" ]]; then
  project_ide "$RESOLVED_IDE" "$USE_LINK"
fi

# Stub at repo root so \`--mode symlink\` (which links .agents to the kit source) never writes into the kit tree.
STUB="$TARGET/AGENTS.kit-stub.md"
STUB_BODY="# Kit merge stub (generated)

This file was created by \`global-agent-kit\` install. Merge the ideas below into your project's \`AGENTS.md\` (or keep this file and reference it).

- Portable kit under: \`.agents/\` (\`agents/\`, \`skills/\`, \`rules/\`, \`commands/\`, \`templates/\`)
- IDE projection: \`${RESOLVED_IDE}\` (see \`docs/IDE-ARTIFACTS.md\`)"

if [[ "$WITH_DOCS" -eq 1 ]]; then
  STUB_BODY+="
- Handbook copied to repo root: \`docs/\`, \`AGENTS.md\`, \`README.md\` when present"
fi

STUB_BODY+="
- **Precedence:** Your project rules win over kit defaults.
- **Pointer:** See kit \`docs/KIT.md\` and \`docs/INSTALL.md\`.

Remove this stub when no longer needed.
"

if [[ -f "$STUB" && "$FORCE" -ne 1 ]]; then
  echo "Skip existing AGENTS.kit-stub.md (use --force to replace)." >&2
else
  log "Write $STUB"
  if [[ "$DRY_RUN" -ne 1 ]]; then printf '%s' "$STUB_BODY" > "$STUB"; fi
fi

echo "Done. Target: $TARGET  IDE: ${RESOLVED_IDE}"
