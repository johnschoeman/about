## Why

Mika could not build in T-58. Her PATH has rustup's `cargo` shim, which fails in the sandbox, and no `trunk`. `devenv shell` fails on a read-only nix lock file. She opened a PR with uncompiled code and CI was the first compile.

## What Changes

- `agent-harness/install.sh` writes `env.PATH` into Mika's settings: the devenv toolchain, then the system directories.
- `AGENT_HARNESS_TOOLCHAIN_PATH` overrides the lookup so tests stay hermetic.
- The settings keep `bwrap` and `socat` on PATH. Setting `env.PATH` replaced the directories Claude Code adds for its sandbox, and the first probe (T-59) failed with "Failed to start HTTP bridge process".
- Builds use their own `CARGO_HOME` and `XDG_CACHE_HOME` under `~/.cache/agent-harness`, which the sandbox may write. T-59 showed `trunk build` fails on `~/.cargo/registry` and on trunk's tool cache. A separate cache keeps a run from changing the crates your own builds use.
- Allow `release-assets.githubusercontent.com`, where GitHub serves the `wasm-bindgen` download.
- A machine-tier check confirms the installed PATH resolves `cargo`, `trunk`, `bwrap` and `socat`.

## Capabilities

### New Capabilities

### Modified Capabilities

- `agent-sandbox`: adds "Daemon runs can build the site".

## Impact

- `agent-harness/install.sh`, `tests/installer.sh`, `checks/installer.sh`, `README.md`. Rerun `bash agent-harness/install.sh` after `devenv.nix` changes. New crates still cannot be added: `~/.cargo` is read-only in the sandbox.
