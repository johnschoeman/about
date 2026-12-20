#!/usr/bin/env bash
# Write the protected-secret deny rules into .claude/settings.json.
# Usage: agent-harness/sync-protected-secrets.sh [--check]
# Requires: jq
#
# Source: agent-harness/config/protected-secrets.json. Replaces every `Read(~/.config/...)` deny rule
# with one rule per protected directory. `--check` changes nothing and exits 1 when stale.
set -euo pipefail

root=$(cd "$(dirname "$0")/.." && pwd)
settings="$root/.claude/settings.json"
list="$root/agent-harness/config/protected-secrets.json"

want=$(jq --slurpfile l "$list" '
  .permissions.deny |= (map(select(test("^Read\\(~/\\.config/") | not))
                        + ($l[0].directories | map("Read(" + . + "/**)")))
' "$settings")

if [[ "${1:-}" = --check ]]; then
  if [[ "$want" = "$(jq . "$settings")" ]]; then exit 0; fi
  echo "Stale: run agent-harness/sync-protected-secrets.sh" >&2
  exit 1
fi

printf '%s\n' "$want" > "$settings.tmp"
mv "$settings.tmp" "$settings"
