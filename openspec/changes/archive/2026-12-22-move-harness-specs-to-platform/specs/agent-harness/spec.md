# Spec Delta

## REMOVED Requirements

### Requirement: Agents push only agent branches
**Reason**: Owned by the agent harness, maintained outside this repo.
**Migration**: See the `agent-harness` spec in the agent harness repository.

### Requirement: Agents can create and switch branches
**Reason**: Owned by the agent harness, maintained outside this repo.
**Migration**: See the `agent-harness` spec in the agent harness repository.

### Requirement: Main changes only through pull requests
**Reason**: Describes this repo's ruleset, not the platform core.
**Migration**: Moved to the `agent-consumer` spec with the same behavior.

### Requirement: Agents open pull requests with a title and body
**Reason**: Owned by the agent harness, maintained outside this repo.
**Migration**: See the `agent-harness` spec in the agent harness repository.

### Requirement: Agent work is attributable
**Reason**: Owned by the agent harness, maintained outside this repo.
**Migration**: See the `agent-harness` spec in the agent harness repository.

### Requirement: Issue status stays current
**Reason**: Owned by the agent harness, maintained outside this repo.
**Migration**: See the `agent-harness` spec in the agent harness repository.

### Requirement: Agent commit messages follow the repo format
**Reason**: Owned by the agent harness, maintained outside this repo.
**Migration**: See the `agent-harness` spec in the agent harness repository.

### Requirement: Commit format has one executable rule
**Reason**: Owned by the agent harness, maintained outside this repo.
**Migration**: See the `agent-harness` spec in the agent harness repository.

### Requirement: Harness tests and checks are separate
**Reason**: Owned by the agent harness, maintained outside this repo.
**Migration**: See the `agent-harness` spec in the agent harness repository.

### Requirement: Harness files live under one directory
**Reason**: The harness directory is deleted from this repo. Layout rules for the core live in the agent harness repository.
**Migration**: None. `agent-consumer` covers the files this repo keeps.

### Requirement: Agent behavior is evaluated
**Reason**: Owned by the agent harness, maintained outside this repo.
**Migration**: See the `agent-harness` spec in the agent harness repository.

### Requirement: Agents commit only through the sanctioned command
**Reason**: Owned by the agent harness, maintained outside this repo.
**Migration**: See the `agent-harness` spec in the agent harness repository.
