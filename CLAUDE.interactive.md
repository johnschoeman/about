# CLAUDE.interactive.md

Rules for the owner's interactive Claude Code session. Daemon runs do not read this file. Import it from `CLAUDE.local.md` (gitignored) with `@CLAUDE.interactive.md`.

## Git Workflow

Commit only when the user tells you to. Never commit unprompted. Otherwise remind and suggest.

**After significant work:**
1. Run `git status` to see what's actually uncommitted
2. Compose the message with the `commit-message` skill
3. Remind: "You may want to commit these changes"

**Never:** Run git commands that modify history.
