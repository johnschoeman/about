#!/usr/bin/env bash
# Module: the commit message format (scripts/commit-format.sh) and the examples that document it.
# Hermetic.
. "$(dirname "$0")/lib.sh"

fmt="$root/scripts/commit-format.sh"
# fmt_ok <name> <message>: the format script accepts it. fmt_bad <name> <needle> <message>: it refuses with needle.
fmt_ok() {
  printf '%s\n' "$2" > "$tmp/m.txt"
  if bash "$fmt" "$tmp/m.txt" > /dev/null 2>&1; then pass "commit format: $1"; else fail "commit format: $1"; fi
}
fmt_bad() {
  local out code
  printf '%s\n' "$3" > "$tmp/m.txt"
  out=$(bash "$fmt" "$tmp/m.txt" 2>&1) && code=0 || code=$?
  if [ "$code" = 1 ] && [[ "$out" == *"$2"* ]]; then pass "commit format: $1"; else fail "commit format: $1 (exit $code)"; fi
}
fmt_ok "accepts the repo format" "$good"
fmt_ok "accepts a trailer after the bullets" "$good"$'\n\nCo-Authored-By: Claude <noreply@anthropic.com>'
fmt_bad "refuses a type prefix" "type prefix" $'chore: add a thing\n\nWhy:\n\nx\n\nThis commit:\n\n- y'
fmt_bad "refuses a long title" "limit is 50" $'Add a thing with a title that is far too long to read\n\nWhy:\n\nx\n\nThis commit:\n\n- y'
fmt_bad "refuses a title-only message" "Why:" "Add a thing"
fmt_bad "refuses a missing This commit section" "This commit:" $'Add a thing\n\nWhy:\n\nx'
fmt_bad "refuses a long body line" "limit is 72" "$good"$'\n- '"$(printf 'x%.0s' $(seq 1 80))"

# The worked example in the agent-git skill must pass the format script.
awk '/^Example:/{f=1} f&&/^```/{n++; next} f&&n==1{print} n==2{exit}' "$root/.claude/skills/agent-git/SKILL.md" > "$tmp/example.txt"
if [ -s "$tmp/example.txt" ] && bash "$fmt" "$tmp/example.txt" > /dev/null 2>&1
then pass "commit format: the SKILL.md example passes"; else fail "commit format: the SKILL.md example passes"; fi

# Every example in the commit-message skill's reference must pass too.
ref="$root/.claude/skills/commit-message/REFERENCE.md"
n=$(grep -c '^```$' "$ref"); n=$((n / 2)); bad=0
[ "$n" -gt 0 ] || bad=1
for i in $(seq 1 "$n"); do
  awk -v n="$i" '/^```$/{c++; next} c==2*n-1{print}' "$ref" > "$tmp/ref$i.txt"
  bash "$fmt" "$tmp/ref$i.txt" > /dev/null 2>&1 || bad=1
done
if [ "$bad" = 0 ]; then pass "commit format: all $n commit-message reference examples pass"; else fail "commit format: the commit-message reference examples pass"; fi

finish
