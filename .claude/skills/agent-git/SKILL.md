---
name: agent-git
description: Commit, push and open a pull request in johnschoeman/about through the commit wrapper named in your agent instructions. Use when an agent needs to commit changes, write a commit message, push a branch, open a PR, or a git or gh command was denied. Covers the commit message format, branch naming and what to do after a denial.
---

# Agent git

Commit, push and open PRs only through the commit wrapper. Your agent instructions give its full command. Below, `<wrapper>` stands for that command, for example `bash /path/to/agent-git.sh`. Run it from the repo checkout root (`about/`). Type it exactly as given: the sandbox exempts only a command that matches. Do not copy the script or run another copy of it.

When your instructions give no wrapper command, stop and report it on the issue.

## Steps

1. When the work has an issue key, claim it first: `multica issue update <KEY> --status in_progress`.
2. Create a branch named `agent/<name>`: `git switch -c agent/<name>`. Use `git switch`, not `git checkout`: a user-level deny rule may block `git checkout`.
3. Make the change and run the checks in `CLAUDE.md`.
4. Stage files by name. Never `git add -A`. Compose the message with the `commit-message` skill, which writes it to a temp file. Commit with `<wrapper> commit -F <file>`. The `commit` skill is for the user: it runs raw `git commit`, which the hook blocks in daemon runs.
5. Push: `<wrapper> push`.
6. Open the PR: `<wrapper> pr --title "<title>" --body-file <file>`.
7. Set the issue to `in_review` and comment the PR link.

Never run raw `git push`, `gh pr create` or `git commit`. Never commit to `main`. Never merge.

Run `<wrapper> push`, `<wrapper> pr ...` and `multica repo checkout <url>` as their own command. Call the CLI as `multica`, never as `"$MULTICA_CLI_PATH"` and never chained with another command. Only the plain name reaches the daemon. Do not add `cd`, `&&`, `;`, a pipe, a redirect or a subshell. The sandbox lets only a command that matches exactly read the token or reach the daemon. Write the PR body to a file first, then pass `--body-file`. Delete temp files in a separate Bash call, never before the push in one line (`rm x; <wrapper> push` runs sandboxed and fails with a missing token file).

## Commit message

Format:

- Title: the issue key and a space, then an imperative summary, capitalized, no period, no `type:` prefix. The whole line is 50 characters or fewer.
- Blank line.
- `Why:` line, then the motivation.
- `This commit:` line, then bullets of what changed.
- Wrap every line at 72 characters.
- Trailers go last. Allowed: `Co-Authored-By:`, `Signed-off-by:`, `AI-Generated-By:`.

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

The wrapper refuses a message that breaks the format and prints the reason. Fix the message and run it again.

## Pull request body

- Summary: what changed and why, in two or three sentences.
- Checks run and their result. Say which checks you could not run.
- Anything the reviewer must decide.

## After a denial

- A denied `git` or `gh` command means you used the wrong path. Use the wrapper. Do not ask for approval.
- `Refusing: ... not an agent/* branch`: switch to an `agent/<name>` branch.
- `Refusing: commits not authored as an agent email`: recommit through `<wrapper> commit`.
- A message about a missing token file or `must have mode 600`: stop and report on the issue. Do not read or create the file.

## Reference

This repo's agent profile is `.agent/profile.json`. The `agent-consumer` spec states what the repo provides for agent runs.
