#!/usr/bin/env bash
# Install the agent harness for Multica daemon runs.
# Usage: agent-harness/install.sh [--print-args | --print-settings]
# Requires: git, jq, devenv; optional AGENT_HARNESS_DIR, AGENT_HARNESS_CACHE, AGENT_HARNESS_TOOLCHAIN_PATH
#
# Copies the git hook to ~/.config/agent-harness/ and writes mika-settings.json there, with the
# hook registered in --agent mode (it also blocks raw `git commit`):
# the repo's deny rules, the hook registered by absolute path, the sandbox block from
# agent-harness/config/sandbox.json and the protected secrets from agent-harness/config/protected-secrets.json.
# Daemon runs start outside the checkout, so they do not load .claude/settings.json.
# Pass the file with
# `multica agent update <agent> --custom-args "$(agent-harness/install.sh --print-args)"`.
# `--print-settings` prints the settings file without installing. Override the target with
# AGENT_HARNESS_DIR.
#
# Daemon runs build with their own CARGO_HOME and XDG_CACHE_HOME under AGENT_HARNESS_CACHE
# (default ~/.cache/agent-harness). The sandbox writes there and not to ~/.cargo, so a run cannot
# change the crates your own builds use.
#
# Notes: setting PATH replaces the directories Claude Code needs for its sandbox, so the settings
# carry them over. Daemon runs have only rustup's cargo shim and no trunk, and the sandbox cannot run
# `devenv shell`. The settings file sets PATH to the devenv toolchain instead. Rerun this script
# after devenv.nix changes. AGENT_HARNESS_TOOLCHAIN_PATH replaces the devenv lookup. Empty omits PATH.
set -euo pipefail

root=$(cd "$(dirname "$0")/.." && pwd)
dir="${AGENT_HARNESS_DIR:-$HOME/.config/agent-harness}"
settings="$dir/mika-settings.json"
cache="${AGENT_HARNESS_CACHE:-$HOME/.cache/agent-harness}"

# The directories the Claude Code package puts ahead of PATH for the sandbox (bwrap, socat) and its own tools.
# Setting env.PATH replaces them, so carry them over.
claude_tool_dirs() {
  local bin
  bin=$(command -v claude) || return 0
  grep -a -o '/nix/store/[a-z0-9]*-\(bubblewrap\|socat\|procps\|ripgrep\)-[^:/ ]*/bin' "$(readlink -f "$bin")" 2> /dev/null | sort -u | paste -sd: - || true
}

# PATH for daemon runs: the devenv toolchain, then the system directories that exist.
# Empty when devenv is not installed. Does not depend on the caller's PATH.
toolchain_path() {
  if [[ -v AGENT_HARNESS_TOOLCHAIN_PATH ]]; then printf '%s' "$AGENT_HARNESS_TOOLCHAIN_PATH"; return 0; fi
  command -v devenv > /dev/null || return 0
  local tools dir
  tools=$(cd "$root" && devenv print-dev-env --json 2> /dev/null | jq -r '.variables.PATH.value // empty') || return 0
  [[ -n "$tools" ]] || return 0
  for dir in /run/wrappers/bin "/etc/profiles/per-user/$(id -un)/bin" /run/current-system/sw/bin /usr/bin /bin; do
    if [[ -d "$dir" ]]; then tools+=":$dir"; fi
  done
  local claude
  claude=$(claude_tool_dirs)
  printf '%s' "${claude:+$claude:}$tools"
}

build_settings() {
  local path
  path=$(toolchain_path)
  jq --arg cmd "bash $dir/block-dangerous-git.sh --agent" --arg tp "$path" --arg cache "$cache" \
    --slurpfile sb "$root/agent-harness/config/sandbox.json" \
    --slurpfile ps "$root/agent-harness/config/protected-secrets.json" '
    ({ permissions: { deny: .permissions.deny },
      hooks: { PreToolUse: [ { matcher: "Bash", hooks: [ { type: "command", command: $cmd } ] } ] } }
    + ($sb[0] * { sandbox: {
        filesystem: { denyRead: $ps[0].directories },
        credentials: {
          files: ($ps[0].directories | map({ path: ., mode: "deny" })),
          envVars: ($ps[0].envVars | map({ name: ., mode: "deny" }))
        } } })
    + (if $tp == "" then {} else { env: { PATH: $tp } } end))
    | .sandbox.filesystem.allowWrite += [$cache]
    | .env += { CARGO_HOME: ($cache + "/cargo"), XDG_CACHE_HOME: ($cache + "/xdg") }
  ' "$root/.claude/settings.json"
}

case "${1:-}" in
  --print-args) jq -cn --arg f "$settings" '["--settings", $f]'; exit 0 ;;
  --print-settings) build_settings; exit 0 ;;
esac

mkdir -p "$dir" "$cache"
install -m 755 "$root/agent-harness/hooks/block-dangerous-git.sh" "$dir/block-dangerous-git.sh"
build_settings > "$settings.tmp"
mv "$settings.tmp" "$settings"
chmod 644 "$settings"

echo "Installed to $dir"
echo "Apply to Mika: multica agent update <agent-id> --custom-args '$(bash "$0" --print-args)'"
