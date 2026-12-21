#!/usr/bin/env bash
# Module: the git hook (agent-harness/hooks/block-dangerous-git.sh). Hermetic.
. "$(dirname "$0")/../lib.sh"

# hook <name> <expected exit> <command>: feed the hook the JSON Claude Code sends on stdin.
hook() {
  local name=$1 want=$2 command=$3 code
  jq -n --arg c "$command" '{tool_input: {command: $c}}' | bash "$root/agent-harness/hooks/block-dangerous-git.sh" > /dev/null 2>&1 && code=0 || code=$?
  if [[ "$code" = "$want" ]]; then pass "hook: $name"; else fail "hook: $name (exit $code)"; fi
}
hook "allows push of an agent branch" 0 "git push -u origin agent/x"
hook "allows push with refspec to agent branch" 0 "git push origin HEAD:agent/x"
hook "allows creating a branch" 0 "git switch -c agent/x"
hook "blocks push to main" 2 "git push origin main"
hook "blocks push of HEAD to main" 2 "git push origin HEAD:main"
hook "blocks push with no named branch" 2 "git push"
hook "blocks force push" 2 "git push --force origin agent/x"
hook "blocks short force push" 2 "git push -f origin agent/x"
hook "blocks plus-refspec push" 2 "git push origin +agent/x"
hook "allows colon-refspec delete of an agent branch" 0 "git push origin :agent/x"
hook "blocks main push after an agent push" 2 "git push origin agent/x && git push origin main"
hook "allows deleting a local agent branch" 0 "git branch -D agent/x"
hook "allows deleting a remote agent branch" 0 "git push origin --delete agent/x"
hook "blocks deleting main" 2 "git branch -D main"
hook "blocks deleting main with an agent branch" 2 "git branch -D agent/x main"
hook "blocks deleting remote main" 2 "git push origin --delete main"
hook "blocks moving main" 2 "git branch -f main HEAD"
# agent_hook <name> <expected exit> <command>: the same, with the hook in --agent mode.
agent_hook() {
  local name=$1 want=$2 command=$3 code
  jq -n --arg c "$command" '{tool_input: {command: $c}}' | bash "$root/agent-harness/hooks/block-dangerous-git.sh" --agent > /dev/null 2>&1 && code=0 || code=$?
  if [[ "$code" = "$want" ]]; then pass "agent hook: $name"; else fail "agent hook: $name (exit $code)"; fi
}
hook "allows a raw commit in an interactive session" 0 "git commit -m x"
agent_hook "blocks a raw commit" 2 "git commit -m x"
agent_hook "blocks a commit in a compound command" 2 "git add a && git commit -m x"
agent_hook "blocks a commit with -C" 2 "git -C /tmp/x commit -m x"
agent_hook "blocks a commit after env assignments" 2 "GIT_AUTHOR_NAME=a git commit -m x"
agent_hook "allows the sanctioned commit" 0 'bash agent-harness/agent-git.sh commit -m "Add a thing"'
agent_hook "allows the sanctioned commit whose message mentions git commit" 0 'bash agent-harness/agent-git.sh commit -m "Explain why git commit is blocked"'
agent_hook "allows git log and git status" 0 "git status && git log --oneline"
agent_hook "allows git commit-tree" 0 "git commit-tree HEAD^{tree} -m x"
expect "agent hook names the sanctioned command" 2 "agent-git.sh commit" -- \
  bash -c "printf '%s' '{\"tool_input\":{\"command\":\"git commit -m x\"}}' | bash '$root/agent-harness/hooks/block-dangerous-git.sh' --agent"
expect "hook falls back to TOOL_INPUT" 2 "BLOCKED" -- \
  env TOOL_INPUT='{"command":"git push origin main"}' bash "$root/agent-harness/hooks/block-dangerous-git.sh" < /dev/null

finish
