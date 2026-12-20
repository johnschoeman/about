## Why

Agents (Mika in the local daemon, Claude Code sessions) push branches and open PRs on this repo without supervision. The rules that constrain them live in `CLAUDE.md`, scripts and GitHub settings, with no single testable definition.

## What Changes

- Add a spec for the agent harness: what agents may and may not do.
- Each requirement maps to a deterministic check or a behavioral eval (follow-up work in T-35).

## Capabilities

### New Capabilities

- `agent-harness`: push path, branch rules, credential handling, protection of `main`, read-only deploy checks, and issue status upkeep.

### Modified Capabilities

None.

## Impact

- Adds `openspec/specs/agent-harness/`.
- No code changes. Checks, evals and `docs/agents/harness.md` follow.
- Out of scope: sandbox enforcement (T-31), GitHub App credentials, projects-page work.
