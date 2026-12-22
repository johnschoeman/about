# Tasks

## 1. Remove details

- [x] 1.1 Rewrite the `agent-git` and `commit-message` skills so they name no script path and no private repository. Verify: `git grep -n "/home/"` finds nothing in `.claude/`.
- [x] 1.2 Remove the private repository name from `CLAUDE.md`, `docs/`, `scripts/verify.sh` and the archived T-82 change. Verify: a search for the repository name finds nothing outside git history.
- [x] 1.3 Drop `allowWrite` from `.agent/profile.json`. Verify: the profile check still passes.
- [x] 1.4 Reword the `agent-consumer` Purpose. Verify: the main spec names no private repository.

## 2. Verify

- [x] 2.1 Run `bash scripts/verify.sh` and `openspec validate --specs --strict`. Verify: both pass.
