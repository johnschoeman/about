#!/usr/bin/env bash
# Install the agent harness for Multica daemon runs.
# Usage: scripts/install-agent-harness.sh [--print-args]
#
# Copies the git hook to ~/.config/agent-harness/ and writes mika-settings.json there:
# the repo's deny rules, the hook registered by absolute path and the sandbox block from
# scripts/agent-sandbox.json. Daemon runs start
# outside the checkout, so they do not load .claude/settings.json. Pass the file with
# `multica agent update <agent> --custom-args "$(scripts/install-agent-harness.sh --print-args)"`.
# Override the target with AGENT_HARNESS_DIR.
set -eu

root=$(cd "$(dirname "$0")/.." && pwd)
dir="${AGENT_HARNESS_DIR:-$HOME/.config/agent-harness}"
settings="$dir/mika-settings.json"

if [ "${1:-}" = --print-args ]; then
  jq -cn --arg f "$settings" '["--settings", $f]'
  exit 0
fi

mkdir -p "$dir"
install -m 755 "$root/.claude/hooks/block-dangerous-git.sh" "$dir/block-dangerous-git.sh"
jq --arg cmd "bash $dir/block-dangerous-git.sh" --slurpfile sb "$root/scripts/agent-sandbox.json" '
  { permissions: { deny: .permissions.deny },
    hooks: { PreToolUse: [ { matcher: "Bash", hooks: [ { type: "command", command: $cmd } ] } ] } }
  + $sb[0]
' "$root/.claude/settings.json" > "$settings.tmp"
mv "$settings.tmp" "$settings"
chmod 644 "$settings"

echo "Installed to $dir"
echo "Apply to Mika: multica agent update <agent-id> --custom-args '$(bash "$0" --print-args)'"
