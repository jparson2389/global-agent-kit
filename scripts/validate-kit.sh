#!/usr/bin/env bash
# Validates kit agents, skills, rules, and commands under .agents/.
# Usage:
#   ./scripts/validate-kit.sh
#   VALIDATE_KIT_STRICT=1 ./scripts/validate-kit.sh
#   ./scripts/validate-kit.sh --strict --expect-ide cursor
#   ./scripts/validate-kit.sh --check-cursor-parity
#   VALIDATE_KIT_MIN_LINES=150 ./scripts/validate-kit.sh
#
# Skills listed in min_lines_exempt_skill() are intentionally short prompts; they skip
# the line-count check even in --strict mode.

set -euo pipefail

ROOT=$(cd "$(dirname "$0")/.." && pwd)
AGENTS_ROOT="$ROOT/.agents"
FAILED=0
WARN_COUNT=0
MIN_LINES="${VALIDATE_KIT_MIN_LINES:-200}"
STRICT="${VALIDATE_KIT_STRICT:-0}"
EXPECT_IDE="${VALIDATE_KIT_EXPECT_IDE:-}"
CHECK_CURSOR_PARITY="${VALIDATE_KIT_CHECK_CURSOR_PARITY:-0}"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --strict) STRICT=1; shift ;;
    --check-cursor-parity) CHECK_CURSOR_PARITY=1; shift ;;
    --expect-ide=*)
      EXPECT_IDE="${1#*=}"
      shift
      ;;
    --expect-ide)
      EXPECT_IDE="${2:-}"
      shift 2
      ;;
    *)
      shift
      ;;
  esac
done

check_file() {
  local f="$1"
  if ! grep -qE '^name:\s+\S' "$f"; then
    echo "Missing or empty 'name' in frontmatter: $f" >&2
    FAILED=1
  fi
  if ! grep -qE '^description:\s+\S' "$f"; then
    echo "Missing or empty 'description:' in frontmatter: $f" >&2
    FAILED=1
  fi
}

min_lines_exempt_skill() {
  # Canonical path ends with this suffix (works on Git Bash / MSYS and Unix).
  case "$1" in
    */skills/grill-me/SKILL.md) return 0 ;;
    *) return 1 ;;
  esac
}

check_min_lines() {
  local f="$1"
  local label="$2"
  local n
  n=$(wc -l < "$f" | tr -d ' ')
  if [ "$n" -lt "$MIN_LINES" ]; then
    echo "validate-kit: WARNING: ${label}: ${n} lines < ${MIN_LINES} minimum — $f" >&2
    WARN_COUNT=$((WARN_COUNT + 1))
    if [ "$STRICT" != "0" ]; then
      echo "validate-kit: Strict mode: treating short file as failure." >&2
      FAILED=1
    fi
  fi
}

check_skill_quality() {
  local f="$1"
  if grep -qE '/Users/[^[:space:]]+|/home/[^[:space:]]+|C:[/\\]Users[/\\]' "$f"; then
    echo "validate-kit: WARNING: possible absolute path in $f" >&2
    WARN_COUNT=$((WARN_COUNT + 1))
    if [ "$STRICT" != "0" ]; then
      FAILED=1
    fi
  fi
  if grep -qE '^description:[[:space:]]*>-' "$f"; then
    return 0
  fi
  local dline
  dline=$(grep -m1 '^description:' "$f" | sed 's/^description:[[:space:]]*//')
  if [ "${#dline}" -lt 40 ]; then
    echo "validate-kit: WARNING: description may be too vague or short (<40 chars on first line) — $f" >&2
    WARN_COUNT=$((WARN_COUNT + 1))
  fi
}

hash_file_sha256() {
  local f="$1"
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum "$f" | awk '{print $1}'
  elif command -v shasum >/dev/null 2>&1; then
    shasum -a 256 "$f" | awk '{print $1}'
  else
    openssl dgst -sha256 "$f" | awk '{print $NF}'
  fi
}

check_cursor_agent_parity() {
  [[ "$CHECK_CURSOR_PARITY" == "1" ]] || return 0
  local agents_dir="$AGENTS_ROOT/agents"
  local cursor_dir="$ROOT/.cursor/agents"
  if [[ ! -d "$cursor_dir" ]]; then
    echo "validate-kit: --check-cursor-parity requires .cursor/agents (missing)" >&2
    return 1
  fi
  local f base h1 h2
  while IFS= read -r -d '' f; do
    base=$(basename "$f")
    if [[ ! -f "$cursor_dir/$base" ]]; then
      echo "validate-kit: missing Cursor projection for $base — expected $cursor_dir/$base" >&2
      return 1
    fi
    h1=$(hash_file_sha256 "$f")
    h2=$(hash_file_sha256 "$cursor_dir/$base")
    if [[ "$h1" != "$h2" ]]; then
      echo "validate-kit: agent parity mismatch for $base — .agents/agents and .cursor/agents differ (re-copy from canonical)" >&2
      return 1
    fi
  done < <(find "$agents_dir" -maxdepth 1 -name '*.md' -print0 2>/dev/null | sort -z)
  return 0
}

check_layout() {
  [[ -n "$EXPECT_IDE" ]] || return 0
  case "$EXPECT_IDE" in
    cursor)
      [[ -d "$ROOT/.cursor/agents" ]] || { echo "validate-kit: expected .cursor/agents (use --expect-ide cursor)" >&2; FAILED=1; }
      [[ -d "$ROOT/.cursor/rules" ]] || { echo "validate-kit: expected .cursor/rules (use --expect-ide cursor)" >&2; FAILED=1; }
      [[ -d "$ROOT/.cursor/skills" ]] || { echo "validate-kit: expected .cursor/skills (use --expect-ide cursor)" >&2; FAILED=1; }
      ;;
    claude)
      [[ -d "$ROOT/.claude/skills" ]] || { echo "validate-kit: expected .claude/skills (use --expect-ide claude)" >&2; FAILED=1; }
      ;;
    none)
      ;;
    *)
      echo "validate-kit: unknown --expect-ide: $EXPECT_IDE" >&2
      FAILED=1
      ;;
  esac
}

if [[ ! -d "$AGENTS_ROOT" ]]; then
  echo "validate-kit: missing $AGENTS_ROOT" >&2
  exit 1
fi

while IFS= read -r -d '' f; do
  check_file "$f"
  check_min_lines "$f" "agent"
done < <(find "$AGENTS_ROOT/agents" -maxdepth 1 -name '*.md' -print0 2>/dev/null | sort -z)

while IFS= read -r -d '' f; do
  check_file "$f"
  if ! min_lines_exempt_skill "$f"; then
    check_min_lines "$f" "skill"
  fi
  check_skill_quality "$f"
done < <(find "$AGENTS_ROOT/skills" -name 'SKILL.md' -print0 2>/dev/null | sort -z)

while IFS= read -r -d '' f; do
  check_file "$f"
done < <(find "$AGENTS_ROOT/rules" -maxdepth 1 -name '*.md' -print0 2>/dev/null | sort -z)

while IFS= read -r -d '' f; do
  check_file "$f"
done < <(find "$AGENTS_ROOT/commands" -maxdepth 1 -name '*.md' -print0 2>/dev/null | sort -z)

check_layout
check_cursor_agent_parity || FAILED=1

if [[ "$FAILED" -ne 0 ]]; then
  exit 1
fi

if [[ "$WARN_COUNT" -gt 0 && "$STRICT" == "0" ]]; then
  echo "validate-kit: OK (with ${WARN_COUNT} warning(s); set VALIDATE_KIT_STRICT=1 or pass --strict to fail on short files / quality)" >&2
else
  echo "validate-kit: OK"
fi
exit 0
