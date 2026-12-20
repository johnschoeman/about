## Why

Hooks and deny rules guard tool calls, but a Bash command can still read token files. The Claude Code sandbox blocks that at the OS level.

## What Changes

- Add `scripts/agent-sandbox.json`: sandbox settings for agent runs (fail closed, deny token paths and env vars, narrow network allowlist, the two wrappers excluded).
- `scripts/install-agent-harness.sh` merges the file into `mika-settings.json`.
- `scripts/harness-check.sh` checks the installed settings carry the sandbox block.
- `docs/agents/harness.md` documents the sandbox and its limits.

## Capabilities

### New Capabilities

### Modified Capabilities

- `agent-harness`: add a requirement that daemon runs are sandboxed.

## Impact

- Mika's settings file and runs. Claude Code 2.1.341 or later.
- User-level settings stay unchanged until the sandbox is reviewed on Mika.
