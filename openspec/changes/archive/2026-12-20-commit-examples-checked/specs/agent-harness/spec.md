## MODIFIED Requirements

### Requirement: Commit format has one executable rule
The system SHALL implement the commit message format in one script that any caller can run on a message file, and the sanctioned commit command SHALL use it.

#### Scenario: Check a message without committing
- **WHEN** someone runs the format script on a message file
- **THEN** it exits 0 for a conforming message, or exits 1 and names each broken rule

#### Scenario: Documented example conforms
- **WHEN** the harness check runs
- **THEN** the example in the `agent-git` skill and every example in the `commit-message` skill's reference pass the format script, or the check fails

#### Scenario: Sanctioned commit uses the same rule
- **WHEN** an agent runs the sanctioned commit command with a message the format script refuses
- **THEN** the command refuses with the script's reason and does not commit
