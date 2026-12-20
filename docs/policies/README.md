# Policies

A policy must be followed. A change that violates a policy must not be merged. Terms: `docs/GLOSSARY.md`.

Each policy has one source. This index lists them and shows what enforces each one. Standards are not policies. See `docs/standards/README.md`.

Policy documents: [security.md](security.md).

## Content

| Policy | Source | Enforced by |
| --- | --- | --- |
| Publish counts and percentages only. No dollar figures, customer or colleague names, internal repo names or non-public information. | `CLAUDE.md`, Purpose | Review |
| Keep private job-search material out of this repo. | `CLAUDE.md`, Purpose | Review |
| Render blog Markdown without executing raw HTML or script. | `docs/policies/security.md` | Review |

## Secrets and deploy

| Policy | Source | Enforced by |
| --- | --- | --- |
| Never commit or hardcode secrets, API keys or deploy tokens. | `docs/policies/security.md` | Review |
| Agents never read protected secrets. | `openspec/specs/agent-secrets/spec.md` | Deny rules, sandbox |
| Confirm with the owner before changing `netlify.toml` or `netlify.sh`. | `docs/policies/security.md` | Review |

## Git and pull requests

| Policy | Source | Enforced by |
| --- | --- | --- |
| Agents push only `agent/*` branches and never force. | `openspec/specs/agent-harness/spec.md` | Hook, `agent-git.sh` |
| `main` changes only through a pull request with a passing `check` job. No force push or deletion. | `openspec/specs/agent-harness/spec.md` | GitHub ruleset |
| Commit messages follow the repo format. | `openspec/specs/agent-harness/spec.md` | `commit-format.sh` through `agent-git.sh` |
| Agent commits carry an agent identity. | `openspec/specs/agent-harness/spec.md` | `agent-git.sh` push guard |

## Specs

| Policy | Source | Enforced by |
| --- | --- | --- |
| A PR that changes governed behavior updates the spec in the same PR, or states "no spec impact" in the description. | This index | Review |
| Edit main specs only through an OpenSpec change. Do not edit a main spec directly, except its Purpose. | This index | Review, `openspec validate --specs` |
| Meet the Lighthouse targets and layout requirements in `site-quality`. | `openspec/specs/site-quality/spec.md` | `/audit-production`, review |

## Adding a policy

1. Put the policy in its source, or in this index when it has none.
2. Add a row here with what enforces it.
3. Prefer a check or a guardrail over review.
