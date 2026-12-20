## Why

`scripts/harness-check.sh` was one 237-line file organised by spec heading. A failure did not name a module, three checks depended on the machine or network, and the live ruleset check hard-coded the repository. Nothing ran it on PRs, so an agent PR could break the harness unnoticed.

## What Changes

- Split the check into `scripts/checks/<module>.sh` (`hook`, `wrapper`, `secrets`, `installer`, `format`, `ruleset`) plus `lib.sh`.
- `scripts/harness-check.sh` becomes a runner. Default: hermetic checks only. `--machine` and `--live` opt in. Module names select a subset.
- The ruleset module derives the repository from `origin`, with `HARNESS_REPO` as an override.
- CI runs the default check on every PR.

## Capabilities

### New Capabilities

### Modified Capabilities

- `agent-harness`: add "Harness checks are grouped by module and tiered".

## Impact

- `scripts/`, `.github/workflows/ci.yml`, `docs/agents/harness.md`, `CLAUDE.md`. No change to what is checked: 70 cases before and after.
