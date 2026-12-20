## Why

T-57 ran `"$MULTICA_CLI_PATH" repo checkout <url>`, the form the daemon prompt gives. The `multica *` exclusion may not match it, so the command ran sandboxed and could not reach the daemon on localhost.

## What Changes

- Exclude `"$MULTICA_CLI_PATH" *` from the sandbox, beside `multica *`.
- Tell agents in the `agent-git` skill to use `multica` and to run `repo checkout` as its own command.
- Installer test expects four exclusions.

## Capabilities

### New Capabilities

### Modified Capabilities

- `agent-sandbox`: the exclusion list gains the `$MULTICA_CLI_PATH` form.

## Impact

- `agent-harness/config/sandbox.json`, `agent-harness/tests/installer.sh`, `agent-harness/README.md`, `.claude/skills/agent-git/SKILL.md`. Reinstall with `bash agent-harness/install.sh`.
