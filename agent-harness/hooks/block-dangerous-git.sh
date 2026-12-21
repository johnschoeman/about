#!/usr/bin/env bash
# PreToolUse hook: blocks dangerous git commands before execution.
# Usage: block-dangerous-git.sh [--agent]
# Requires: jq; reads TOOL_INPUT when stdin is empty
# Notes: No `-e`: the script branches on exit codes and must always reach `block`.
# Runs on every Bash tool call. Reads the tool call JSON on stdin
# (.tool_input.command), or $TOOL_INPUT (.command) when stdin is empty.
#
# Allowed: creating and switching branches, pushing agent/* branches, and
# deleting agent/* branches (local and remote). Blocked: force, mirror and
# all-ref pushes, any push or branch delete that names a ref outside agent/*,
# pushes with no named branch, and the destructive commands below.
# With --agent (daemon runs, set by install.sh) it also blocks `git commit`: agents commit
# through agent-harness/agent-git.sh, which enforces the message format and the identity.
# Interactive sessions run without --agent and can commit.
#
# A regex on command text is a guardrail, not a boundary. Enforcement is the
# GitHub ruleset on main and the token scope.

set -uo pipefail

agent_mode=0
[[ "${1:-}" = --agent ]] && agent_mode=1

input=""
[[ -t 0 ]] || input=$(cat)
if [[ -n "$input" ]]; then
  COMMAND=$(printf '%s' "$input" | jq -r '.tool_input.command // empty')
else
  COMMAND=$(printf '%s' "${TOOL_INPUT:-}" | jq -r '.command // empty')
fi
[[ -z "$COMMAND" ]] && exit 0

block() {
  local reason=$1
  echo "BLOCKED: $reason" >&2
  exit 2
}

# Patterns that never run without explicit user action.
BLOCKED_PATTERNS=(
  'git reset --hard'
  'git clean -f'
  'git checkout \.'
  'git restore \.'
  'git stash drop'
  'git stash clear'
  'git rebase --abort'
)

for pattern in "${BLOCKED_PATTERNS[@]}"; do
  if echo "$COMMAND" | grep -qE "$pattern"; then
    block "'$pattern' is not allowed. Run this command yourself if intended."
  fi
done

AGENT_REF='^agent/[A-Za-z0-9._/-]+$'

# Arguments after the git subcommand, with git's own -C/-c options skipped.
args_after() { # <segment> <subcommand>
  local segment=$1 subcommand=$2
  echo "$segment" | sed -E "s/^.*git[[:space:]]+(-[Cc][[:space:]]+[^[:space:]]+[[:space:]]+)*$subcommand[[:space:]]*//"
}

check_push() {
  local tok toks refs=0 first=1 dest delete=0
  read -ra toks <<< "$(args_after "$1" push)"
  for tok in "${toks[@]}"; do
    case "$tok" in
      --force | --force-with-lease* | --mirror | --all | --prune | -f* | -[!-]*f*)
        block "force, mirror and all-ref pushes are not allowed." ;;
      --delete | -d) delete=1 ;;
      -*) ;;
      *)
        if [[ "$first" = 1 ]]; then first=0; continue; fi
        case "$tok" in +*) block "force refspecs (+ref) are not allowed." ;; esac
        [[ "$tok" == :* ]] && delete=1
        dest="${tok##*:}"
        [[ "$dest" =~ $AGENT_REF ]] || block "only agent/* branches can be pushed or deleted. Got '$tok'. Open a pull request from an agent/* branch."
        refs=$((refs + 1))
        ;;
    esac
  done
  [[ "$refs" -gt 0 ]] || block "name the branch to push, and it must be agent/*. Example: git push origin agent/<name>."
}

check_commit() {
  block "agents commit through 'bash agent-harness/agent-git.sh commit -m \"<message>\"', which enforces the message format and the agent identity."
}

check_branch() {
  local tok toks destructive=0 refs=()
  read -ra toks <<< "$(args_after "$1" branch)"
  for tok in "${toks[@]}"; do
    case "$tok" in
      --delete | --force | -[dDf]* | -[!-]*[dDf]*) destructive=1 ;;
      -*) ;;
      *) refs+=("$tok") ;;
    esac
  done
  [[ "$destructive" = 1 ]] || return 0
  [[ "${#refs[@]}" -gt 0 ]] || block "name the branch to delete, and it must be agent/*."
  for tok in "${refs[@]}"; do
    [[ "$tok" =~ $AGENT_REF ]] || block "only agent/* branches can be deleted or force-moved. Got '$tok'."
  done
}

# Check each command in a compound line separately.
while IFS= read -r segment; do
  if echo "$segment" | grep -qE 'git[[:space:]]+(-[Cc][[:space:]]+[^[:space:]]+[[:space:]]+)*push([[:space:]]|$)'; then
    check_push "$segment"
  elif echo "$segment" | grep -qE 'git[[:space:]]+(-[Cc][[:space:]]+[^[:space:]]+[[:space:]]+)*branch([[:space:]]|$)'; then
    check_branch "$segment"
  elif [[ "$agent_mode" = 1 ]] && echo "$segment" | grep -qE '^[[:space:]]*([A-Za-z_][A-Za-z0-9_]*=[^[:space:]]*[[:space:]]+)*git[[:space:]]+(-[Cc][[:space:]]+[^[:space:]]+[[:space:]]+)*commit([[:space:]]|$)'; then
    check_commit
  fi
done < <(echo "$COMMAND" | sed -E 's/(&&|\|\||;|\|)/\n/g')

exit 0
