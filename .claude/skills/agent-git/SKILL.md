---
name: agent-git
description: Commit, push and open a pull request in johnschoeman/about through agent-harness/agent-git.sh. Use when an agent needs to commit changes, write a commit message, push a branch, open a PR, or a git or gh command was denied. Covers the commit message format, branch naming and what to do after a denial.
---

# Agent git

Commit, push and open PRs only through `agent-harness/agent-git.sh`. Run it from the repo checkout root (`about/`). Do not copy the script or run another copy of it. The checkout's version is the one that is reviewed and tested.

## Steps

1. When the work has an issue key, claim it first: `multica issue update <KEY> --status in_progress`.
2. Create a branch named `agent/<name>`: `git switch -c agent/<name>`. Use `git switch`, not `git checkout`: a user-level deny rule may block `git checkout`.
3. Make the change and run the checks in `CLAUDE.md`.
4. Stage files by name. Never `git add -A`. Compose the message with the `commit-message` skill, which writes it to a temp file. Commit with `bash agent-harness/agent-git.sh commit -F <file>`. The `commit` skill is for the user: it runs raw `git commit`, which the hook blocks in daemon runs.
5. Push: `bash agent-harness/agent-git.sh push`.
6. Open the PR: `bash agent-harness/agent-git.sh pr --title "<title>" --body-file <file>`.
7. Set the issue to `in_review` and comment the PR link.

Never run raw `git push`, `gh pr create` or `git commit`. Never commit to `main`. Never merge.

Run `bash agent-harness/agent-git.sh push`, `bash agent-harness/agent-git.sh pr ...` and `multica repo checkout <url>` as their own command. Call the CLI as `multica`, never as `"$MULTICA_CLI_PATH"` and never chained with another command. Only the plain name reaches the daemon. Do not add `cd`, `&&`, `;`, a pipe, a redirect or a subshell. The sandbox lets only a command that matches exactly read the token or reach the daemon. Write the PR body to a file first, then pass `--body-file`. Delete temp files in a separate Bash call, never before the push in one line (`rm x; bash ...agent-git.sh push` runs sandboxed and fails with `Missing ...github.env`).

## Commit message

Format:

- Title: the issue key and a space, then an imperative summary, capitalized, no period, no `type:` prefix. The whole line is 50 characters or fewer.
- Blank line.
- `Why:` line, then the motivation.
- `This commit:` line, then bullets of what changed.
- Wrap every line at 72 characters.
- Trailers such as `Co-Authored-By:` go last. The allowed trailers are listed in `agent-harness/commit-format.sh`.

Example:

```
T-59 Fetch remote before authorship guard

Why:

The push wrapper pushes to a URL, so origin/<branch> is never
refreshed and the guard could refuse a valid push.

This commit:

- Fetch the remote branch before the guard runs.
- Accept a list of agent emails.
```

The wrapper refuses a message that breaks the format and prints the reason. Fix the message and run it again. Check a message without committing: `bash agent-harness/commit-format.sh <file>`.

## Pull request body

- Summary: what changed and why, in two or three sentences.
- Checks run and their result. Say which checks you could not run.
- Anything the reviewer must decide.

## After a denial

- A denied `git` or `gh` command means you used the wrong path. Use the script. Do not ask for approval.
- `Refusing: ... not an agent/* branch`: switch to an `agent/<name>` branch.
- `Refusing: commits not authored as an agent email`: recommit through `agent-git.sh commit`.
- `Missing ... github.env` or `must have mode 600`: stop and report on the issue. Do not read or create the file.

## Reference

Full rules: `agent-harness/README.md`. Spec: `openspec/specs/agent-harness/spec.md`.
