#!/usr/bin/env bash
# Validates kit agents, skills, rules, and commands under .agents/.
# Usage:
#   ./scripts/validate-kit.sh
#   VALIDATE_KIT_STRICT=1 ./scripts/validate-kit.sh
#   ./scripts/validate-kit.sh --strict --expect-ide cursor
#   VALIDATE_KIT_MIN_LINES=150 ./scripts/validate-kit.sh

set -euo pipefail

ROOT=$(cd "$(dirname "$0")/.." && pwd)
AGENTS_ROOT="$ROOT/.agents"
FAILED=0
WARN_COUNT=0
MIN_LINES="${VALIDATE_KIT_MIN_LINES:-200}"
STRICT="${VALIDATE_KIT_STRICT:-0}"
EXPECT_IDE="${VALIDATE_KIT_EXPECT_IDE:-}"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --strict) STRICT=1; shift ;;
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
  if grep -qE '/Users/[^[:space:]]+|/home/[^[:space:]]+|C:\\\\Users\\\\' "$f"; then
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
  check_min_lines "$f" "skill"
  check_skill_quality "$f"
done < <(find "$AGENTS_ROOT/skills" -name 'SKILL.md' -print0 2>/dev/null | sort -z)

while IFS= read -r -d '' f; do
  check_file "$f"
done < <(find "$AGENTS_ROOT/rules" -maxdepth 1 -name '*.md' -print0 2>/dev/null | sort -z)

while IFS= read -r -d '' f; do
  check_file "$f"
done < <(find "$AGENTS_ROOT/commands" -maxdepth 1 -name '*.md' -print0 2>/dev/null | sort -z)

check_layout

if [[ "$FAILED" -ne 0 ]]; then
  exit 1
fi

if [[ "$WARN_COUNT" -gt 0 && "$STRICT" == "0" ]]; then
  echo "validate-kit: OK (with ${WARN_COUNT} warning(s); set VALIDATE_KIT_STRICT=1 or pass --strict to fail on short files / quality)" >&2
else
  echo "validate-kit: OK"
fi
exit 0
