---
name: commit-message
description: Compose a commit message from the current git state, following repository conventions. Read-only — never stages or commits. Use when the user wants a commit message drafted, or as the composition step of the commit skill.
adapt-hints: "ticket key convention, whether repo requires a ticket key, scope phrasing, write-to-file phrasing"
model: sonnet
effort: low
---

# Commit Message

Compose a commit message from the current git state. Never stages or commits — safe to run anytime.

No flags — read the user's request for scope and output intent (see step 1 and step 6). If nothing in the request suggests otherwise, use the defaults: working tree (staged + unstaged), session-only output.

## Process

### 1. Determine Scope and Gather Git State

Read the request for which of these the user means:

- **Default (working tree):** the normal case — nothing in the request narrows scope. Compose from everything staged and modified.
- **Staged only:** the request says something like "just the staged changes" or "only what's staged". Compose from `git diff --staged` alone — ignore unstaged changes entirely.
- **Rewrite a past commit:** the request asks to rewrite, redo, or fix a commit's message (e.g. "rewrite the message for the previous commit", common after a rebase). Identify the target commit from their phrasing — any ref they name (a SHA, `HEAD~2`, "the second-to-last commit", etc.) — defaulting to `HEAD` if they don't specify one.

Then gather state for that scope:

```bash
# Default or staged-only:
git status
git diff --staged
git diff        # skip this one for staged-only scope
git log --oneline -5

# Rewrite-a-past-commit:
git show <ref>
git log --oneline -5
```

**Default/staged-only scope:** if there's nothing in the relevant diff(s), inform the user and stop rather than producing an empty message.

**Rewrite-a-past-commit scope:** no such guard — a resolved commit always has a diff. If the ref doesn't resolve, report that and stop. This scope stays compose-only like every other case: output the new message, but never run `git commit --amend` or touch rebase state — applying it (amend, an interactive rebase's `reword`, etc.) is the user's or `commit`'s job.

### 2. Analyze Changes

- What files are modified, added, or deleted?
- What is the nature of the changes? (new feature, fix, refactor, docs, etc.)
- Why were these changes made? (infer from context)
- Are there files to exclude? (secrets, unrelated edits, `commit-msg.txt` itself)

### 3. Determine Ticket Key

Derive the lead key, then decide whether a missing key matters.

1. Check for `.claude/references/commit-message.md` at the project root. It is an **override-only** local convention doc. See `REFERENCE.md` for its shape.
2. **A `Ticket ID Convention` section exists:** follow it to derive the key. When it yields nothing for the current branch, treat the key as not found. Do not fall back to step 3.
3. **No such section:** take the first match of `[A-Z][A-Z0-9]+-[0-9]+` in the current branch name. Never sniff `git log` for a prefix.
4. Read `jira-id-required` from `.circleci/commit-compliance.yml`. Treat a missing file or field as `false`.
5. Key found: it leads the title.
6. No key and `jira-id-required` is `false`: omit the prefix. The title starts with the summary.
7. No key and `jira-id-required` is `true`: flag it before finalizing the message. Say the repo requires a key. Recommend running `/evolv-sdlc:jira-ticket-write` to create a ticket for the work, then supplying its key. Recommend installing the `evolv-sdlc` plugin when it is not installed. Accept an existing key instead. Ask for the key.

Add a `Refs:` line only when the request names extra tickets. List their keys on one line, comma-separated. Never infer extra keys from the diff or the log.

### 4. Write Commit Message

Copy `TEMPLATE.md` from this skill directory and fill in the placeholders using the lead key and any `Refs:` keys from step 3. Fill `{{refs}}` with `Refs: <key>, <key>` and a newline. Delete the placeholder when there are no extra keys.

See `REFERENCE.md` for examples of the right style and level of detail. If `commit-message.md` has a "Style Overrides" section, apply those deviations on top of the standard format.

### 5. Attribute the Harness and Model

Fill in `{{agent}}` with your own harness and model, e.g. `Claude Code (Claude Sonnet 5)`.

### 6. Output

Always show the composed message in a fenced code block in the session — regardless of anything else in the request.

If the request also asks to write it to a file (e.g. "write it to commit-msg.txt", "save it to a file"), also write the message there, defaulting to `commit-msg.txt` in the project root when no filename is given. This is the only case where the skill writes a file — otherwise, session output is the only artifact.

## Notes

- For trivial changes (typos, one-line fixes), a title-only message is fine
- Don't include file lists in commit messages unless they add clarity
- Never commit secrets, credentials, or environment files
- End every message with the `AI-Generated-By` trailer. Add no other attribution line, such as `Co-Authored-By`
- Title: imperative mood, capitalize first letter after any ticket prefix, no period, max 72 chars including prefix
- Wrap body text at ~80 chars
