#!/usr/bin/env bash
# Integration tests for ralph.sh's skill-directory pre-flight check (US-004).
# Exercises ralph.sh through its real public interface (CLI invocation,
# exit code, stdout/stderr) in an isolated sandbox copy. Run directly:
#   ./tests/ralph-preflight.sh
set -uo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
FAILURES=0

setup_sandbox() {
  local sandbox
  sandbox="$(mktemp -d)"
  cp "$REPO_ROOT/ralph.sh" "$sandbox/ralph.sh"
  chmod +x "$sandbox/ralph.sh"
  echo "$sandbox"
}

assert_contains() {
  local haystack="$1" needle="$2" desc="$3"
  if [[ "$haystack" != *"$needle"* ]]; then
    echo "FAIL: $desc"
    echo "  expected output to contain: $needle"
    echo "  actual output:"
    echo "$haystack" | sed 's/^/    /'
    FAILURES=$((FAILURES + 1))
  else
    echo "PASS: $desc"
  fi
}

assert_exit_code() {
  local actual="$1" expected="$2" desc="$3"
  if [[ "$actual" -ne "$expected" ]]; then
    echo "FAIL: $desc (exit $actual, expected $expected)"
    FAILURES=$((FAILURES + 1))
  else
    echo "PASS: $desc"
  fi
}

# Test 1: both skill dirs missing -> non-zero exit, error names skills/tdd, before any iteration runs
sandbox="$(setup_sandbox)"
output="$(cd "$sandbox" && ./ralph.sh --tool claude 1 2>&1)"
code=$?
assert_exit_code "$code" 1 "missing both skill dirs: exits non-zero"
assert_contains "$output" "skills/tdd" "missing both skill dirs: error names skills/tdd"
rm -rf "$sandbox"

# Test 2: skills/tdd present, skills/caveman missing -> non-zero exit, error names skills/caveman
sandbox="$(setup_sandbox)"
mkdir -p "$sandbox/skills/tdd"
echo "stub" > "$sandbox/skills/tdd/SKILL.md"
output="$(cd "$sandbox" && ./ralph.sh --tool claude 1 2>&1)"
code=$?
assert_exit_code "$code" 1 "tdd present, caveman missing: exits non-zero"
assert_contains "$output" "skills/caveman" "tdd present, caveman missing: error names skills/caveman"
rm -rf "$sandbox"

# Test 3: both skill dirs present -> pre-flight does not block; loop proceeds and can complete
sandbox="$(setup_sandbox)"
mkdir -p "$sandbox/skills/tdd" "$sandbox/skills/caveman" "$sandbox/bin"
echo "stub" > "$sandbox/skills/tdd/SKILL.md"
echo "stub" > "$sandbox/skills/caveman/SKILL.md"
echo "stub prompt" > "$sandbox/CLAUDE.md"
cat > "$sandbox/bin/claude" <<'STUB'
#!/usr/bin/env bash
cat >/dev/null
echo "<promise>COMPLETE</promise>"
STUB
chmod +x "$sandbox/bin/claude"
output="$(cd "$sandbox" && PATH="$sandbox/bin:$PATH" ./ralph.sh --tool claude 1 2>&1)"
code=$?
assert_exit_code "$code" 0 "both skill dirs present: pre-flight does not block, loop completes"
assert_contains "$output" "Ralph completed all tasks" "both skill dirs present: loop reaches completion"
rm -rf "$sandbox"

echo ""
if [[ "$FAILURES" -gt 0 ]]; then
  echo "$FAILURES assertion(s) failed."
  exit 1
fi
echo "All assertions passed."
