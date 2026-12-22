# Tasks

## 1. Docs and pointers

- [x] 1.1 Delete `docs/design/agent-harness.md`. Replace its entry in `docs/design/README.md` with a pointer to the harness design. Verify: `grep -rn "design/agent-harness" . --include=*.md` finds nothing outside `openspec/changes/archive/`.
- [x] 1.2 Remove the "Agent harness" terms from `docs/GLOSSARY.md` (Harness, Workflow, Guardrail, Protected secret, Sanctioned reader, Test, Check, Eval, Tier). Leave one line pointing at the platform glossary. Verify: the section's terms are gone and the pointer reads correctly.
- [x] 1.3 File a platform ticket to add the six missing terms to the platform glossary, with about's definitions in the description. Verify: the ticket exists under T-62 on the harness board.
- [x] 1.4 Update `docs/policies/README.md`: rows that name `agent-harness` or `agent-secrets` point at the platform spec path, and the `main` protection row points at `agent-consumer`. Verify: no row names a removed spec path.
- [x] 1.5 Update the spec lists in `CLAUDE.md` (Specs section, line naming the verify commands for the harness) and `docs/standards/openspec-spec-standard.md`. Verify: the lists name `agent-consumer` and no removed spec.

## 2. Interim harness references

- [x] 2.1 Update `agent-harness/checks/layout.sh` so it no longer requires `openspec/specs/agent-harness/spec.md`, and update the header comments in `agent-harness/{check,test,eval}.sh` and the README's pinned-locations table. Verify: `bash agent-harness/check.sh` and `bash agent-harness/test.sh` pass.

## 3. Specs

- [x] 3.1 Validate the change. Verify: `openspec validate move-harness-specs-to-platform --strict` passes.
- [x] 3.2 Apply the deltas to the main specs. Verify: `openspec/specs/agent-consumer/spec.md` exists with its six requirements, and `agent-harness`, `agent-secrets` and `agent-sandbox` hold no requirements. Delete the empty spec directories. Verify: `openspec list --specs` shows no removed capability.

## 4. Integration

- [x] 4.1 Run the consumer check and the about checks together. Verify: the harness's profile check passes on this checkout, and `bash agent-harness/test.sh` and `bash agent-harness/check.sh` pass.

## Workflow follow-up

- Archive the change after the branch merges.
- T-81 deletes `agent-harness/` and the remaining references.
