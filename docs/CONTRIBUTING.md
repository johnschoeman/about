# Contributing

## Setup

1. Enter the dev environment: `devenv shell`
2. Start the dev server: `trunk serve`

## Verify

Run before opening a PR:

- `bash scripts/verify.sh`: script tests, format, lint, Rust tests, type check and build.

## Commits

Summary line, then `Why:` and `This commit:` sections. See CLAUDE.md, Git Workflow.

Agents follow the same format and commit through the wrapper in the `agent-git` skill.
Details: `.claude/skills/agent-git/SKILL.md`.

## Pull requests

Before opening:

- Run the Verify commands.
- Add or update a spec under `openspec/` for new or changed behavior. Check its scenarios before opening.

Review:

- Rust nightly, edition 2024.
- `mod.rs` files re-export modules.
- Component filenames are snake_case and match the component name.
- Tailwind utility classes live inline in `view!`.
- Register new routes in `app.rs` and update the route list in CLAUDE.md.
- Leave `netlify.sh` and `netlify.toml` unchanged unless intended.
- Keep work history, home and resume content consistent.

Description: why, what changed, how verified.
