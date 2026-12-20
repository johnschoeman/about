#!/usr/bin/env bash
# Module: protected secrets (scripts/protected-secrets.json, scripts/sync-protected-secrets.sh).
# Hermetic. --machine adds the mode check on the real credential files.
. "$(dirname "$0")/lib.sh"

secrets="$root/scripts/protected-secrets.json"
if bash "$root/scripts/sync-protected-secrets.sh" --check 2> /dev/null
then pass "repo deny rules match the protected-secrets list"; else fail "repo deny rules match the protected-secrets list (run scripts/sync-protected-secrets.sh)"; fi

mkdir -p "$tmp/sync/scripts" "$tmp/sync/.claude"
cp "$root/scripts/sync-protected-secrets.sh" "$tmp/sync/scripts/"
cp "$root/.claude/settings.json" "$tmp/sync/.claude/"
jq '.directories += ["~/.config/extra"]' "$secrets" > "$tmp/sync/scripts/protected-secrets.json"
expect "a new protected directory makes the sync check fail" 1 "Stale" -- bash "$tmp/sync/scripts/sync-protected-secrets.sh" --check
bash "$tmp/sync/scripts/sync-protected-secrets.sh"
if bash "$tmp/sync/scripts/sync-protected-secrets.sh" --check 2> /dev/null && grep -q 'Read(~/.config/extra/\*\*)' "$tmp/sync/.claude/settings.json"
then pass "sync adds the new directory and the check passes"; else fail "sync adds the new directory and the check passes"; fi

while read -r d; do
  if jq -e --arg r "Read($d/**)" '.permissions.deny | index($r)' "$root/.claude/settings.json" > /dev/null 2>&1
  then pass "deny Read $d"; else fail "deny Read $d"; fi
done < <(jq -r '.directories[]' "$secrets")

if machine_checks; then
  for f in github.env netlify.env; do
    p="$HOME/.config/agent-secrets/$f"
    if [ ! -f "$p" ]; then skip "$f mode (file absent)"
    elif [ "$(stat -c %a "$p")" = 600 ]; then pass "$f mode 600"; else fail "$f mode 600"; fi
  done
else
  skip "credential file modes (run with --machine)"
fi

finish
