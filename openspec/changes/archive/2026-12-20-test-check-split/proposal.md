## Why

"Check" named two different things: tests that exercise a module and checks that compare state with what it must agree with. Failures meant different things, and only the second kind needs the machine or network. The name did not say which one a case was.

## What Changes

- `scripts/harness-test.sh` runs hermetic tests from `scripts/tests/<module>.sh`.
- `scripts/harness-check.sh` runs checks from `scripts/checks/<module>.sh`, with `--machine` and `--live` tiers.
- Shared helpers move to `scripts/harness-lib.sh`.
- CI runs both runners.
- `docs/GLOSSARY.md` defines Test, Check, Eval and Tier.
- The spec requirement "Harness checks are grouped by module and tiered" becomes "Harness tests and checks are separate". Scenarios that describe tests say "tests".

## Capabilities

### New Capabilities

### Modified Capabilities

- `agent-harness`: rename and rewrite one requirement. Reword four scenarios.

## Impact

- `scripts/`, `.github/workflows/ci.yml`, docs, `CLAUDE.md`, spec. No case is added or lost: 57 tests plus 13 checks, 70 in total.
