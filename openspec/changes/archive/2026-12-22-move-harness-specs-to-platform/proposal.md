# Proposal

## Why

The agent harness core now lives in a separate repository, which owns its specs. About keeps copies of `agent-harness`, `agent-secrets` and `agent-sandbox` that will drift and describe code that is being deleted. Two requirements are about this repo, not the platform, and need a home that stays.

## What Changes

- Remove the `agent-harness`, `agent-secrets` and `agent-sandbox` specs. The platform copies are the source of truth.
- Add an `agent-consumer` spec for what this repo owes the platform: the profile, protection of `main`, one verify entry point, the wrapper skill and the daemon-run differences in `CLAUDE.md`.
- Move two requirements into `agent-consumer` with their scenarios kept in intent: "Main changes only through pull requests" and "Deploy checks are read-only".
- Drop "Daemon runs can build the site". The platform's `agent-sandbox` spec covers the PATH and cache behavior. `agent-consumer` covers the verify entry point.
- Delete `docs/design/agent-harness.md`. Leave a pointer to the platform SDD in `docs/design/README.md`.
- Remove the harness terms from `docs/GLOSSARY.md`. Leave a pointer to the platform glossary.
- Update the spec list in `CLAUDE.md` and `docs/standards/openspec-spec-standard.md`.

## Capabilities

### New Capabilities

- `agent-consumer`: what the about repo provides so a platform agent can work in it.

### Modified Capabilities

- `agent-harness`: all requirements removed. "Main changes only through pull requests" moves to `agent-consumer`. The rest are owned by the platform spec.
- `agent-secrets`: all requirements removed. "Deploy checks are read-only" moves to `agent-consumer`. The rest are owned by the platform spec.
- `agent-sandbox`: all requirements removed. They are owned by the platform spec.

## Impact

- `openspec/specs/`: three specs removed, one added.
- `docs/design/`, `docs/GLOSSARY.md`, `CLAUDE.md`, `docs/standards/openspec-spec-standard.md`.
- The `agent-harness/` directory still refers to the removed specs until T-81 deletes it. Its layout check and README name `openspec/specs/agent-harness/`.
- The platform glossary lacks six terms the about glossary defined: Harness, Workflow, Protected secret, Sanctioned reader, Test and Tier. A platform ticket carries them.
