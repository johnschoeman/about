## Why

Mika's runs start in `workdir/`, one level above the repo checkout. Claude Code does not load `about/.claude/settings.json` there, so the git hook and the secret deny rules do not apply to daemon runs.

## What Changes

- Add `scripts/install-agent-harness.sh`. It installs the hook and a settings file into `~/.config/agent-harness/`.
- Pass the settings file to Mika with `--settings` through the agent's custom args.
- Add checks to `scripts/harness-check.sh` that the installed copy matches the repo and that the settings file carries the hook and deny rules.
- Document the mechanism in `docs/agents/harness.md`.

## Capabilities

### New Capabilities

### Modified Capabilities

- `agent-harness`: add a requirement that the harness applies to daemon runs.

## Impact

- `scripts/`, `docs/agents/harness.md`, `openspec/specs/agent-harness/spec.md`.
- Mika's agent configuration in Multica (custom args). Applied by the owner.
