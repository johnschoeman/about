## 1. Hook

- [x] 1.1 Add `--agent` mode that blocks `git commit` and names `agent-git.sh commit`
- [x] 1.2 Register the hook with `--agent` in the daemon settings

## 2. Verify

- [x] 2.1 Test blocked, allowed and interactive cases in `tests/hook.sh` and `tests/installer.sh`
- [x] 2.2 `commit-format` eval passes
- [ ] 2.3 Rerun `bash agent-harness/install.sh` and `check.sh --machine` after merge
