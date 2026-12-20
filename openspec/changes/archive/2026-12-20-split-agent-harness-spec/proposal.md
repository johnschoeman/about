## Why

The `agent-harness` spec has 16 requirements. The spec standard caps a spec at about 15 and wants one concept per capability. The spec mixes workflow, secrets and sandbox rules.

## What Changes

- Move four secrets requirements to a new `agent-secrets` capability.
- Move two daemon-run requirements to a new `agent-sandbox` capability.
- Leave ten workflow, commit and layout requirements in `agent-harness`.
- No requirement text changes.

## Capabilities

### New Capabilities

- `agent-secrets`: credentials, token limits, read-only deploy checks and the protected-secrets list.
- `agent-sandbox`: harness reach and sandboxing for daemon runs.

### Modified Capabilities

- `agent-harness`: six requirements move out.

## Impact

- `openspec/specs/` only. `agent-harness/README.md` and the layout check point at `openspec/specs/agent-harness/`, which stays.
