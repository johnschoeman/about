## ADDED Requirements

### Requirement: Harness checks are grouped by module and tiered
The system SHALL group the harness checks by module, run only hermetic checks by default, and run machine and network checks only when asked.

#### Scenario: Default run on a fresh checkout
- **WHEN** the harness check runs with no options in an environment with no installed harness and no credentials
- **THEN** it passes, and the checks that need the machine or network are reported as skipped

#### Scenario: Opt-in tiers
- **WHEN** the harness check runs with `--machine` or `--live`
- **THEN** it also checks the installed harness copy and credential file modes, or the ruleset on GitHub, and fails when they differ from the repo

#### Scenario: Failure names the module
- **WHEN** a check fails
- **THEN** the run exits non-zero and names the failing module

#### Scenario: CI runs the default check
- **WHEN** a pull request is opened
- **THEN** CI runs the default harness check and the required status fails when it fails
