## MODIFIED Requirements

### Requirement: Agents can create and switch branches
The system SHALL NOT block an agent from creating or switching to a branch, or from committing on it through the sanctioned commit command.

#### Scenario: Create a branch
- **WHEN** an agent runs `git switch -c agent/<name>` or `git checkout -b agent/<name>`
- **THEN** the command is allowed

## ADDED Requirements

### Requirement: Agents commit only through the sanctioned command
The system SHALL block `git commit` in daemon runs and SHALL name the sanctioned commit command in the reason. The block SHALL NOT apply to interactive sessions.

#### Scenario: Raw commit in a daemon run
- **WHEN** a daemon run executes `git commit`, alone or in a compound command, with or without `-C` or `-c` options
- **THEN** the command is blocked and the reason names `agent-harness/agent-git.sh commit`

#### Scenario: Sanctioned commit in a daemon run
- **WHEN** a daemon run executes `bash agent-harness/agent-git.sh commit -m "<message>"`, even when the message text contains `git commit`
- **THEN** the command is allowed

#### Scenario: Commit in an interactive session
- **WHEN** an interactive session runs `git commit`
- **THEN** the command is allowed
