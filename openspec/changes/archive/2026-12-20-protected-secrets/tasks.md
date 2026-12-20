## 1. Source and sync

- [x] 1.1 Add `scripts/protected-secrets.json`
- [x] 1.2 Add `scripts/sync-protected-secrets.sh` (write and `--check`); run it

## 2. Installer

- [x] 2.1 Derive the sandbox fields from the list; add `--print-settings`
- [x] 2.2 Remove the derived fields from `scripts/agent-sandbox.json`

## 3. Checks

- [x] 3.1 Replace the three directory loops and the variable loop in `scripts/harness-check.sh`
- [x] 3.2 Compare the live installed file to `--print-settings`

## 4. Docs

- [x] 4.1 Point `docs/agents/harness.md` and `CLAUDE.md` at the list
