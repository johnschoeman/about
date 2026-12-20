## RENAMED Requirements
- FROM: `### Requirement: Harness checks are grouped by module and tiered`
- TO: `### Requirement: Harness tests and checks are separate`

## MODIFIED Requirements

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
- **WHEN** a daemon run executes `bash scripts/agent-git.sh push`
- **THEN** the wrapper authenticates with the token

#### Scenario: Multica server call
- **WHEN** a daemon run calls `multica issue comment add` as part of a compound command
- **THEN** the call reaches the Multica server through the network allowlist

#### Scenario: Git write in a daemon run
- **WHEN** a daemon run stages and commits in its worktree
- **THEN** git can write the worktree index and objects in the workspace's shared git store, and nowhere else outside the run directory

### Requirement: Protected secrets have one source
The system SHALL define the protected secret directories and variables in one file, and SHALL derive every deny rule and sandbox setting that names them from that file.

#### Scenario: Repo deny rules match the list
- **WHEN** the harness check runs
- **THEN** the secret deny rules in `.claude/settings.json` equal the rules generated from the list, or the check fails

#### Scenario: Installed settings match the list
- **WHEN** the harness tests run
- **THEN** the sandbox block of the settings file the installer writes equals the block derived from the list and the sandbox file, or the test fails

#### Scenario: Adding a protected secret
- **WHEN** a directory or variable is added to the list and the sync and install scripts run
- **THEN** the repo deny rules and the installed sandbox block include it, with no other file edited

### Requirement: Harness tests and checks are separate
The system SHALL provide hermetic tests that exercise each module's behavior and checks that compare existing state with what it must agree with, SHALL group both by module, and SHALL run machine and network checks only when asked.

#### Scenario: Tests are hermetic
- **WHEN** the harness tests run in an environment with no installed harness, no credentials and no network
- **THEN** they pass

#### Scenario: Default run on a fresh checkout
- **WHEN** the harness check runs with no options in an environment with no installed harness and no credentials
- **THEN** it passes, and the checks that need the machine or network are reported as skipped

#### Scenario: Opt-in tiers
- **WHEN** the harness check runs with `--machine` or `--live`
- **THEN** it also checks the installed harness copy and credential file modes, or the ruleset on GitHub, and fails when they differ from the repo

#### Scenario: Failure names the module
- **WHEN** a test or check fails
- **THEN** the run exits non-zero and names the failing module

#### Scenario: CI runs the default check
- **WHEN** a pull request is opened
- **THEN** CI runs the harness tests and the default harness check, and the required status fails when either fails
