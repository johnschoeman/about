---
name: commit-message
description: Compose a commit message from the current git state in this repo's format (issue key in the title, Why and This commit sections, 50-character title, 72-column lines). Read-only - never stages or commits. Use when the user wants a commit message drafted, or as the composition step of the commit skill.
adapt-hints: "scope phrasing, write-to-file phrasing"
model: sonnet
effort: low
---

# Commit Message

Compose a commit message from the current git state. Never stages or commits. Safe to run anytime.

No flags. Read the request for scope and output intent (steps 1 and 5). Default: working tree (staged and unstaged), session-only output.

## Process

### 1. Determine Scope and Gather Git State

Read the request for which of these the user means:

- **Default (working tree):** nothing in the request narrows scope. Compose from everything staged and modified.
- **Staged only:** the request says "just the staged changes" or similar. Compose from `git diff --staged` alone.
- **Rewrite a past commit:** the request asks to rewrite or fix a commit's message. Take the ref they name (a SHA, `HEAD~2`, "the previous commit"). Default to `HEAD`.

Gather state for that scope:

```bash
# Default or staged-only:
git status
git diff --staged
git diff        # skip for staged-only scope
git log --oneline -5

# Rewrite-a-past-commit:
git show <ref>
git log --oneline -5
```

Default and staged-only: when the relevant diff is empty, say so and stop.

Rewrite: when the ref does not resolve, say so and stop. Output the new message only. Never amend or rebase.

### 2. Analyze Changes

- Which files are modified, added or deleted?
- Which ticket is this for? Check the request, `git branch --show-current` and the session.
- What is the nature of the change (feature, fix, refactor, docs)?
- Why was it made? Infer from the session.
- Which files to exclude (secrets, unrelated edits)?

### 3. Write the Message

Copy `TEMPLATE.md` and fill it in. Rules:

- **Ticket id:** start the title with the Multica issue key and a space, for example `T-68 Define profile schema`. Take the key from the request, the branch name or the issue being worked. Ask when none is clear. Omit it only when the user says there is no ticket.
- **Title:** after the key, imperative, capitalized, no period, no `type:` prefix. The whole line, key included, is 50 characters or fewer.
- **Why:** the problem being solved, not a restatement of the changes.
- **This commit:** bullets of what changed. Only uncommitted changes.
- **Wrap** every line at 72 characters.
- Always include both sections, even for a small change. The agent commit wrapper refuses a title-only message.
- Do not list every file. Summarize by area.

See `REFERENCE.md` for examples.

### 4. Add the Trailer

End with the attribution trailer the session instructs, for example `Co-Authored-By: Claude Sonnet 5.5 <noreply@anthropic.com>`, after a blank line. Add no trailer when the session gives none. Allowed trailers: `Co-Authored-By`, `Signed-off-by`, `AI-Generated-By`.

### 5. Check and Output

Write the message to a temp file. An agent passes it to the commit wrapper, which refuses a message that breaks the format and names the rule. Fix what it names, then run the wrapper again.

Show the message in a fenced code block in the session.

When the request names a file, also write the message there. Otherwise the temp file from step 5 is the only file the skill writes. An agent passes that temp file to `agent-git.sh commit -F`.

## Notes

- Never commit secrets, credentials or environment files.
- The wrapper enforces the format. This skill and the `agent-git` skill describe it.
