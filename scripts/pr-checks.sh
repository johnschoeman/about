#!/usr/bin/env bash
# Show CI and deploy-preview status for a pull request.
# Usage: scripts/pr-checks.sh [pr-number | branch]   (default: current branch)
#
# Uses the unauthenticated GitHub API. Works for public repos, 60 requests/hour.
# To authenticate later (T-14), change api() only.
set -eu

target="${1:-$(git branch --show-current)}"
slug=$(git remote get-url origin | sed -E 's#^(git@github.com:|https://github.com/)##; s#\.git$##')
owner="${slug%%/*}"

api() {
  curl -fsS "https://api.github.com/repos/$slug/$1"
}

if [[ "$target" =~ ^[0-9]+$ ]]; then
  pr=$(api "pulls/$target")
else
  pr=$(api "pulls?state=open&head=$owner:$target" | python3 -c "
import json, sys
d = json.load(sys.stdin)
print(json.dumps(d[0]) if d else '')")
fi

if [ -z "$pr" ]; then
  echo "No open pull request for '$target'." >&2
  exit 1
fi

sha=$(echo "$pr" | python3 -c "import json,sys; print(json.load(sys.stdin)['head']['sha'])")
echo "$pr" | python3 -c "
import json, sys
p = json.load(sys.stdin)
print(f\"PR #{p['number']}: {p['title']} ({p['state']})\")
print(f\"head {p['head']['sha'][:8]}  {p['html_url']}\")"
echo "local HEAD $(git rev-parse --short=8 HEAD)"

echo
echo "Check runs"
api "commits/$sha/check-runs" | python3 -c "
import json, sys
for c in json.load(sys.stdin).get('check_runs', []):
    print(f\"  {c['name']:<34} {c['status']:<10} {c['conclusion'] or '-'}\")
    if c['app']['slug'] == 'github-actions':
        print(f\"    job {c['id']}\")"

echo
echo "Statuses"
api "commits/$sha/status" | python3 -c "
import json, sys
for s in json.load(sys.stdin).get('statuses', []):
    print(f\"  {s['context']:<44} {s['state']:<8} {s.get('target_url') or ''}\")"

for job in $(api "commits/$sha/check-runs" | python3 -c "
import json, sys
for c in json.load(sys.stdin).get('check_runs', []):
    if c['app']['slug'] == 'github-actions':
        print(c['id'])"); do
  echo
  echo "Steps in job $job"
  api "actions/jobs/$job" | python3 -c "
import json, sys
for s in json.load(sys.stdin)['steps']:
    if not s['name'].startswith(('Set up', 'Post ', 'Complete')):
        print(f\"  {s['name']:<50} {s['conclusion'] or s['status']}\")"
done
