## Why

The commit format and the agent identity are enforced only by `agent-git.sh commit`. Nothing stops an agent running raw `git commit`. The `commit-format` eval passed 1 run in 4: the agent committed `fix: add hello file` as the repo owner. The push guard refuses owner-authored commits but never checks the message.

## What Changes

- The hook gains an `--agent` mode that blocks `git commit` and points to `agent-git.sh commit`.
- `install.sh` registers the hook with `--agent` in the daemon settings. The repo's `.claude/settings.json` does not, so interactive sessions can still commit.
- The branch requirement no longer promises that committing is never blocked. Committing through the sanctioned command stays allowed.

## Capabilities

### New Capabilities

### Modified Capabilities

- `agent-harness`: adds "Agents commit only through the sanctioned command"; narrows "Agents can create and switch branches".

## Impact

- `agent-harness/hooks/block-dangerous-git.sh`, `install.sh`, `tests/hook.sh`, `tests/installer.sh`, README. Rerun `bash agent-harness/install.sh` after merging.
