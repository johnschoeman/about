#!/usr/bin/env bash
# Check module: the installed daemon harness. Machine tier only: it compares
# ~/.config/agent-harness with what the repo would install.
. "$(dirname "$0")/../lib.sh"

if machine_checks; then
  live="$HOME/.config/agent-harness"
  if [[ ! -f "$live/mika-settings.json" ]]; then
    fail "harness installed (run agent-harness/install.sh)"
  elif cmp -s "$root/agent-harness/hooks/block-dangerous-git.sh" "$live/block-dangerous-git.sh" \
    && [[ "$(jq -S . "$live/mika-settings.json")" = "$(AGENT_HARNESS_DIR="$live" bash "$root/agent-harness/install.sh" --print-settings | jq -S .)" ]]
  then pass "installed harness matches the repo"
  else fail "installed harness matches the repo (rerun agent-harness/install.sh)"; fi
else
  skip "installed harness matches the repo (run with --machine)"
fi

finish
