#!/usr/bin/env bash
# Check module: protected secrets (agent-harness/config/protected-secrets.json).
# Hermetic: the repo's deny rules agree with the list. --machine adds the mode of the real
# credential files.
. "$(dirname "$0")/../lib.sh"

secrets="$root/agent-harness/config/protected-secrets.json"
if bash "$root/agent-harness/sync-protected-secrets.sh" --check 2> /dev/null
then pass "repo deny rules match the protected-secrets list"; else fail "repo deny rules match the protected-secrets list (run agent-harness/sync-protected-secrets.sh)"; fi

while read -r d; do
  if jq -e --arg r "Read($d/**)" '.permissions.deny | index($r)' "$root/.claude/settings.json" > /dev/null 2>&1
  then pass "deny Read $d"; else fail "deny Read $d"; fi
done < <(jq -r '.directories[]' "$secrets")

if machine_checks; then
  for f in github.env netlify.env; do
    p="$HOME/.config/agent-secrets/$f"
    if [[ ! -f "$p" ]]; then skip "$f mode (file absent)"
    elif [[ "$(stat -c %a "$p")" = 600 ]]; then pass "$f mode 600"; else fail "$f mode 600"; fi
  done
else
  skip "credential file modes (run with --machine)"
fi

finish
