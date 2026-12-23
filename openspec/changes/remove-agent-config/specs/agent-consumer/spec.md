# Spec Delta

## REMOVED Requirements

### Requirement: The repo declares its agent rules in a profile
**Reason**: The agent platform holds the profile. This repo carries no `.agent/` directory.
**Migration**: None.

### Requirement: The agent skill names the commit wrapper
**Reason**: The agent platform supplies the `agent-git` skill. This repo carries no copy.
**Migration**: None.

## MODIFIED Requirements

### Requirement: Main changes only through pull requests
The system SHALL reject any push to `main` that is not a merged pull request with the CI check passing, for every actor including the repository owner.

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
- **WHEN** the ruleset on `main` is read
- **THEN** it requires the CI job named `check` and allows no bypass actors
