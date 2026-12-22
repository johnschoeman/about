# Spec Delta

## Purpose

What the about repo provides so an agent managed by the agent harness can work in it: its profile, protection of `main`, one verify command, the wrapper skill and the daemon-run notes.

## ADDED Requirements

### Requirement: The repo declares its agent rules in a profile
The system SHALL carry `.agent/profile.json` at the repo root, and every path the profile names SHALL exist in the repo.

#### Scenario: Valid profile
- **WHEN** the platform's `check.sh --consumer` runs on this checkout
- **THEN** it reports the profile valid and its paths present

#### Scenario: Missing referenced file
- **WHEN** the profile names a ruleset or skill path that does not exist
- **THEN** the consumer check fails and names the file and field

### Requirement: Main changes only through pull requests
The system SHALL reject any push to `main` that is not a merged pull request with the CI check passing, for every actor including the repository owner. The ruleset source is `.agent/main-ruleset.json`.

#### Scenario: Direct push to main
- **WHEN** any actor pushes directly to `main`
- **THEN** the remote rejects the push, naming the pull request and required check rules

#### Scenario: Force push or deletion
- **WHEN** any actor force-pushes to or deletes `main`
- **THEN** the remote rejects the change

#### Scenario: Linear history
- **WHEN** a pull request is merged
- **THEN** it is squash-merged or rebase-merged, and no merge commit lands on `main`

#### Scenario: Required check name
- **WHEN** `.agent/main-ruleset.json` is read
- **THEN** it requires the CI job named `check` and allows no bypass actors

### Requirement: Deploy checks are read-only
The system SHALL let agents query Netlify deploys only through an allowlist of read operations.

#### Scenario: Allowed operation
- **WHEN** an agent requests `listSiteDeploys`, `getSite`, `getDeploy` or `getSiteDeploy`
- **THEN** the request runs

#### Scenario: Any other operation
- **WHEN** an agent requests any other Netlify operation
- **THEN** the command refuses and lists the allowed operations

### Requirement: One command verifies a change
The system SHALL provide `scripts/verify.sh`, which runs the script tests, format check, lint, Rust tests, type check and `trunk build`, and SHALL work both inside `devenv shell` and with only the PATH of a daemon run.

#### Scenario: Interactive run
- **WHEN** `devenv shell -- bash scripts/verify.sh` runs on a clean checkout
- **THEN** every step passes and the script exits 0

#### Scenario: Daemon PATH
- **WHEN** `bash scripts/verify.sh` runs with the installed daemon `env.PATH` and no `devenv shell`
- **THEN** every step passes and the script exits 0

#### Scenario: Missing tool
- **WHEN** `cargo`, `trunk` or `python3` is not on PATH
- **THEN** the script exits 1 and names the missing tool

### Requirement: The agent skill calls the platform wrapper
The system SHALL name the commit wrapper in `.claude/skills/agent-git/SKILL.md` by its absolute path, for commit, push and pull request, so the sandbox exclusion matches.

#### Scenario: Wrapper path in the skill
- **WHEN** the skill's commands are read
- **THEN** each wrapper call starts with `bash` and the wrapper's absolute path

#### Scenario: No in-repo wrapper
- **WHEN** the skill is read
- **THEN** it names no wrapper script inside this repo

### Requirement: Daemon-run differences are stated in CLAUDE.md
The system SHALL state in an `Agent runs` section of `CLAUDE.md` the verify command, that `devenv shell` is unavailable, and which tools daemon runs lack.

#### Scenario: Verify command
- **WHEN** an agent reads the `Agent runs` section
- **THEN** it finds `bash scripts/verify.sh` and an instruction not to run `devenv shell`

#### Scenario: Unavailable tools
- **WHEN** an agent reads the `Agent runs` section
- **THEN** it finds that `trunk serve`, Lighthouse and the Netlify CLI are unavailable
