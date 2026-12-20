#!/usr/bin/env bash
# Write the protected-secret deny rules into .claude/settings.json.
# Usage: scripts/sync-protected-secrets.sh [--check]
#
# Source: scripts/protected-secrets.json. Replaces every `Read(~/.config/...)` deny rule
# with one rule per protected directory. `--check` changes nothing and exits 1 when stale.
set -eu

root=$(cd "$(dirname "$0")/.." && pwd)
settings="$root/.claude/settings.json"
list="$root/scripts/protected-secrets.json"

want=$(jq --slurpfile l "$list" '
  .permissions.deny |= (map(select(test("^Read\\(~/\\.config/") | not))
                        + ($l[0].directories | map("Read(" + . + "/**)")))
' "$settings")

if [ "${1:-}" = --check ]; then
  if [ "$want" = "$(jq . "$settings")" ]; then exit 0; fi
  echo "Stale: run scripts/sync-protected-secrets.sh" >&2
  exit 1
fi

printf '%s\n' "$want" > "$settings.tmp"
mv "$settings.tmp" "$settings"
