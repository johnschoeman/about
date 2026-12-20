## Why

Mika's commits did not follow the repo format (title only, `chore:` prefix). When the format was spelled out in a ticket, Mika followed it. Make the format checkable so it holds without a human hint.

## What Changes

- `scripts/agent-git.sh commit` validates the message and refuses a non-conforming one.
- Add the `agent-git` skill with the format and a worked example.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `agent-harness`: adds a requirement for agent commit message format.

## Impact

- Changes `scripts/agent-git.sh`, `scripts/harness-check.sh`, `.claude/skills/agent-git/`.
- Out of scope: importing the skill into Multica and assigning it to an agent.
