#!/usr/bin/env bash
# Test module: the commit message format script (agent-harness/commit-format.sh). Hermetic.
. "$(dirname "$0")/../lib.sh"

fmt="$root/agent-harness/commit-format.sh"
# fmt_ok <name> <message>: the format script accepts it. fmt_bad <name> <needle> <message>: it refuses with needle.
fmt_ok() {
  local name=$1 message=$2
  printf '%s\n' "$message" > "$tmp/m.txt"
  if bash "$fmt" "$tmp/m.txt" > /dev/null 2>&1; then pass "commit format: $name"; else fail "commit format: $name"; fi
}
fmt_bad() {
  local name=$1 needle=$2 message=$3 out code
  printf '%s\n' "$message" > "$tmp/m.txt"
  out=$(bash "$fmt" "$tmp/m.txt" 2>&1) && code=0 || code=$?
  if [[ "$code" = 1 ]] && [[ "$out" == *"$needle"* ]]; then pass "commit format: $name"; else fail "commit format: $name (exit $code)"; fi
}
fmt_ok "accepts the repo format" "$good"
fmt_ok "accepts a trailer after the bullets" "$good"$'\n\nCo-Authored-By: Claude <noreply@anthropic.com>'
fmt_bad "refuses a type prefix" "type prefix" $'chore: add a thing\n\nWhy:\n\nx\n\nThis commit:\n\n- y'
fmt_bad "refuses a long title" "limit is 50" $'Add a thing with a title that is far too long to read\n\nWhy:\n\nx\n\nThis commit:\n\n- y'
fmt_bad "refuses a title-only message" "Why:" "Add a thing"
fmt_bad "refuses a missing This commit section" "This commit:" $'Add a thing\n\nWhy:\n\nx'
fmt_bad "refuses a long body line" "limit is 72" "$good"$'\n- '"$(printf 'x%.0s' $(seq 1 80))"

finish
