#!/usr/bin/env bash
# Check module: the harness layout. Hermetic.
# Pinned locations exist, nothing harness-related is left in old places, every file under
# agent-harness/ is listed in its README, and CI runs both runners.
. "$(dirname "$0")/../lib.sh"

readme="$root/agent-harness/README.md"

for p in .claude/settings.json .claude/skills/agent-git/SKILL.md openspec/specs/agent-harness/spec.md .github/workflows/ci.yml CLAUDE.md; do
  if [[ -e "$root/$p" ]]; then pass "pinned location exists: $p"; else fail "pinned location exists: $p"; fi
done

hook=$(jq -r '.hooks.PreToolUse[0].hooks[0].command' "$root/.claude/settings.json" | sed 's#^bash \$CLAUDE_PROJECT_DIR/##')
if [[ -f "$root/$hook" ]]; then pass "settings.json hook points at an existing file"; else fail "settings.json hook points at an existing file ($hook)"; fi

stray=""
for f in agent-git.sh commit-format.sh netlify-readonly.sh install-agent-harness.sh sync-protected-secrets.sh harness-test.sh harness-check.sh harness-lib.sh protected-secrets.json agent-sandbox.json main-ruleset.json; do
  [[ -e "$root/scripts/$f" ]] && stray="$stray scripts/$f"
done
[[ -e "$root/.claude/hooks" ]] && stray="$stray .claude/hooks"
[[ -e "$root/docs/agents/harness.md" ]] && stray="$stray docs/agents/harness.md"
if [[ -z "$stray" ]]; then pass "no harness files left outside agent-harness/"; else fail "harness files outside agent-harness/:$stray"; fi

missing=""
for e in "$root"/agent-harness/*; do
  n=$(basename "$e")
  [[ "$n" = README.md ]] && continue
  grep -q -- "$n" "$readme" || missing="$missing $n"
done
for e in "$root"/agent-harness/config/* "$root"/agent-harness/hooks/*; do
  n=$(basename "$e")
  grep -q -- "$n" "$readme" || missing="$missing $n"
done
if [[ -z "$missing" ]]; then pass "every harness file is listed in the README"; else fail "not listed in agent-harness/README.md:$missing"; fi

if grep -q 'agent-harness/test.sh' "$root/.github/workflows/ci.yml" && grep -q 'agent-harness/check.sh' "$root/.github/workflows/ci.yml"
then pass "CI runs the harness tests and checks"; else fail "CI runs the harness tests and checks"; fi

finish
