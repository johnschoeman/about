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
bot_email="283917807+multica-ai[bot]@users.noreply.github.com"
fallback_email="mika@multica.invalid"
# Space-separated emails the push guard accepts as agent-authored.
agent_emails="${AGENT_GIT_EMAILS:-$bot_email $fallback_email}"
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

# Refuse commits not authored by an accepted agent email.
# Compares against origin/<branch>, falling back to origin/main for a new branch.
guard() {
  local base range bad
  base=$(git rev-parse --verify -q "origin/$branch" || git rev-parse --verify -q origin/main || true)
  range=${base:+$base..HEAD}
  # shellcheck disable=SC2086
  bad=$(git log --format='%h %ae' ${range:-HEAD} | awk -v list="$agent_emails" \
    'BEGIN { n = split(list, a, " "); for (i = 1; i <= n; i++) ok[a[i]] = 1 } !($2 in ok)')
  if [ -n "$bad" ]; then
    echo "Refusing: commits not authored as an agent email ($agent_emails). Commit with 'scripts/agent-git.sh commit'." >&2
    echo "$bad" >&2
    exit 2
  fi
}

# Refuse commit messages outside the repo format. Reads the message from -m/--message (repeatable)
# or -F/--file, as git does. Format: .claude/skills/agent-git/SKILL.md.
validate_message() {
  local msg="" file="" have=0 skip=0 a
  while [ $# -gt 0 ]; do
    a=$1; shift
    case "$a" in
      -m | --message) msg+="${msg:+$'\n\n'}${1:-}"; have=1; shift || true ;;
      --message=*) msg+="${msg:+$'\n\n'}${a#--message=}"; have=1 ;;
      -F | --file) file=${1:-}; have=1; shift || true ;;
      --file=*) file=${a#--file=}; have=1 ;;
      --no-edit | -C | --reuse-message | -c) skip=1 ;;
    esac
  done
  [ "$skip" = 1 ] && return 0
  if [ "$have" = 0 ]; then
    echo "Refusing: pass the message with -m or -F." >&2
    return 1
  fi
  if [ -n "$file" ]; then
    [ "$file" != - ] && [ -f "$file" ] || { echo "Refusing: message file '$file' not found (stdin is not supported)." >&2; return 1; }
    msg=$(cat "$file")
  fi
  printf '%s\n' "$msg" | awk '
    function fail(m) { print "Refusing: " m > "/dev/stderr"; bad = 1 }
    { line[NR] = $0 }
    END {
      title = line[1]
      if (title == "") fail("empty title.")
      if (length(title) > 50) fail("title is " length(title) " characters, the limit is 50.")
      if (title ~ /^[A-Za-z]+(\([^)]*\))?!?: /) fail("title has a type prefix (e.g. \"chore:\"). Use a plain imperative summary.")
      if (NR > 1 && line[2] != "") fail("line 2 must be blank.")
      why = 0; tc = 0
      for (i = 2; i <= NR; i++) {
        l = line[i]
        if (l == "Why:") why = i
        else if (l == "This commit:") tc = i
        if (length(l) > 72 && l !~ /^(Co-Authored-By|Signed-off-by|AI-Generated-By):/) fail("line " i " is " length(l) " characters, the limit is 72.")
      }
      if (!why) fail("missing a \"Why:\" line.")
      if (!tc) fail("missing a \"This commit:\" line.")
      if (why && tc && why > tc) fail("\"Why:\" must come before \"This commit:\".")
      if (why && tc && why < tc) {
        n = 0
        for (i = why + 1; i < tc; i++) if (line[i] != "") n++
        if (!n) fail("\"Why:\" has no text.")
      }
      if (tc) {
        n = 0
        for (i = tc + 1; i <= NR; i++) if (line[i] != "" && line[i] !~ /^(Co-Authored-By|Signed-off-by|AI-Generated-By):/) n++
        if (!n) fail("\"This commit:\" has no bullets.")
      }
      if (bad) { print "Format: see .claude/skills/agent-git/SKILL.md" > "/dev/stderr"; exit 1 }
    }'
}

# Commit as the agent. Keep the checkout's identity when it is already an accepted agent email.
if [ "$op" = commit ]; then
  validate_message "$@" || exit 2
  cur_email=$(git config user.email || true)
  case " $agent_emails " in
    *" $cur_email "*) [ -n "$cur_email" ] && exec git commit "$@" ;;
  esac
  GIT_AUTHOR_NAME="$agent_name" GIT_AUTHOR_EMAIL="$fallback_email" \
  GIT_COMMITTER_NAME="$agent_name" GIT_COMMITTER_EMAIL="$fallback_email" \
    exec git commit "$@"
fi

# Local guard only: no credentials, no network.
if [ "$op" = check ]; then guard; exit 0; fi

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
    askpass=$(mktemp)
    trap 'rm -f "$askpass"' EXIT
    printf '#!/bin/sh\ncase "$1" in Username*) echo x-access-token ;; *) echo "$GITHUB_TOKEN" ;; esac\n' > "$askpass"
    chmod 700 "$askpass"
    # Refresh origin/<branch> (or origin/main for a new branch) so the guard sees the remote state.
    fetch() { GIT_ASKPASS="$askpass" GIT_TERMINAL_PROMPT=0 git -c credential.helper= fetch -q "https://github.com/$slug.git" "$@"; }
    fetch "+refs/heads/$branch:refs/remotes/origin/$branch" 2> /dev/null \
      || fetch "+refs/heads/main:refs/remotes/origin/main" \
      || { echo "Could not fetch the remote to verify authorship." >&2; exit 1; }
    guard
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
    echo "Usage: agent-git.sh commit | check | push | pr --title <title> --body-file <file>" >&2
    exit 2
    ;;
esac
