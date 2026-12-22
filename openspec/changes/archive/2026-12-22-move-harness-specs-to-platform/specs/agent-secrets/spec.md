# Spec Delta

## REMOVED Requirements

### Requirement: Credentials stay out of the repository and the model context
**Reason**: Owned by the agent harness, maintained outside this repo.
**Migration**: See the `agent-secrets` spec in the agent harness repository.

### Requirement: Agent tokens have least privilege and expire
**Reason**: Owned by the agent harness, maintained outside this repo.
**Migration**: See the `agent-secrets` spec in the agent harness repository.

### Requirement: Deploy checks are read-only
**Reason**: Netlify deploy checks are this repo's tooling, not the platform core.
**Migration**: Moved to the `agent-consumer` spec with the same behavior.

### Requirement: Protected secrets have one source
**Reason**: Owned by the agent harness, maintained outside this repo.
**Migration**: See the `agent-secrets` spec in the agent harness repository.
