#!/usr/bin/env bash
# Deterministic checks for the agent harness (openspec/specs/agent-harness).
# Usage: scripts/harness-check.sh [--machine] [--live] [module...]
#
# Modules (scripts/checks/<module>.sh): hook, wrapper, secrets, installer, format, ruleset.
# Default: every module, hermetic checks only. They need no credentials, network or installed
# files and never push, so they pass on a fresh checkout and in CI.
#   --machine  also check this machine: the installed harness copy and credential file modes
#   --live     also call the unauthenticated GitHub API to compare the ruleset on main
# Prints PASS, FAIL or SKIP per check and exits 1 when any module has a FAIL.
set -u

root=$(cd "$(dirname "$0")/.." && pwd)
modules=()
for arg in "$@"; do
  case "$arg" in
    --machine) export HARNESS_MACHINE=1 ;;
    --live) export HARNESS_LIVE=1 ;;
    -*) echo "Unknown option: $arg" >&2; exit 2 ;;
    *)
      [ -f "$root/scripts/checks/$arg.sh" ] || { echo "Unknown module: $arg" >&2; exit 2; }
      modules+=("$arg")
      ;;
  esac
done
[ ${#modules[@]} -gt 0 ] || modules=(hook wrapper secrets installer format ruleset)

command -v jq > /dev/null || { echo "jq is required." >&2; exit 2; }

failed=()
for m in "${modules[@]}"; do
  echo "== $m"
  bash "$root/scripts/checks/$m.sh" || failed+=("$m")
done

echo
if [ ${#failed[@]} -eq 0 ]; then
  echo "All checks passed."
else
  echo "Failed modules: ${failed[*]}"
  exit 1
fi
