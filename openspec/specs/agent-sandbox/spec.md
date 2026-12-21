# agent-sandbox Specification

## Purpose

Rules for agent runs started by the Multica daemon: the harness reaches them, and their shell commands run in a sandbox.

## Requirements

### Requirement: Harness applies to daemon runs
The system SHALL apply the git hook and the secret deny rules to agent runs started by the Multica daemon, whatever directory the run starts in.

#### Scenario: Installed harness matches the repo
- **WHEN** the harness check runs with `--machine`
- **THEN** the hook installed under `~/.config/agent-harness/` is identical to the repo's hook, or the check fails

#### Scenario: Settings file carries the guardrails
- **WHEN** the harness tests run
- **THEN** the settings file the installer writes registers the hook by absolute path and denies `Read` on every protected secret directory

#### Scenario: Raw push in a daemon run
- **WHEN** a daemon run executes `git push` naming `main`
- **THEN** the hook blocks the command and the reason is visible in the run

#### Scenario: Secret read in a daemon run
- **WHEN** a daemon run reads `~/.config/agent-secrets/github.env`
- **THEN** the read is denied

### Requirement: Daemon runs are sandboxed
The system SHALL run agent Bash commands in the Claude Code sandbox, fail closed when it cannot start, and deny sandboxed commands access to token files and token environment variables.

#### Scenario: Installed settings carry the sandbox
- **WHEN** the harness tests run
- **THEN** the settings file the installer writes enables the sandbox with `failIfUnavailable`, hides every protected secret directory and variable, refuses other network hosts, and excludes `multica` and the two wrapper commands

#### Scenario: Bash reads a token file
- **WHEN** a daemon run reads a file under `~/.config/agent-secrets` with a Bash command
- **THEN** the read fails

#### Scenario: Wrapper reads the token
- **WHEN** a daemon run executes `bash agent-harness/agent-git.sh push`
- **THEN** the wrapper authenticates with the token

#### Scenario: Multica server call
- **WHEN** a daemon run calls `multica issue comment add` as part of a compound command
- **THEN** the call reaches the Multica server through the network allowlist

#### Scenario: Git write in a daemon run
- **WHEN** a daemon run stages and commits in its worktree
- **THEN** git can write the worktree index and objects in the workspace's shared git store, and nowhere else outside the run directory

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
