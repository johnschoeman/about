#!/usr/bin/env bash
# Show CI and deploy-preview status for a pull request.
# Usage: scripts/pr-checks.sh [pr-number | branch]   (default: current branch)
# Requires: curl, git, python3
#
# Uses the unauthenticated GitHub API. Works for public repos, 60 requests/hour.
# To authenticate later (T-14), change api() only.
set -euo pipefail

target="${1:-$(git branch --show-current)}"
slug=$(git remote get-url origin | sed -E 's#^(git@github.com:|https://github.com/)##; s#\.git$##')
owner="${slug%%/*}"
fmt="$(dirname "$0")/pr_checks.py"

api() {
  local path=$1
  curl -fsS "https://api.github.com/repos/$slug/$path"
}

if [[ "$target" =~ ^[0-9]+$ ]]; then
  pr=$(api "pulls/$target")
else
  pr=$(api "pulls?state=open&head=$owner:$target" | python3 "$fmt" first-pr)
fi

if [[ -z "$pr" ]]; then
  echo "No open pull request for '$target'." >&2
  exit 1
fi

sha=$(echo "$pr" | python3 "$fmt" head-sha)
echo "$pr" | python3 "$fmt" summary
echo "local HEAD $(git rev-parse --short=8 HEAD)"

echo
echo "Check runs"
runs=$(api "commits/$sha/check-runs")
echo "$runs" | python3 "$fmt" check-runs

echo
echo "Statuses"
api "commits/$sha/status" | python3 "$fmt" statuses

for job in $(echo "$runs" | python3 "$fmt" job-ids); do
  echo
  echo "Steps in job $job"
  api "actions/jobs/$job" | python3 "$fmt" steps
done
