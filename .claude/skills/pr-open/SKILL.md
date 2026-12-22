---
name: pr-open
description: Verify the current branch, push it and open a pull request, then move the ticket to in_review. Use when the user wants to open a PR, says "open a pr" or runs /pr-open in an interactive session. Daemon agents use agent-git instead. Never merges, never force-pushes.
argument-hint: (optional) draft
---

# PR Open

Verify the branch, push it and open a pull request. Running this skill is the user's explicit request to push and open a PR on the current branch. `main` takes pull requests only, squash-merged by the owner.

Daemon agents (Multica runs) do not use this skill. They push and open PRs through the commit wrapper in the `agent-git` skill.

## Process

### 1. Gather State

Run in parallel:

```bash
git status
git branch --show-current
git log --oneline origin/main..HEAD
```

Stop and tell the user when:

- The working tree has uncommitted changes. Suggest `/commit`.
- The branch is `main`. Never push it.
- The branch has no commits ahead of `origin/main`.

### 2. Find the Ticket

Look in the branch name, the commit titles and the conversation. The ID convention is `T-<n>` (`docs/agents/issue-tracker.md`). With no ticket, skip the status step.

### 3. Verify

Run `devenv shell -- bash scripts/verify.sh`. Stop on a failure and report the output.

When `git fetch origin` shows the branch is behind `origin/main` and the changes overlap, tell the user. Do not rebase or merge unprompted.

### 4. Push

Name the destination. Never rely on the branch's upstream: a branch created from `origin/main` has `origin/main` as its upstream, and a bare `git push` then goes to `main`.

1. Stop when the branch is `main` or `master`.
2. Print `Pushing <branch> -> origin/<branch>`.
3. Branch is `agent/*`: run `git push -u origin HEAD:refs/heads/<branch>`. No force flags.
4. Any other branch: the hook blocks the push in this session. Print `! git push -u origin HEAD:refs/heads/<branch>` for the user to run, and wait for them to say it is pushed. Do not look for another way around the hook.
5. Read the push output. Every pushed ref must end in `-> <branch>`. A line that ends in `-> main` means the push reached `main`: stop and tell the user at once. Do not try to undo it.

### 5. Open the PR

Run `gh pr create --base main --head <branch> --title <title> --body-file <file>`. Add `--draft` when the user asked for a draft.

- **Title:** the commit title when the branch has one commit. Otherwise a short summary that starts with the ticket ID.
- **Body, one commit:** the commit message body, `Why:` and `This commit:` sections as written. Leave out the title and trailers.
- **Body, several commits:** two sections in the same style.
  - `Why:` the reason for the PR as a whole.
  - `This PR:` what the PR does overall and why it is a single PR. Do not list each commit.
- Name the ticket in the title. End the body with `🤖 Generated with [Claude Code](https://claude.com/claude-code)`.
- Write the body to a file in the scratchpad. Pass it with `--body-file`.

### 6. Move the Ticket

Run `multica issue update <KEY> --status in_review`.

### 7. Report

Print the PR URL, the ticket status and any skipped step. Check the CI result with `bash scripts/pr-checks.sh <pr-number>` when the user asks.

## Notes

- Never merge, close or approve a PR.
- Never force-push, amend or reset. Stop and ask when a step needs one.
- Never push directly to `main`. Every change reaches `main` through a PR.
- GitHub rewrites commit hashes on a squash merge. Pull `main` before the next branch.
