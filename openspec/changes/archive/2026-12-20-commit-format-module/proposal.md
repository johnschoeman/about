## Why

The commit message rule was an awk block inside `agent-git.sh`. Humans could not call it, its tests needed a git repo per case, and nothing checked that the documented example passed.

## What Changes

- Add `scripts/commit-format.sh`: the format rule as a script. `agent-git.sh commit` calls it.
- `scripts/harness-check.sh` tests the script directly, and runs the `SKILL.md` example through it.
- Docs point at the script. The numbers (50, 72) stay in the docs. The trailer list lives in the script only.

## Capabilities

### New Capabilities

### Modified Capabilities

- `agent-harness`: add "Commit format has one executable rule".

## Impact

- `scripts/`, `.claude/skills/agent-git/SKILL.md`, `docs/agents/harness.md`, `CLAUDE.md`, spec. No change to behavior.
