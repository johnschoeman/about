## Why

A test passed locally and failed in CI. It committed without a git `user.name`, and git filled in the name from the developer's account. The runner has no such name.

## What Changes

- `scripts/harness-test.sh` ignores the system and global git configuration and forbids guessing an identity.
- The wrapper test sets `user.name` explicitly.
- The "Tests are hermetic" scenario covers git identity.

## Capabilities

### New Capabilities

### Modified Capabilities

- `agent-harness`: tighten one scenario of "Harness tests and checks are separate".

## Impact

- `scripts/harness-test.sh`, `scripts/tests/wrapper.sh`, spec. No new cases.
