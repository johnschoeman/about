## ADDED Requirements

### Requirement: Harness files live under one directory
The system SHALL keep the agent harness in `agent-harness/`, apart from the locations that tools fix, and SHALL list every harness file in the directory's README.

#### Scenario: Pinned locations exist
- **WHEN** the harness check runs
- **THEN** each location a tool fixes exists: `.claude/settings.json`, `.claude/skills/agent-git/`, `openspec/specs/agent-harness/`, `.github/workflows/ci.yml` and `CLAUDE.md`

#### Scenario: No harness file outside the directory
- **WHEN** the harness check runs
- **THEN** it fails when a moved harness file reappears under `scripts/`, `.claude/hooks/` or `docs/agents/`

#### Scenario: Every harness file is listed
- **WHEN** a file is added under `agent-harness/` and not listed in its README
- **THEN** the harness check fails and names the file

## MODIFIED Requirements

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
