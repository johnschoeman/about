# Design

## Context

The platform's specs are adapted from about's, not copied. Compared with about's `agent-harness` spec, the platform spec lacks "Main changes only through pull requests" (a property of this repo's ruleset) and "Harness files live under one directory" (about's layout). It adds "Spec scenario coverage is reported". The platform `agent-sandbox` spec generalizes the toolchain PATH requirement. Nothing in the platform covers Netlify deploy checks. See proposal.md.

`docs/policies/README.md` maps each policy to a spec path. Four rows name `agent-harness` or `agent-secrets`.

## Goals / Non-Goals

**Goals:**
- Every requirement in the removed specs has one owner after the change: the platform spec or `agent-consumer`.
- No live doc points at a removed spec.

**Non-Goals:**
- Editing the harness repository. Another session works there. Gaps found are filed as tickets.
- Deleting `agent-harness/`. T-81 does that. Its README, layout check and header comments name the removed specs until then.
- Deciding where `netlify-readonly.sh` lives (T-83). The "Deploy checks are read-only" requirement stays in `agent-consumer` whichever repo holds the script.

## Decisions

**Move two requirements, drop one, remove the rest.**
- "Main changes only through pull requests" and "Deploy checks are read-only" move to `agent-consumer`. They describe this repo's ruleset and tooling. The platform does not own them.
- "Daemon runs can build the site" is dropped. The platform spec covers the PATH and cache part for any consumer. `agent-consumer`'s verify requirement covers this repo's part.
- Every other requirement is removed. The platform spec has an adapted copy.
- Alternative: keep thin `agent-harness` and `agent-secrets` specs holding one requirement each. Rejected: a spec name that suggests the harness lives here.

**Policies table points at the platform specs by repo and path.** A policy row names the harness spec by capability. The rows for `main` protection and deploy checks name `agent-consumer`. The platform is private, so the pointer is a path for the owner, not a link.

**Glossary terms: remove here, file the gap in the platform.** The platform glossary defines Guardrail, Check and Eval. It lacks Harness, Workflow, Protected secret, Sanctioned reader, Test and Tier. About's definitions are the source for a platform ticket. The about glossary keeps a one-line pointer.

## Risks / Trade-offs

- The platform spec is private, so a public reader of about cannot follow the pointers. → The pointers say where the spec lives. The consumer contract that matters to this repo is in `agent-consumer`.
- Until T-81 lands, `agent-harness/` headers and the layout check name specs that no longer exist. → The layout check is the only machine check that reads a spec path. Update it in this change, or leave it failing only if T-81 follows immediately. Tasks update it.
- Removing requirements loses scenario text that the old harness tests cite. → The tests are deleted with `agent-harness/` in T-81, and the platform has its own.
