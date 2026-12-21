## Why

The `"$MULTICA_CLI_PATH" *` exclusion does not match. Mika ran `"$MULTICA_CLI_PATH" repo checkout` alone in T-58 and it still ran sandboxed. Only the plain `multica` name reaches the daemon.

## What Changes

- Remove the `"$MULTICA_CLI_PATH" *` exclusion.
- Tell agents in the `agent-git` skill to call `multica`, never `"$MULTICA_CLI_PATH"`.
- Installer test expects three exclusions again.

## Capabilities

### New Capabilities

### Modified Capabilities

- `agent-sandbox`: the exclusion list loses the `$MULTICA_CLI_PATH` form.

## Impact

- `agent-harness/config/sandbox.json`, `agent-harness/tests/installer.sh`, `agent-harness/README.md`, `.claude/skills/agent-git/SKILL.md`. Reinstall with `bash agent-harness/install.sh`.
