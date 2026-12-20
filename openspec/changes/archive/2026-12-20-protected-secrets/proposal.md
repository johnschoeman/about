## Why

The protected secrets (three directories, four variables) are written by hand in nine files. The check holds its own copy, so it proves the copies match, not that the harness derives from one list.

## What Changes

- Add `scripts/protected-secrets.json`: the directories and variable names.
- Add `scripts/sync-protected-secrets.sh`: writes the secret deny rules into `.claude/settings.json`. `--check` fails when they are stale.
- `scripts/install-agent-harness.sh` derives the sandbox `denyRead`, `credentials.files` and `credentials.envVars` from the list. It gains `--print-settings`.
- `scripts/agent-sandbox.json` drops those fields. The wrapper list stays there as one copy.
- `scripts/harness-check.sh` reads the list instead of its own copies.
- Docs, spec scenarios and `CLAUDE.md` point at the list instead of restating paths.
- `docs/GLOSSARY.md` defines "Protected secret" and "Sanctioned reader".

## Capabilities

### New Capabilities

### Modified Capabilities

- `agent-harness`: add "Protected secrets have one source". Reword two scenarios that restate the paths.

## Impact

- `scripts/`, `.claude/settings.json`, docs and spec. No change to behavior.
- Enforcement proof for the sandbox moves to the T-39 evals.
