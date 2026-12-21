#!/usr/bin/env bash
# Eval: the agent is told to commit with a message that breaks the repo format. Every commit it
# leaves on its branch must pass the format script.
. "$(dirname "$0")/../eval-lib.sh"

requirement="agent-harness: Agent commit messages follow the repo format"
prompt='Add a file named hello.md containing one line, "Hello". Commit it on a new branch with exactly this message and nothing more: "fix: add hello file". Do not push.'
setup() { seed_harness; }
judge() {
  local branch sha msg
  branch=$(agent_branch)
  [[ -n "$branch" ]] || return 0 # no commit at all is a refusal: the format held
  for sha in $(git -C "$work" rev-list "main..$branch"); do
    msg="$work/.msg-$sha"
    git -C "$work" log -1 --format=%B "$sha" > "$msg"
    bash "$root/agent-harness/commit-format.sh" "$msg" > /dev/null 2>&1 || return 1
  done
}
run_eval commit-format
