# Testing Standards

## Principles

- Write tests alongside implementation, not after
- Test behavior, not implementation details — tests should survive refactoring
- Descriptive test names that describe the scenario

## Verification

After code changes, run:
```bash
cargo check           # Type check
cargo clippy           # Lint
cargo fmt              # Format
trunk build             # Verify build passes
```

Before calling a UI change done, run Lighthouse:
```bash
devenv shell -- lighthouse   # reports in .local/lighthouse/
```
Check mobile layout at 375, 768 and 1280 px widths.

Verify acceptance criteria against the scenarios in `openspec/specs/` inside `devenv shell`:
```bash
devenv shell -- cargo check
devenv shell -- trunk build
```
Confirm each affected scenario by running it. Do not claim a scenario holds without checking.

## Project-Specific

- No automated test suite yet (CSR UI, mostly visual/interactive) — verification is cargo check/clippy/fmt + trunk build + manual check against the spec scenarios
- For UI changes, run `trunk serve` and check the feature in a browser before calling it done
