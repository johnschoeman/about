# Proposal

## Why

`docs/agents/capabilities.md` (T-130) lists what the engineer agent may do. Nothing requires the repo to keep it, keep it exhaustive, or update it when a grant changes. The list drifts unless the spec holds it.

## What Changes

- Require `docs/agents/capabilities.md` with granted, planned and denied tables.
- Require the list to be exhaustive: a capability not listed is not granted.
- Require each granted row to name a command that proves it, and each planned row to link a ticket.
- Require a change that grants a capability to update the doc in the same change.
- Require `CLAUDE.md` "Agent runs" to link the doc.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `agent-consumer`: adds the capabilities list requirement and the link from the daemon-run notes.

## Impact

- `openspec/specs/agent-consumer/spec.md` only. The doc and the `CLAUDE.md` link already exist.
- The platform ticket T-131 later generates the doc and checks it. This change states the policy it will enforce.
