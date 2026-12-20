## Why

The `commit-message` skill's reference examples were never checked against the format script. They drifted from the repo format before and nothing caught it.

## What Changes

- `scripts/harness-check.sh` runs every example in `.claude/skills/commit-message/REFERENCE.md` through `scripts/commit-format.sh`.
- The "Documented example conforms" scenario covers both skills.

## Capabilities

### New Capabilities

### Modified Capabilities

- `agent-harness`: widen one scenario of "Commit format has one executable rule".

## Impact

- `scripts/harness-check.sh` and the spec. No change to behavior.
