#!/usr/bin/env bash
# Check module: documented commit message examples agree with the format script. Hermetic.
. "$(dirname "$0")/../lib.sh"

fmt="$root/agent-harness/commit-format.sh"

# The worked example in the agent-git skill must pass the format script.
awk '/^Example:/{f=1} f&&/^```/{n++; next} f&&n==1{print} n==2{exit}' "$root/.claude/skills/agent-git/SKILL.md" > "$tmp/example.txt"
if [[ -s "$tmp/example.txt" ]] && bash "$fmt" "$tmp/example.txt" > /dev/null 2>&1
then pass "the agent-git SKILL.md example passes the format script"; else fail "the agent-git SKILL.md example passes the format script"; fi

# Every example in the commit-message skill's reference must pass too.
ref="$root/.claude/skills/commit-message/REFERENCE.md"
n=$(grep -c '^```$' "$ref"); n=$((n / 2)); bad=0
[[ "$n" -gt 0 ]] || bad=1
for i in $(seq 1 "$n"); do
  awk -v n="$i" '/^```$/{c++; next} c==2*n-1{print}' "$ref" > "$tmp/ref$i.txt"
  bash "$fmt" "$tmp/ref$i.txt" > /dev/null 2>&1 || bad=1
done
if [[ "$bad" = 0 ]]; then pass "all $n commit-message reference examples pass the format script"; else fail "the commit-message reference examples pass the format script"; fi

finish
