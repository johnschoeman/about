#!/usr/bin/env bash
# Test module: scripts/sync-protected-secrets.sh. Hermetic.
. "$(dirname "$0")/../harness-lib.sh"

secrets="$root/scripts/protected-secrets.json"

# Work on a copy so the repo's files are never changed.
mkdir -p "$tmp/sync/scripts" "$tmp/sync/.claude"
cp "$root/scripts/sync-protected-secrets.sh" "$tmp/sync/scripts/"
cp "$root/.claude/settings.json" "$tmp/sync/.claude/"
jq '.directories += ["~/.config/extra"]' "$secrets" > "$tmp/sync/scripts/protected-secrets.json"
expect "a new protected directory makes the sync check fail" 1 "Stale" -- bash "$tmp/sync/scripts/sync-protected-secrets.sh" --check
bash "$tmp/sync/scripts/sync-protected-secrets.sh"
if bash "$tmp/sync/scripts/sync-protected-secrets.sh" --check 2> /dev/null && grep -q 'Read(~/.config/extra/\*\*)' "$tmp/sync/.claude/settings.json"
then pass "sync adds the new directory and the check passes"; else fail "sync adds the new directory and the check passes"; fi

finish
