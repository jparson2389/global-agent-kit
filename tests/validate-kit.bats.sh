#!/usr/bin/env bash
# Plain-bash test suite for scripts/validate-kit.sh
# No external test framework required.
# Usage: bash tests/validate-kit.bats.sh
# Exit code: 0 = all passed, 1 = failures.

set -uo pipefail

ROOT=$(cd "$(dirname "$0")/.." && pwd)
SCRIPT="$ROOT/scripts/validate-kit.sh"
PASS=0
FAIL=0

# ── helpers ───────────────────────────────────────────────────────────────────

tmpdir() { mktemp -d; }

# Copy the script into fixture/scripts/ so ROOT resolves to fixture root.
setup_fixture() {
  local t="$1"
  mkdir -p "$t/scripts"
  cp "$SCRIPT" "$t/scripts/validate-kit.sh"
  chmod +x "$t/scripts/validate-kit.sh"
}

# Run the validator against a fixture root; passes extra args through.
run_with_root() {
  local t="$1"; shift
  bash "$t/scripts/validate-kit.sh" "$@" 2>&1
}

make_valid_agent() {
  local agents_root="$1" name="${2:-test-agent}"
  local dir="$agents_root/agents"
  mkdir -p "$dir"
  local f="$dir/$name.md"
  printf -- "---\nname: %s\ndescription: A well-described agent for testing purposes in this kit.\n---\n" "$name" > "$f"
  yes "filler line" | head -n 200 >> "$f"
}

make_valid_skill() {
  local agents_root="$1" name="${2:-test-skill}"
  local dir="$agents_root/skills/$name"
  mkdir -p "$dir"
  local f="$dir/SKILL.md"
  printf -- "---\nname: %s\ndescription: A well-described skill for testing purposes in this test suite.\n---\n" "$name" > "$f"
  yes "filler line" | head -n 200 >> "$f"
}

make_valid_rule() {
  local agents_root="$1" name="${2:-test-rule}"
  mkdir -p "$agents_root/rules"
  printf -- "---\nname: %s\ndescription: A rule for testing.\n---\n" "$name" > "$agents_root/rules/$name.md"
}

make_valid_command() {
  local agents_root="$1" name="${2:-test-command}"
  mkdir -p "$agents_root/commands"
  printf -- "---\nname: %s\ndescription: A command for testing.\n---\n" "$name" > "$agents_root/commands/$name.md"
}

ok()   { echo "PASS: $1"; PASS=$((PASS + 1)); }
fail() { echo "FAIL: $1${2:+ — $2}"; FAIL=$((FAIL + 1)); }

# ── tests ─────────────────────────────────────────────────────────────────────

echo "=== validate-kit.sh tests ==="

# 1. Missing .agents/ directory exits 1
t=$(tmpdir); setup_fixture "$t"
code=0; run_with_root "$t" > /dev/null 2>&1 || code=$?
if [[ "$code" -eq 1 ]]; then ok "missing .agents exits 1"; else fail "missing .agents exits 1" "exit=$code"; fi

# 2. Valid minimal kit passes
t=$(tmpdir); setup_fixture "$t"
make_valid_agent   "$t/.agents"
make_valid_skill   "$t/.agents"
make_valid_rule    "$t/.agents"
make_valid_command "$t/.agents"
code=0; out=$(run_with_root "$t") || code=$?
if [[ "$code" -eq 0 ]]; then ok "valid kit exits 0"; else fail "valid kit exits 0" "exit=$code output=$out"; fi

# 3. Agent missing 'name' frontmatter fails
t=$(tmpdir); setup_fixture "$t"
mkdir -p "$t/.agents/agents"
printf -- "---\ndescription: Has description but no name.\n---\n" > "$t/.agents/agents/bad.md"
yes "filler" | head -n 200 >> "$t/.agents/agents/bad.md"
out=$(run_with_root "$t") || true
if echo "$out" | grep -qi "Missing.*name"; then ok "missing name flagged"; else fail "missing name flagged" "$out"; fi

# 4. Agent missing 'description' frontmatter fails
t=$(tmpdir); setup_fixture "$t"
mkdir -p "$t/.agents/agents"
printf -- "---\nname: no-desc\n---\n" > "$t/.agents/agents/nodesc.md"
yes "filler" | head -n 200 >> "$t/.agents/agents/nodesc.md"
out=$(run_with_root "$t") || true
if echo "$out" | grep -qi "Missing.*description"; then ok "missing description flagged"; else fail "missing description flagged" "$out"; fi

# 5. Short agent warns (non-strict), exits 0
t=$(tmpdir); setup_fixture "$t"
mkdir -p "$t/.agents/agents"
printf -- "---\nname: short\ndescription: Short agent that will trigger a line-count warning here.\n---\n" > "$t/.agents/agents/short.md"
code=0; out=$(run_with_root "$t") || code=$?
if [[ "$code" -eq 0 ]] && echo "$out" | grep -qi "WARNING"; then
  ok "short agent warns but exits 0"
else
  fail "short agent warns but exits 0" "exit=$code"
fi

# 6. Short agent fails in strict mode
t=$(tmpdir); setup_fixture "$t"
mkdir -p "$t/.agents/agents"
printf -- "---\nname: short\ndescription: Short agent that will trigger strict failure in this test case.\n---\n" > "$t/.agents/agents/short.md"
code=0; run_with_root "$t" --strict > /dev/null 2>&1 || code=$?
if [[ "$code" -ne 0 ]]; then ok "short agent fails in strict mode"; else fail "short agent fails in strict mode" "exit=$code"; fi

# 7. Skill with absolute path warns
t=$(tmpdir); setup_fixture "$t"
make_valid_agent "$t/.agents"
mkdir -p "$t/.agents/skills/bad-skill"
{
  printf -- "---\nname: bad-skill\ndescription: A skill that contains an absolute path reference for testing.\n---\n"
  echo "See /Users/someone/project for details."
  yes "filler" | head -n 200
} > "$t/.agents/skills/bad-skill/SKILL.md"
out=$(run_with_root "$t") || true
if echo "$out" | grep -qi "absolute path\|WARNING"; then ok "absolute path in skill warned"; else fail "absolute path in skill warned" "$out"; fi

# 8. --expect-ide=cursor fails when .cursor dirs absent
t=$(tmpdir); setup_fixture "$t"
make_valid_agent "$t/.agents"
code=0; run_with_root "$t" --expect-ide=cursor > /dev/null 2>&1 || code=$?
if [[ "$code" -ne 0 ]]; then ok "--expect-ide=cursor fails without .cursor dirs"; else fail "--expect-ide=cursor fails without .cursor dirs"; fi

# 9. --expect-ide=cursor passes when dirs present
t=$(tmpdir); setup_fixture "$t"
make_valid_agent "$t/.agents"
mkdir -p "$t/.cursor/agents" "$t/.cursor/rules" "$t/.cursor/skills"
code=0; run_with_root "$t" --expect-ide=cursor > /dev/null 2>&1 || code=$?
if [[ "$code" -eq 0 ]]; then ok "--expect-ide=cursor passes with .cursor dirs"; else fail "--expect-ide=cursor passes with .cursor dirs" "exit=$code"; fi

# 10. VALIDATE_KIT_MIN_LINES env var respected
t=$(tmpdir); setup_fixture "$t"
mkdir -p "$t/.agents/agents"
{
  printf -- "---\nname: tiny\ndescription: Tiny agent for testing custom MIN_LINES threshold env variable.\n---\n"
  yes "filler" | head -n 5
} > "$t/.agents/agents/tiny.md"
out=$(VALIDATE_KIT_MIN_LINES=3 run_with_root "$t") || true
if echo "$out" | grep -qi "WARNING"; then
  fail "MIN_LINES=3 should not warn on 5-line file" "$out"
else
  ok "VALIDATE_KIT_MIN_LINES env respected"
fi

# ── summary ───────────────────────────────────────────────────────────────────

echo ""
echo "Results: $PASS passed, $FAIL failed"
if [[ "$FAIL" -eq 0 ]]; then exit 0; else exit 1; fi
