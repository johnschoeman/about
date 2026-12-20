---
name: commit
description: Stage all changes and commit them using a composed commit message. Use when the user wants to commit or says "commit".
disable-model-invocation: true
model: sonnet
effort: low
---

# Commit

Stage changes and commit them, using a commit message composed the same way `commit-message` does.

## Process

### 1. Check for a No-Auto-Commit Policy

Check the target repo's own CLAUDE.md/rules (e.g. `CLAUDE.md`, `docs/policies/*.md`) for a stated policy that the user manages commits themselves (e.g. "never auto-commit," "user manages all commits").

If such a policy exists, warn the user and stop rather than proceeding automatically. If the user's request already indicates they want to override it in this instance (e.g. "commit anyway"), proceed instead of stopping.

### 2. Check for a Default-Branch Commit

Determine the repo's default branch:

```bash
git symbolic-ref refs/remotes/origin/HEAD
```

If that fails (no remote, detached `HEAD` tracking, etc.), fall back to treating `main` or `master` as the default branch if either exists.

If the current branch is the default branch, warn the user before committing directly to it. If the user's request already indicates they want to proceed anyway (e.g. "commit anyway", or they're doing trunk-based development), continue instead of stopping.

This check does not read `.circleci/commit-compliance.yml`. The `commit-message` skill reads its `jira-id-required` field to decide whether a missing ticket key is flagged.

### 3. Compose the Message

Check for `.claude/skills/commit-message/SKILL.md` in the repo.

- Present: call `Skill(commit-message)` (the repo's copy).
- Absent: call `Skill(evolv-software:commit-message)`.

The called skill gathers git state and composes the commit message.

If `commit-message` reports no changes to commit, inform the user and stop.

If `commit-message` flags a missing ticket key because the repo requires one, stop before staging. Show its recommendation: run `/evolv-sdlc:jira-ticket-write` to create a ticket for the work, or supply an existing key. Continue when the user supplies a key. Compose the message again with it.

### 4. Stage

Exclude files matching `.env*`, `*.pem`, `credentials*`, `*.key`, or `id_rsa*`. Tell the user which files are excluded, then stage everything else:

```bash
git add -A -- . ':!<excluded-file-1>' ':!<excluded-file-2>'
```

If nothing is excluded, `git add -A` alone is fine. If staging leaves nothing to commit, inform the user and stop.

### 5. Commit

Write the composed message to a temp file outside the repo (e.g. the scratchpad directory), commit with it, then delete the temp file:

```bash
git commit -F <tmpfile>
rm <tmpfile>
```

Don't use `git commit -m`: the message has multiple paragraphs and section breaks that `-m` mangles.

If the commit fails (pre-commit hook rejection, nothing staged, etc.), show the error and stop — don't retry automatically or bypass hooks.

### 6. Confirm

Show `git log --oneline -1` to confirm the result.

## Notes

- The repo's `.claude/skills/commit-message/` copy is team-owned and wins when present. Remove it to fall back to the plugin skill
- Commit the composed message unchanged. Add no attribution line beyond the `AI-Generated-By` trailer

## Out of Scope

- No push or other remote state changes
- No PR creation
- No merge conflict resolution
- No history rewriting (amend, rebase, reset)
- No `--no-verify`
- No `Co-Authored-By` line
