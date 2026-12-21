# Agent harness design

How the harness lets an unattended Multica agent turn a ticket into a reviewed pull request. Requirements: `openspec/specs/agent-harness/spec.md`. Operating steps: `agent-harness/README.md`. Terms: `docs/GLOSSARY.md`.

## Context

An interactive session has a person approving each risky step. A daemon run has none. The harness replaces that approval with layered rules.

Goals:

- An agent opens a pull request from a ticket with no human in the loop.
- An agent cannot change `main`.
- An agent cannot read or leak a credential.
- Every rule is tested, and the agent's behavior is evaluated.

Non-goals:

- Stopping a determined attacker with local access.
- Managing the Claude Code, Multica or GitHub products themselves.

## Trust model

Five layers. Four are guardrails. One is the boundary.

| Layer | Sees | Stops | Kind |
| --- | --- | --- | --- |
| Hook | Bash command text, before it runs | Force push, push to a non-`agent/*` ref, raw `git commit` in daemon runs | Guardrail (regex) |
| Deny rules | Tool calls: Read, Edit, Bash text | Reads and writes under the secret directories | Guardrail |
| OS sandbox | What a Bash process does | Writes outside the run directory, secret reads, off-list hosts | Guardrail (Bash only) |
| Wrapper (`agent-git.sh`) | Its own arguments | Bad commit format, non-agent authors, non-`agent/*` pushes | Guardrail (holds the token) |
| Ruleset on `main` | Every push to GitHub | Anything to `main` without a PR and CI | Boundary |

The token scope is the second boundary. The GitHub token is a fine-grained PAT for this repo, with a 30-day expiry.

Evaluation order for permission rules: deny, then ask, then allow. The first match wins. A hook cannot override a deny rule.

## Components

```mermaid
flowchart LR
  A[Agent in a Multica run] -->|Bash| H[Hook: block-dangerous-git.sh]
  H --> S[OS sandbox]
  A -->|Read, Edit, Write| D[Deny rules]
  S -->|whole command only| W[agent-git.sh]
  W -->|commit-format.sh| F[Format check]
  W -->|token| G[GitHub]
  G --> R[Ruleset on main]
```

| Component | Path | Role |
| --- | --- | --- |
| Hook | `agent-harness/hooks/block-dangerous-git.sh` | Blocks dangerous git by regex. `--agent` also blocks raw commit. |
| Wrapper | `agent-harness/agent-git.sh` | Commit, push and PR. The only code that holds the GitHub token. |
| Format rule | `agent-harness/commit-format.sh` | Refuses a malformed commit message. |
| Secrets list | `agent-harness/config/protected-secrets.json` | The one list of protected directories and variables. |
| Sync script | `agent-harness/sync-protected-secrets.sh` | Writes the list into the deny rules in `.claude/settings.json`. |
| Installer | `agent-harness/install.sh` | Writes the hook and daemon settings, with the sandbox block, to `~/.config/agent-harness/`. |
| Sandbox config | `agent-harness/config/sandbox.json` | Write paths, hosts and excluded commands. |
| Ruleset | `agent-harness/config/main-ruleset.json` | Source for the `Protect main` ruleset. The owner applies it. |
| Tests, checks, evals | `agent-harness/{tests,checks,evals}/` | Tests are hermetic. Checks detect drift. Evals run the model. |
| Agent skill | `.claude/skills/agent-git/SKILL.md` | Tells the agent the steps. Advice, not enforcement. |

## Flows

### Commit, push and PR

1. The agent claims the issue (`in_progress`).
2. The agent creates an `agent/*` branch.
3. The agent composes a message with the `commit-message` skill.
4. `agent-git.sh commit -F <file>` runs `commit-format.sh`, sets the agent identity and commits.
5. `agent-git.sh push` checks the branch name and authorship against `origin`, then pushes with the token.
6. `agent-git.sh pr` opens the pull request. The agent sets `in_review`.
7. The owner reviews and merges. CI `check` must pass.

Each step has a refusal path with a message that names the fix.

### Secret access (two doors)

One list feeds two layers because each layer sees a different door.

| Way in | Deny rules | OS sandbox |
| --- | --- | --- |
| Bash, recognized file command | Yes (best effort) | Yes |
| Bash, any other program | No | Yes |
| Bash, environment variable | No | Yes (hidden) |
| Read, Grep, Glob | Yes | No |
| Edit, Write | Yes, through the `Read` deny | No |

`check.sh` fails when either copy differs from the list.

### Daemon settings

Daemon runs start above the checkout and do not load `.claude/settings.json`. `install.sh` writes a settings file and `multica agent update --custom-args` points the agent at it. `check.sh --machine` fails when the installed copy differs from the repo.

## Rule ownership

Each rule has an enforcer, which refuses, and advice copies, which the agent reads.

| Rule | Enforcer | Advice |
| --- | --- | --- |
| Commit format | `commit-format.sh` | Two skills, `CLAUDE.md` |
| Push only `agent/*` | Hook regex and wrapper | Skill, `CLAUDE.md` |
| No raw commit (daemon) | Hook in `--agent` mode | Hook message |
| Nothing to `main` unreviewed | Ruleset | Wrapper |

A change to an enforcer needs matching edits to its advice. Nothing checks the advice.

## Decisions

| Decision | Reason |
| --- | --- |
| One wrapper holds the token | Agents never see it. Raw `git push` has nothing to authenticate with. |
| Hook is regex on text | Cheap and gives a clear reason. A guardrail only. |
| Deny rules and sandbox both carry the secrets list | The sandbox covers Bash only. Rules cover the file tools. |
| Raw `git commit` blocked in daemon runs only | Interactive sessions commit with `/commit`. Daemon commits go through the format check. |
| Evals are separate from `test.sh` and `check.sh` | They call the model, cost money and are not deterministic. |
| Evals ignore user settings (`--setting-sources project,local`) | A user-level deny rule failed a scenario for reasons unrelated to the harness. |

## Failure modes

| Failure | Cause | Response |
| --- | --- | --- |
| T-60: push failed with no token | `rm x; agent-git.sh push` is a chain. Sandbox exclusions match whole simple commands only, so the chain stayed sandboxed and hid the token. | Skill and README say to run it alone. The wrapper hints at the cause when the token file is missing. |
| Raw commit bypassed the format check | The hook only blocked push. | The hook blocks raw `git commit` with `--agent`. |
| Agent never set `in_progress` | Nothing told it to claim the issue. | The skill and `CLAUDE.md` say to claim first. An eval checks it. |
| Secret copies drift | Two lists maintained by hand. | One list, a sync script and `check.sh`. |

## Limits

- The hook, deny rules, sandbox and wrapper are guardrails. The ruleset and token scope are the boundary.
- A sandbox exclusion depends on command shape. A chain keeps the command sandboxed.
- Netlify has no scoped token. The Netlify token has full account access, so only `netlify-readonly.sh` uses it.
- Evals cannot cover PR creation, `main` protection, the wrapper's token use or `in_review`. They need GitHub.
- Skill and `CLAUDE.md` copies of a rule can drift from the enforcer unnoticed.

## Open questions

- Which commit workflow rules should the daemon agent share with interactive sessions? Tracked as T-61.
- Can the harness serve several repos and non-coding work? Tracked in T-61.
  - Candidates: the other repos on GitHub and the personal notes vault.
  - Split into a machine-level core (hook, wrapper, secrets list, installer) and a per-repo config (commit format, ruleset, allowed hosts, toolchain `PATH`, skills).
  - Tokens: one fine-grained PAT per repo, chosen by the origin slug. A wider PAT weakens the boundary.
  - Non-coding agents need a separate profile: no git, no wrapper, no ruleset.
  - Separate the portable requirements in the `agent-harness` spec from the repo-specific ones.
