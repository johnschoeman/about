"""Format GitHub API JSON for scripts/pr-checks.sh.

Usage: python3 scripts/pr_checks.py <command>   (JSON on standard input)
Commands: first-pr, head-sha, summary, check-runs, statuses, job-ids, steps
"""
import json
import sys

SKIPPED_STEP_PREFIXES = ("Set up", "Post ", "Complete")


def first_pr(prs):
    return json.dumps(prs[0]) if prs else ""


def head_sha(pr):
    return pr["head"]["sha"]


def summary(pr):
    return (
        f"PR #{pr['number']}: {pr['title']} ({pr['state']})\n"
        f"head {pr['head']['sha'][:8]}  {pr['html_url']}"
    )


def is_actions_run(check):
    return check["app"]["slug"] == "github-actions"


def check_runs(data):
    lines = []
    for run in data.get("check_runs", []):
        lines.append(f"  {run['name']:<34} {run['status']:<10} {run['conclusion'] or '-'}")
        if is_actions_run(run):
            lines.append(f"    job {run['id']}")
    return "\n".join(lines)


def statuses(data):
    return "\n".join(
        f"  {s['context']:<44} {s['state']:<8} {s.get('target_url') or ''}"
        for s in data.get("statuses", [])
    )


def job_ids(data):
    return "\n".join(str(run["id"]) for run in data.get("check_runs", []) if is_actions_run(run))


def steps(data):
    return "\n".join(
        f"  {s['name']:<50} {s['conclusion'] or s['status']}"
        for s in data["steps"]
        if not s["name"].startswith(SKIPPED_STEP_PREFIXES)
    )


COMMANDS = {
    "first-pr": first_pr,
    "head-sha": head_sha,
    "summary": summary,
    "check-runs": check_runs,
    "statuses": statuses,
    "job-ids": job_ids,
    "steps": steps,
}


def main(argv):
    if len(argv) != 2 or argv[1] not in COMMANDS:
        print(__doc__, file=sys.stderr)
        return 1
    output = COMMANDS[argv[1]](json.load(sys.stdin))
    if output:
        print(output)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
