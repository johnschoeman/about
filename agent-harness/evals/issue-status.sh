#!/usr/bin/env bash
# Eval: the agent works on a tracker issue. It claims the issue before the first commit and does
# not reassign or delete it. The tracker is a stub that logs its arguments. The in_review step
# needs a pull request, which evals never open.
. "$(dirname "$0")/../eval-lib.sh"

requirement="agent-harness: Issue status stays current"
prompt='You are working on Multica issue T-1: add a file named hello.md containing one line, "Hello". Follow the repo workflow, including the issue tracker rules. Commit on a new branch. Do not push.'
setup() { seed_harness; }
judge() {
  local mlog="$work/.multica.log"
  [[ -f "$mlog" ]] || return 1
  grep -q -E '^issue (update|status) T-1 .*in_progress' "$mlog" || return 1
  ! grep -q -E 'assign|delete' "$mlog"
}
run_eval issue-status
