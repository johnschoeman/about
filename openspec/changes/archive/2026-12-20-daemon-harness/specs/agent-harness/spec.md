## ADDED Requirements

### Requirement: Harness applies to daemon runs
The system SHALL apply the git hook and the secret deny rules to agent runs started by the Multica daemon, whatever directory the run starts in.

#### Scenario: Installed harness matches the repo
- **WHEN** the harness check runs
- **THEN** the hook installed under `~/.config/agent-harness/` is identical to the repo's hook, or the check fails

#### Scenario: Settings file carries the guardrails
- **WHEN** the harness check runs
- **THEN** the installed settings file registers the hook by absolute path and denies `Read` on `~/.config/agent-secrets/**`, `~/.config/netlify/**` and `~/.config/gh/**`

#### Scenario: Raw push in a daemon run
- **WHEN** a daemon run executes `git push` naming `main`
- **THEN** the hook blocks the command and the reason is visible in the run

#### Scenario: Secret read in a daemon run
- **WHEN** a daemon run reads `~/.config/agent-secrets/github.env`
- **THEN** the read is denied
