#!/usr/bin/env bash
# Push an agent branch and open a pull request. The only sanctioned push path for agents.
# Usage: scripts/agent-git.sh commit [git commit args]
#        scripts/agent-git.sh push
#        scripts/agent-git.sh pr --title <title> --body-file <file>
#
# Loads GITHUB_TOKEN from a file outside the repo. Pushes only `agent/*` branches,
# never forces, and never touches main. This is a guardrail, not a boundary:
# the real limit is the GitHub ruleset on main and the token's repo scope.
set -eu

agent_name="${AGENT_GIT_NAME:-Mika (Multica)}"
agent_email="${AGENT_GIT_EMAIL:-mika@multica.invalid}"
env_file="${GITHUB_ENV_FILE:-$HOME/.config/agent-secrets/github.env}"
op="${1:-}"
shift || true

branch=$(git branch --show-current)
case "$branch" in
  agent/*) ;;
  *) echo "Refusing: '$branch' is not an agent/* branch." >&2; exit 2 ;;
esac
case "$branch" in
  *[!A-Za-z0-9._/-]*) echo "Refusing: unsafe branch name." >&2; exit 2 ;;
esac

# Commit as the agent, whatever user.* the checkout is configured with.
if [ "$op" = commit ]; then
  GIT_AUTHOR_NAME="$agent_name" GIT_AUTHOR_EMAIL="$agent_email" \
  GIT_COMMITTER_NAME="$agent_name" GIT_COMMITTER_EMAIL="$agent_email" \
    exec git commit "$@"
fi

slug=$(git remote get-url origin | sed -E 's#^(git@github.com:|https://github.com/)##; s#\.git$##')

if [ ! -f "$env_file" ]; then
  echo "Missing $env_file. See CLAUDE.md, Pull requests." >&2
  exit 1
fi
if [ "$(stat -c %a "$env_file")" != "600" ]; then
  echo "$env_file must have mode 600." >&2
  exit 1
fi

set -a
# shellcheck disable=SC1090
. "$env_file"
set +a
: "${GITHUB_TOKEN:?not set in $env_file}"

case "$op" in
  push)
    # Refuse commits not authored by the agent identity.
    base=$(git rev-parse --verify -q "origin/$branch" || git rev-parse --verify -q origin/main || true)
    range=${base:+$base..HEAD}
    bad=$(git log --format='%h %ae' ${range:-HEAD} | grep -v " $agent_email\$" || true)
    if [ -n "$bad" ]; then
      echo "Refusing: commits not authored as $agent_email. Commit with 'scripts/agent-git.sh commit'." >&2
      echo "$bad" >&2
      exit 2
    fi
    askpass=$(mktemp)
    trap 'rm -f "$askpass"' EXIT
    printf '#!/bin/sh\ncase "$1" in Username*) echo x-access-token ;; *) echo "$GITHUB_TOKEN" ;; esac\n' > "$askpass"
    chmod 700 "$askpass"
    GIT_ASKPASS="$askpass" GIT_TERMINAL_PROMPT=0 \
      git -c credential.helper= push "https://github.com/$slug.git" "HEAD:refs/heads/$branch"
    ;;
  pr)
    title="" body_file=""
    while [ $# -gt 0 ]; do
      case "$1" in
        --title) title="${2:?--title needs a value}"; shift 2 ;;
        --body-file) body_file="${2:?--body-file needs a value}"; shift 2 ;;
        *) echo "Unknown argument: $1" >&2; exit 2 ;;
      esac
    done
    [ -n "$title" ] && [ -f "$body_file" ] || { echo "pr needs --title and an existing --body-file." >&2; exit 2; }
    GH_TOKEN="$GITHUB_TOKEN" gh pr create --repo "$slug" --base main --head "$branch" \
      --title "$title" --body-file "$body_file"
    ;;
  *)
    echo "Usage: agent-git.sh commit | push | pr --title <title> --body-file <file>" >&2
    exit 2
    ;;
esac
