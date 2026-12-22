# agent-consumer Specification

## Purpose

What the about repo provides so the Multica engineering agent can work in it: its profile, protection of `main`, one verify command, the wrapper skill and the daemon-run notes.

## Requirements

### Requirement: The repo declares its agent rules in a profile
The system SHALL carry `.agent/profile.json` at the repo root, and every path the profile names SHALL exist in the repo.

#### Scenario: Valid profile
- **WHEN** the agent profile check runs on this checkout
- **THEN** it reports the profile valid and its paths present

#### Scenario: Missing referenced file
- **WHEN** the profile names a ruleset or skill path that does not exist
- **THEN** the profile check fails and names the file and field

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

### Requirement: The agent skill names the commit wrapper
The system SHALL have `.claude/skills/agent-git/SKILL.md` direct agents to commit, push and open pull requests only through the wrapper command given in their agent instructions, and SHALL name no wrapper script of its own.

#### Scenario: Wrapper path in the skill
- **WHEN** the skill's commit, push and pull request steps are read
- **THEN** each says to run the wrapper command from the agent instructions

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

### Requirement: Tracked files name no machine-local path
The system SHALL keep absolute home-directory paths out of tracked files, other than OpenSpec files and blog posts.

#### Scenario: Search for a home path
- **WHEN** a search for an absolute home-directory path runs over tracked files outside `openspec/` and `content/blog/`
- **THEN** it finds nothing

### Requirement: The repo lists what the agent can do
The system SHALL carry `docs/agents/capabilities.md` with granted, planned and denied capability tables. The list is exhaustive: a capability that is not listed is not granted.

#### Scenario: Tables present
- **WHEN** a reader opens `docs/agents/capabilities.md`
- **THEN** it holds a granted, a planned and a denied table
- **AND** it states that a capability not listed is not granted

#### Scenario: Unlisted capability
- **WHEN** the agent needs something the list does not grant
- **THEN** the agent reports the need on the issue and does not attempt it

### Requirement: Each capability row can be checked
The system SHALL give every granted row a command or tool that proves the capability and every planned row a ticket link.

#### Scenario: Granted row
- **WHEN** a row is in the granted table
- **THEN** it names the command or tool that uses the capability

#### Scenario: Planned row
- **WHEN** a row is in the planned table
- **THEN** it links the ticket that will deliver it

### Requirement: Grants change the list in the same change
The system SHALL update `docs/agents/capabilities.md` in the same change that grants or removes an agent capability.

#### Scenario: New capability granted
- **WHEN** a change grants the agent a new capability
- **THEN** that change moves its row to the granted table with a proof command

### Requirement: Agent runs links the capabilities list
The system SHALL link `docs/agents/capabilities.md` from the `CLAUDE.md` "Agent runs" section.

#### Scenario: Link present
- **WHEN** the "Agent runs" section is read
- **THEN** it links the capabilities list and says the list is exhaustive
