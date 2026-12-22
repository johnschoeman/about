# Testing Standard

How to test and verify a change. The site UI has no automated test suite. Verification is type check, lint, format, build and a manual check against the spec scenarios.

## Principles

- Write tests alongside the implementation, not after.
- Test behavior, not implementation details. Tests survive refactoring.
- Name each test for the scenario it covers.
- Test scripts and pure functions with automated tests. See `scripts/*_test.py`.

## Verify a change

Run `bash scripts/verify.sh`. It runs the script tests, `cargo fmt --check`, clippy, `cargo test`, the type check and `trunk build`.

- Interactive: `devenv shell -- bash scripts/verify.sh`.
- Daemon run: `bash scripts/verify.sh`. The sandbox cannot start `devenv shell`.

The script tests (`scripts/*_test.py`) run as the first step.

## Verify a UI change

1. Run `devenv shell -- trunk serve` and check the feature in a browser.
2. Check 375, 768 and 1280 px widths.
3. Run `devenv shell -- lighthouse`. Reports land in `.local/lighthouse/`.

## Verify against specs

- Confirm each affected scenario in `openspec/specs/` by running it.
- Do not claim a scenario holds without checking.
