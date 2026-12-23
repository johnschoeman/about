---
name: commit
description: Review git state, compose a commit message in this repo's format and commit. Use when the user wants to commit, says "commit" or runs /commit in an interactive session. Daemon agents use agent-git instead.
disable-model-invocation: true
model: sonnet
effort: low
---

# Commit

Review git state, stage the relevant files and commit. Running this skill is the user's explicit request to commit.

Daemon agents (Multica runs) do not use this skill. They commit through the commit wrapper in the `agent-git` skill.

## Process

### 1. Gather State

Run in parallel:

```bash
git status
git diff --staged
git diff
git log --oneline -5
git branch --show-current
```

Stop and tell the user when nothing is staged or modified.

### 2. Check the Branch

Never commit on `main`. When the branch is `main`, run `git switch -c <ticket>-<slug>` first. Name it after the ticket key and a short slug.

### 3. Find the Ticket

Look in the branch name, the conversation and the user's request. The ID convention is `T-<n>` (`docs/agents/issue-tracker.md`).

With no ticket, ask the user with `AskUserQuestion`. Options:

- **Create a ticket (Recommended):** run `multica issue search` first. Then create one in the about project. Title it from the change, put the Why text in the description and leave the assignee at its default. Use the new key.
- **Existing ticket:** the user gives a key.
- **No ticket:** commit without a key.

Never create a ticket without an answer. Do not ask again in the session once the user waives it.

### 4. Compose the Message

Follow `.claude/skills/commit-message/SKILL.md`. The title starts with the ticket key and stays within 50 characters. The body has `Why:` and `This commit:` sections. The message ends with the `Co-Authored-By` line from the session's attribution reminder.

Write the message to a file in the scratchpad.

### 5. Stage and Commit

- Stage files by name. Never `git add -A` or `git add .`.
- Stage only files that belong to this work. Leave unrelated edits unstaged.
- Never stage `.env*`, `*.pem`, `*.key`, `credentials*` or `id_rsa*`. Tell the user which files you left out.
- Commit with `git commit -F <file>`. Never `-m`.
- Run `git status`. Report the commit hash and any unstaged files.

On a hook failure, fix the cause and create a new commit. Do not use `--no-verify`.

## Notes

- Never push, amend, rebase or reset. Push and open the PR with `/pr-open`.
- Commit only what the user asked for. Never commit unprompted.
- A title-only message is fine for a typo or a one-line fix.
