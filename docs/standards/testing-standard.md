# Testing Standard

How to test and verify a change. The site UI has no automated test suite. Verification is type check, lint, format, build and a manual check against the spec scenarios.

## Principles

- Write tests alongside the implementation, not after.
- Test behavior, not implementation details. Tests survive refactoring.
- Name each test for the scenario it covers.
- Test harness scripts and pure functions with automated tests. See `agent-harness/README.md` and `scripts/*_test.py`.

## Verify a change

Run inside `devenv shell`:

```bash
devenv shell -- cargo fmt
devenv shell -- cargo clippy --target wasm32-unknown-unknown
devenv shell -- cargo check --target wasm32-unknown-unknown
devenv shell -- trunk build
```

For harness or script changes, also run:

```bash
bash agent-harness/test.sh
bash agent-harness/check.sh
```

## Verify a UI change

1. Run `devenv shell -- trunk serve` and check the feature in a browser.
2. Check 375, 768 and 1280 px widths.
3. Run `devenv shell -- lighthouse`. Reports land in `.local/lighthouse/`.

## Verify against specs

- Confirm each affected scenario in `openspec/specs/` by running it.
- Do not claim a scenario holds without checking.
