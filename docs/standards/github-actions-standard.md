# GitHub Actions Standard

Conventions for workflow files in `.github/workflows/`.

## Jobs and Steps

- Name the job for the action, such as `check`. Do not name it for the tool.
- Keep the job name `check`. The `main` ruleset requires it (`agent-harness/config/main-ruleset.json`).
- Give every step a `name:` that says what it verifies or does.
- Keep each `run:` to one command. Put logic in a script under `agent-harness/` or `scripts/`.
- Run the cheapest steps first.

## Pinning

- Pin third-party actions to a major tag, such as `actions/checkout@v5`. Never use `@main`.
- Pin the runner image, such as `ubuntu-24.04`.
- Pin tool versions. Rust comes from `rust-toolchain.toml`. Pin npm tools to an exact version.

## Permissions and Secrets

- Set `permissions:` explicitly. Start with `contents: read`.
- Never put a secret value in a workflow file. Use repository secrets.
- Name a secret by credential type, such as `_PAT` or `_API_KEY`. Not `_TOKEN`.
- Do not print secrets. Masking has gaps.
- Do not use `pull_request_target` with a checkout of PR code.

## Triggers and Caching

- Run CI on `pull_request` and on push to `main`.
- Set `concurrency:` with `cancel-in-progress` for PR runs.
- Cache Cargo builds with `Swatinem/rust-cache`. Never cache credentials.

## Comments

Comment only the *why*, next to the line it applies to. Step names carry the what.
