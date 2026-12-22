# Tasks

## 1. Spec

- [x] 1.1 Validate the delta. Verify: `openspec validate add-agent-capabilities-list --strict` passes.
- [x] 1.2 Check the existing doc and `CLAUDE.md` meet the four requirements. Verify: the doc has three tables, every granted row has a command, every planned row links a ticket, and `CLAUDE.md` links the doc.

## 2. Verify

- [x] 2.1 Run `bash scripts/verify.sh` and `openspec validate --specs --strict`. Verify: both pass.

## Workflow follow-up

- Archive the change after review. The archive syncs the delta into the `agent-consumer` spec.
