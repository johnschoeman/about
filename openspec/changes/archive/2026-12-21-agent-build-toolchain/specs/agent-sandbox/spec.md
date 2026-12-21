## ADDED Requirements

### Requirement: Daemon runs can build the site
The system SHALL put the devenv toolchain on the PATH of daemon runs so that `cargo` and `trunk` start inside the sandbox, SHALL keep the tools the sandbox itself needs on that PATH, and SHALL give builds a dedicated writable cache for crates and downloaded build tools.

#### Scenario: Installed settings carry the toolchain
- **WHEN** the harness tests run the installer with a toolchain path
- **THEN** the settings file it writes sets `env.PATH` to that path

#### Scenario: Builds write only to a dedicated cache
- **WHEN** the harness tests run the installer with a cache directory
- **THEN** the settings file sets `CARGO_HOME` and `XDG_CACHE_HOME` inside it, allows the sandbox to write it, and does not allow writes to `~/.cargo`

#### Scenario: No toolchain available
- **WHEN** the installer runs with an empty toolchain path
- **THEN** the settings file sets no `env.PATH`

#### Scenario: Installed PATH resolves the tools
- **WHEN** the harness check runs with `--machine`
- **THEN** it fails unless the installed `env.PATH` resolves `cargo`, `trunk` and the sandbox tools `bwrap` and `socat`
