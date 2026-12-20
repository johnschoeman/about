## Why

The agent harness was spread across `scripts/`, `.claude/hooks/` and `docs/agents/`, mixed with site tooling. Managing it over time needs one place, one definition and a boundary that tools cannot move.

## What Changes

- Move the harness into `agent-harness/`: wrappers, installer, sync script, runners, hook, config, tests, checks and the README (from `docs/agents/harness.md`).
- Update every path reference: the skill, `CLAUDE.md`, the hook registration, the sandbox exclusions, CI and docs.
- Add `agent-harness/checks/layout.sh`: pinned locations exist, no harness file is left outside, every file is listed in the README, CI runs both runners.
- `scripts/` keeps `pr-checks.sh`, `lighthouse.sh` and `spa-server.py`.
- **BREAKING for Mika:** `bash scripts/agent-git.sh` becomes `bash agent-harness/agent-git.sh`. After merge: reinstall, refresh the Multica skill, update the project description, verify with a Mika ticket.

## Capabilities

### New Capabilities

### Modified Capabilities

- `agent-harness`: add "Harness files live under one directory". Update one scenario that names the wrapper path.

## Impact

- Paths only. 57 tests and the same checks, plus 9 layout checks.
