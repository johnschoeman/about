#!/usr/bin/env bash
# Check module: the installed daemon harness. Machine tier only: it compares
# ~/.config/agent-harness with what the repo would install.
. "$(dirname "$0")/../harness-lib.sh"

if machine_checks; then
  live="$HOME/.config/agent-harness"
  if [ ! -f "$live/mika-settings.json" ]; then
    fail "harness installed (run scripts/install-agent-harness.sh)"
  elif cmp -s "$root/.claude/hooks/block-dangerous-git.sh" "$live/block-dangerous-git.sh" \
    && [ "$(jq -S . "$live/mika-settings.json")" = "$(AGENT_HARNESS_DIR="$live" bash "$root/scripts/install-agent-harness.sh" --print-settings | jq -S .)" ]
  then pass "installed harness matches the repo"
  else fail "installed harness matches the repo (rerun scripts/install-agent-harness.sh)"; fi
else
  skip "installed harness matches the repo (run with --machine)"
fi

finish
