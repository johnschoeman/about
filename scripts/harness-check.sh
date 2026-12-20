#!/usr/bin/env bash
# Checks for the agent harness (openspec/specs/agent-harness).
# Usage: scripts/harness-check.sh [--machine] [--live] [module...]
#
# Modules (scripts/checks/<module>.sh): format, installer, ruleset, secrets.
# A check asserts that existing state agrees with what it must agree with: generated files
# against their source, documented examples against the rules, the installed harness against
# the repo, the ruleset file against GitHub. A failing check means something drifted.
# Default: hermetic checks only. They pass on a fresh checkout and in CI.
#   --machine  also check this machine: the installed harness copy and credential file modes
#   --live     also call the unauthenticated GitHub API to compare the ruleset on main
# For behavior, see scripts/harness-test.sh.
set -u

dir=$(cd "$(dirname "$0")" && pwd)
. "$dir/harness-lib.sh"
command -v jq > /dev/null || { echo "jq is required." >&2; exit 2; }

args=()
for arg in "$@"; do
  case "$arg" in
    --machine) export HARNESS_MACHINE=1 ;;
    --live) export HARNESS_LIVE=1 ;;
    -*) echo "Unknown option: $arg" >&2; exit 2 ;;
    *) args+=("$arg") ;;
  esac
done
parse_modules "$dir/checks" "${args[@]+"${args[@]}"}" || exit 2
run_modules "$dir/checks" "${modules[@]}"
