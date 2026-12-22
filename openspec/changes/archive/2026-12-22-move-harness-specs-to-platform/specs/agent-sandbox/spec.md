# Spec Delta

## REMOVED Requirements

### Requirement: Harness applies to daemon runs
**Reason**: Owned by the agent harness, maintained outside this repo.
**Migration**: See the `agent-sandbox` spec in the agent harness repository.

### Requirement: Daemon runs are sandboxed
**Reason**: Owned by the agent harness, maintained outside this repo.
**Migration**: See the `agent-sandbox` spec in the agent harness repository.

### Requirement: Daemon runs can build the site
**Reason**: The platform spec covers the toolchain PATH and cache for any consumer. This repo's part is the verify command.
**Migration**: See the `agent-sandbox` spec in the agent harness repository and the verify requirement in `agent-consumer`.
