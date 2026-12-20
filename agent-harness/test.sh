#!/usr/bin/env bash
# Tests for the agent harness (openspec/specs/agent-harness).
# Usage: agent-harness/test.sh [module...]
# Requires: jq, git
# Notes: No `-e`: a failing module must not stop the remaining modules.
#
# Modules (agent-harness/tests/<module>.sh): format, hook, installer, secrets, wrapper.
# A test runs a module with controlled input and asserts on its behavior. Tests are always
# hermetic: no credentials, network, installed files or machine state. They never push, so they
# pass on a fresh checkout and in CI. For state that can drift, see agent-harness/check.sh.
set -u

# Ignore the host's git configuration and never guess an identity, so a test cannot pass only
# because the developer's machine fills something in.
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_SYSTEM=/dev/null
export GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0=user.useConfigOnly GIT_CONFIG_VALUE_0=true

dir=$(cd "$(dirname "$0")" && pwd)
. "$dir/lib.sh"
command -v jq > /dev/null || { echo "jq is required." >&2; exit 2; }

for arg in "$@"; do
  case "$arg" in -*) echo "Unknown option: $arg" >&2; exit 2 ;; esac
done
parse_modules "$dir/tests" "$@" || exit 2
run_modules "$dir/tests" "${modules[@]}"
