# Proposal

## Why

The agent platform generates agent config from its own files. This repo no longer carries `.agent/`, the `agent-git` skill or a hook registration. The `agent-consumer` spec still requires them.

## What Changes

- Remove the profile requirement (`.agent/profile.json`).
- Remove the agent skill requirement (`.claude/skills/agent-git/SKILL.md`).
- Change the `main` requirement to drop the `.agent/main-ruleset.json` source and the ruleset-file scenario.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `agent-consumer`: drops the profile and skill requirements and the ruleset file reference.

## Impact

- `openspec/specs/agent-consumer/spec.md` only.
