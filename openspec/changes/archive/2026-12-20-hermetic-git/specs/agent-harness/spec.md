## MODIFIED Requirements

### Requirement: Harness tests and checks are separate
The system SHALL provide hermetic tests that exercise each module's behavior and checks that compare existing state with what it must agree with, SHALL group both by module, and SHALL run machine and network checks only when asked.

#### Scenario: Tests are hermetic
- **WHEN** the harness tests run in an environment with no installed harness, no credentials, no network and no git identity
- **THEN** they pass, and the runner ignores the machine's git configuration so they behave the same on any host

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
