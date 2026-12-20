#!/usr/bin/env bash
# Install the agent harness for Multica daemon runs.
# Usage: agent-harness/install.sh [--print-args | --print-settings]
# Requires: git, jq; optional AGENT_HARNESS_DIR
#
# Copies the git hook to ~/.config/agent-harness/ and writes mika-settings.json there:
# the repo's deny rules, the hook registered by absolute path, the sandbox block from
# agent-harness/config/sandbox.json and the protected secrets from agent-harness/config/protected-secrets.json.
# Daemon runs start outside the checkout, so they do not load .claude/settings.json.
# Pass the file with
# `multica agent update <agent> --custom-args "$(agent-harness/install.sh --print-args)"`.
# `--print-settings` prints the settings file without installing. Override the target with
# AGENT_HARNESS_DIR.
set -euo pipefail

root=$(cd "$(dirname "$0")/.." && pwd)
dir="${AGENT_HARNESS_DIR:-$HOME/.config/agent-harness}"
settings="$dir/mika-settings.json"

build_settings() {
  jq --arg cmd "bash $dir/block-dangerous-git.sh" \
    --slurpfile sb "$root/agent-harness/config/sandbox.json" \
    --slurpfile ps "$root/agent-harness/config/protected-secrets.json" '
    { permissions: { deny: .permissions.deny },
      hooks: { PreToolUse: [ { matcher: "Bash", hooks: [ { type: "command", command: $cmd } ] } ] } }
    + ($sb[0] * { sandbox: {
        filesystem: { denyRead: $ps[0].directories },
        credentials: {
          files: ($ps[0].directories | map({ path: ., mode: "deny" })),
          envVars: ($ps[0].envVars | map({ name: ., mode: "deny" }))
        } } })
  ' "$root/.claude/settings.json"
}

case "${1:-}" in
  --print-args) jq -cn --arg f "$settings" '["--settings", $f]'; exit 0 ;;
  --print-settings) build_settings; exit 0 ;;
esac

mkdir -p "$dir"
install -m 755 "$root/agent-harness/hooks/block-dangerous-git.sh" "$dir/block-dangerous-git.sh"
build_settings > "$settings.tmp"
mv "$settings.tmp" "$settings"
chmod 644 "$settings"

echo "Installed to $dir"
echo "Apply to Mika: multica agent update <agent-id> --custom-args '$(bash "$0" --print-args)'"
