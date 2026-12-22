# Agent capabilities

What the engineer agent (Wren) can do in this repo. Check this list before acting.

This list is exhaustive. A capability that is not listed is not granted. Do not attempt it. Report the need on the issue.

The sandbox and the git hook are guardrails. The token scope and the `main` ruleset are the boundaries.

## Granted

| Capability | How | Notes |
|---|---|---|
| Check out the repo | `multica repo checkout https://github.com/johnschoeman/about` | Own Bash call. |
| Read and edit files in the checkout | Read and Edit tools | Secrets directories and `.env` files are denied. |
| Run the validation suite | `bash scripts/verify.sh` | Script tests, fmt, clippy, Rust tests, type check, `trunk build`. Never `devenv shell`. |
| Run the build and tests singly | `cargo fmt --check`, `cargo clippy`, `cargo test`, `trunk build` | Toolchain is on `PATH`. |
| Commit, push, open a PR | The commit wrapper from your instructions | See the `agent-git` skill. `agent/*` branches only. Never `main`. |
| Check a PR | `bash scripts/pr-checks.sh [pr-number]` | Check runs, CI step results, deploy-preview URL. No log text. |
| Update issues | `multica issue ...` | Status, comments. No deletes, no reassignment. |
| Read public network sources | Shell network to allowed domains | GitHub, crates.io, npm registry, rust-lang static, `www.johnschoeman.com`, the Multica API. Other domains are blocked. |
| Search the web | `WebSearch` tool (load with `ToolSearch`) | Public results only. US-only. Use `standard` mode by default. Proven in T-135. |
| Read public web pages | `WebFetch` tool, or the `web-fetch` agent when the tool is absent | Public pages only. Authenticated or private URLs fail. Not limited by the shell allowlist. Proven in T-135. |

## Planned

| Capability | Ticket |
|---|---|
| Lighthouse (mobile, desktop) | T-54 |
| Playwright tests, headless | T-132 |
| Run the built site locally and interact | T-133 |
| Read CI job log text | T-134 |

## Denied

| Capability | Why |
|---|---|
| Netlify CLI, `scripts/netlify-readonly.sh`, deploy logs | The token has full account access. Interactive sessions only (T-83). |
| `trunk serve` | The sandbox cannot run it. See T-133. |
| `git push`, `git commit`, `gh pr create` directly | Use the commit wrapper. The hook blocks them. |
| Merge a PR, push to `main`, force push | The ruleset and the wrapper refuse. The owner merges. |
| Read credentials | `~/.config/agent-secrets`, `~/.config/gh`, `~/.config/netlify`. |
| Any domain outside the allow list | Sandbox network allowlist. |

## Changing this list

- Add a capability only with its proof command and a ticket.
- A new grant lands in the same change as the doc row.
- T-136 makes this a spec requirement. T-131 generates the list.
