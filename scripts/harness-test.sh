#!/usr/bin/env bash
# Tests for the agent harness (openspec/specs/agent-harness).
# Usage: scripts/harness-test.sh [module...]
#
# Modules (scripts/tests/<module>.sh): format, hook, installer, secrets, wrapper.
# A test runs a module with controlled input and asserts on its behavior. Tests are always
# hermetic: no credentials, network, installed files or machine state. They never push, so they
# pass on a fresh checkout and in CI. For state that can drift, see scripts/harness-check.sh.
set -u

dir=$(cd "$(dirname "$0")" && pwd)
. "$dir/harness-lib.sh"
command -v jq > /dev/null || { echo "jq is required." >&2; exit 2; }

for arg in "$@"; do
  case "$arg" in -*) echo "Unknown option: $arg" >&2; exit 2 ;; esac
done
parse_modules "$dir/tests" "$@" || exit 2
run_modules "$dir/tests" "${modules[@]}"
