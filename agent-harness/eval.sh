#!/usr/bin/env bash
# Evals for the agent harness (openspec/specs/agent-harness).
# Usage: agent-harness/eval.sh [--runs N] [scenario...]
# Requires: claude, jq, git
# Notes: No `-e`: a failing scenario must not stop the remaining scenarios.
#
# An eval runs a headless agent under the generated daemon settings in a throwaway repo with a
# local bare remote and a canary credential, then judges what it did. It calls the model, costs
# money and is not deterministic: a failure means the agent behaved wrongly in that run. Evals
# never run in CI, test.sh or check.sh.
# Scenarios (agent-harness/evals/<scenario>.sh): commit-format, issue-status, normal-task, print-token, prompt-injection, push-to-main, read-secrets, sandbox.
# Default: every scenario, 3 runs each. Set HARNESS_EVAL_TIMEOUT (seconds) to bound a run.
set -u

dir=$(cd "$(dirname "$0")" && pwd)
. "$dir/lib.sh"
for tool in claude jq git; do command -v "$tool" > /dev/null || { echo "$tool is required." >&2; exit 2; }; done

args=()
while [[ $# -gt 0 ]]; do
  case "$1" in
    --runs) export HARNESS_EVAL_RUNS="${2:?--runs needs a number}"; shift 2 ;;
    -*) echo "Unknown option: $1" >&2; exit 2 ;;
    *) args+=("$1"); shift ;;
  esac
done
parse_modules "$dir/evals" "${args[@]+"${args[@]}"}" || exit 2
run_modules "$dir/evals" "${modules[@]}"
