# Proposal

## Why

This repo is public. Its skills, docs and spec name a private repository and an absolute path on one machine. They should describe how the Multica engineering agent works here, not how its harness is built or where it lives.

## What Changes

- Remove the private repository name and every machine-local path from tracked files.
- The `agent-git` skill tells the agent to run the commit wrapper named in its agent instructions. The exact command lives in those instructions, not in the repo.
- Drop `allowWrite` from `.agent/profile.json`. It named a workspace path on one machine.
- Reword the `agent-consumer` spec so it names no private repository or path.
- Add a requirement that tracked files carry no absolute home path.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `agent-consumer`: the profile requirement and the wrapper-skill requirement are reworded, and a new requirement bans machine-local absolute paths.

## Impact

- `.claude/skills/`, `CLAUDE.md`, `docs/`, `.agent/profile.json`, `scripts/verify.sh`, the archived T-82 change.
- The agent's instructions must carry the wrapper command. Until the private harness supplies it, the owner sets it by hand.
- The profile can no longer grant the sandbox write access to the workspace git store. The harness must supply that path from its own configuration before the agent can commit.
