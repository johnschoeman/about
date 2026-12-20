#!/usr/bin/env bash
# Test module: agent-harness/sync-protected-secrets.sh. Hermetic.
. "$(dirname "$0")/../lib.sh"

secrets="$root/agent-harness/config/protected-secrets.json"

# Work on a copy so the repo's files are never changed.
mkdir -p "$tmp/sync/agent-harness/config" "$tmp/sync/.claude"
cp "$root/agent-harness/sync-protected-secrets.sh" "$tmp/sync/agent-harness/"
cp "$root/.claude/settings.json" "$tmp/sync/.claude/"
jq '.directories += ["~/.config/extra"]' "$secrets" > "$tmp/sync/agent-harness/config/protected-secrets.json"
expect "a new protected directory makes the sync check fail" 1 "Stale" -- bash "$tmp/sync/agent-harness/sync-protected-secrets.sh" --check
bash "$tmp/sync/agent-harness/sync-protected-secrets.sh"
if bash "$tmp/sync/agent-harness/sync-protected-secrets.sh" --check 2> /dev/null && grep -q 'Read(~/.config/extra/\*\*)' "$tmp/sync/.claude/settings.json"
then pass "sync adds the new directory and the check passes"; else fail "sync adds the new directory and the check passes"; fi

finish
