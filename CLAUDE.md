# CLAUDE.md

Personal site for John Schoeman. Built with the Leptos web framework (Rust/WASM), client-side rendered, styled with Tailwind CSS v4, and deployed to Netlify.

## Purpose

An online presence where people learn about John, professionally and, to some extent, personally.

Audience:
- Recruiters and hiring managers.
- Other developers.
- Artists and community members.
- People John wants to work with and share with.

Guidelines:
- Write as John, in first person and plain prose. This is not a product page. Do not sell.
- Keep pages simple and easy to glance.
- Do not repeat the resume. It lives at `/resume`.
- Cover the whole person: work history, blog, doodles, art.
- Publish counts and percentages only. No dollar figures, customer or colleague names, internal repo names, or non-public information.
- Keep private job-search material (resume variants, cover letters) in the private notes vault, never in this repo.

## Development Commands

```bash
trunk serve           # Start development server with hot reload
trunk build           # Development build
trunk build --release # Production build
cargo check           # Type check
cargo clippy          # Lint
cargo fmt             # Format
devenv shell -- lighthouse  # Release build + Lighthouse (mobile, desktop) on every route
devenv shell -- lighthouse https://www.johnschoeman.com  # Audit the live site (or use /audit-production)
```

Lighthouse runs `npx lighthouse@13.7.0` against system Chrome (`CHROME_PATH`) using the public npm registry. Reports are written to `.local/lighthouse/`, or `.local/lighthouse-live/` for a URL (both gitignored). Update the pinned version in `devenv.nix` to upgrade.

## Repository Structure

```
src/
  main.rs                          # Entry point, mounts App to body
  app/
    app.rs                         # Root component with Router and routes
    header.rs                      # Navigation bar (desktop + mobile)
    footer.rs                      # Social links footer
    mod.rs
    pages/
      home/
        home.rs                    # Landing page
        ortho_board_doodle.rs      # Interactive cell automaton doodle on home
      doodles/
        doodles.rs                 # Index of all doodles (internal + external)
        increment_doodle.rs        # Increment doodle (hosted in this app)
      work_history/
        work_history.rs            # Work history page
        work_history_header.rs
        work_summary.rs
        full_timeline.rs
        detailed_experience.rs
index.html          # Trunk entry HTML (data-trunk directives)
input.css           # Tailwind entry point (@import "tailwindcss")
netlify.toml        # Netlify build config
netlify.sh          # Netlify build script (installs trunk + tailwindcss, runs trunk build)
rust-toolchain.toml # Nightly Rust toolchain, wasm32-unknown-unknown target
.cargo/config.toml  # Sets getrandom_backend="wasm_js" rustflag
public/             # Static assets (favicon)
scripts/            # pr-checks.sh (+ pr_checks.py and test), lighthouse.sh, spa-server.py
agent-harness/      # Multica agent harness: wrappers, hook, config, tests, checks (see its README)
openspec/           # Specs (specs/) and proposed changes (changes/)
docs/               # Agent and contributor docs
```

## Architecture

- **Framework:** Leptos 0.8 with client-side rendering (`csr` feature). Components use `#[component]` macro and `view!` macro for RSX.
- **Routing:** `leptos_router` with `<Router>`, `<Routes>`, `<Route path=path!("/...")>` pattern. Routes: `/`, `/about` (redirects to `/blog`), `/blog`, `/blog/:slug`, `/doodles`, `/doodles/increment`, `/work_history`, `/resume`.
- **Randomness:** Uses `rand` + `getrandom` with `wasm_js` feature for browser-compatible RNG (configured via `.cargo/config.toml` rustflag).
- **Build:** Trunk compiles Rust to WASM, processes `data-trunk` link elements in `index.html` for assets and Tailwind CSS.
- **Styling:** Tailwind CSS v4 via Trunk's built-in `tailwind-css` integration. All styling is utility classes in `view!` templates.
- **Deploy:** Netlify with `netlify.sh` build script. Uses Homebrew to install trunk and tailwindcss on the Netlify build image.

## Key Configurations

| File | Purpose |
|------|---------|
| `Cargo.toml` | Rust edition 2024, Leptos CSR, rand with wasm_js getrandom |
| `rust-toolchain.toml` | Nightly channel, rust-analyzer + rustfmt, wasm32 target |
| `.cargo/config.toml` | `getrandom_backend="wasm_js"` rustflag for WASM RNG |
| `index.html` | Trunk directives: rust build, favicon copy, tailwind-css processing |
| `devenv.nix` | Dev shell: pinned trunk 0.22.2, tailwindcss_4, typst, nodejs, Rust nightly with wasm32 target. Scripts `resume-build`, `resume-check`, `lighthouse`. Process `serve` runs `trunk serve` |
| `netlify.toml` | Production build env (`NETLIFY_EXPERIMENTAL_BUILD_RUST_SOURCE`) and a `/*` to `/index.html` rewrite (status 200) for client-side routing |

## Git Workflow

Commit only when the user tells you to. Never commit unprompted. Otherwise remind and suggest.

Never commit on `main`. The ruleset blocks pushes to it. When `git branch --show-current` prints `main`, run `git switch -c <branch>` first, named for the ticket. Then commit.

**Agents (Multica runs):** Assigning an issue to an agent is the request to commit. Work on an `agent/*` branch, compose the message with the `commit-message` skill, commit with `bash agent-harness/agent-git.sh commit -F <file>`, push, and open a PR (see Pull requests). Never commit to `main`. When the work has an issue key, run `multica issue update <KEY> --status in_progress` before anything else. This overrides "commit only when told" for agent runs. Before writing code, shell scripts, docs, specs or workflows, read the matching standard in `docs/standards/`. Follow it unless that is not practical. Say so in the PR when you deviate.

**After significant work:**
1. Run `git status` to see what's actually uncommitted
2. Compose the message with the `commit-message` skill
3. Remind: "You may want to commit these changes"

**Commit message format:**
```
T-NN Concise summary (one line)

Why:

[Brief motivation - what problem this solves]

This commit:

- [Bullet points of actual changes]
- [Only include uncommitted changes, not already-committed work]
```

Start the title with the Multica issue key and a space. The key counts toward the 50 characters.

**Never:** Run git commands that modify history.

## Specs

Acceptance criteria live in OpenSpec specs under `openspec/specs/` (`build`, `deploy`, `blog`, `site-quality`, `agent-harness`, `agent-secrets`, `agent-sandbox`).

- Run verification inside `devenv shell` (prefix: `devenv shell --`).
- Propose new or changed behavior with `/openspec-propose`. Archive finished changes.
- Verify the agent harness with `bash agent-harness/test.sh` (tests) and `bash agent-harness/check.sh` (checks; `--machine` and `--live` add machine and network checks). CI runs both.

## Multica

Issue tracking via the `multica` CLI. Run `multica <command> --help` for usage.

- `--description-file` paths must be inside the cwd, or pass `--allow-external-file`.
- `--output` defaults to `json`. Use `--output table` for readable output.
- Run `multica issue search` before creating an issue to avoid duplicates.
- Never delete issues or change status or assignee unless asked.

## Netlify

Check deploys with `agent-harness/netlify-readonly.sh <operation>`. Allowed: `listSiteDeploys`, `getSite`, `getDeploy <id>`, `getSiteDeploy <id>`.

- The token lives in `~/.config/agent-secrets/netlify.env` (mode `600`, outside the repo). Keys: `NETLIFY_AUTH_TOKEN`, `NETLIFY_SITE_ID`.
- Never print, read or copy the token. Deny rules block `Read` on every protected directory (`agent-harness/config/protected-secrets.json`).
- Netlify has no scoped or read-only tokens. The token has full account access. Create it with a 30-day expiry and revoke it when debugging ends.
- The wrapper allowlist is a guardrail, not a boundary.
- Without the token, detect a finished deploy by polling the live site (`/audit-production` step 1).

## Pull requests

Check a PR with `bash scripts/pr-checks.sh [pr-number | branch]`. Default is the current branch.

- Prints check runs, commit statuses (including the Netlify deploy-preview URL) and the CI job steps.
- Uses the unauthenticated GitHub API. Works for this public repo, limited to 60 requests an hour.
- Audit a preview with `/audit-production` in preview mode.

Push and open PRs only through `agent-harness/agent-git.sh`:

```bash
bash agent-harness/agent-git.sh commit -m "<message>"
bash agent-harness/agent-git.sh push
bash agent-harness/agent-git.sh pr --title "<title>" --body-file <file>
```

- Work on an `agent/*` branch. The script refuses any other branch and never forces.
- Commit with `agent-git.sh commit` (same args as `git commit`). It keeps the bot identity, else authors as `Mika (Multica) <mika@multica.invalid>`. Push refuses other authors.
- The commit message must follow the format in "Git Workflow" (issue key then title, 50 characters in all, `Why:`, `This commit:`, 72-column lines). The command refuses anything else (rule: `agent-harness/commit-format.sh`). Details and an example: `.claude/skills/agent-git/SKILL.md`.
- Never run `git push` directly. The hook blocks it.
- The token lives in `~/.config/agent-secrets/github.env` (mode `600`). Key: `GITHUB_TOKEN`. Never print, read or copy it.
- The token is a fine-grained PAT scoped to this repo (Contents and Pull requests write). Give it a 30-day expiry.
- `agent-harness/config/main-ruleset.json` is the ruleset for `main`: PR required, CI `check` required, no force push or deletion, no bypass. The repo owner applies it.

## Conventions

- Rust nightly, edition 2024
- Module structure uses `mod.rs` files for re-exports
- Component filenames use snake_case matching the component name
- Tailwind utility classes applied directly in `view!` macro templates
- Links and navigation items defined as inline data within components

## Agent skills

### Issue tracker

Multica (`multica` CLI), not GitHub Issues. See `docs/agents/issue-tracker.md`.

### Triage labels

Default five roles, same strings in Multica. See `docs/agents/triage-labels.md`.

### Agent harness

Push, PR, credential and `main` rules for agents: `agent-harness/README.md`. Verify with `bash agent-harness/test.sh` and `bash agent-harness/check.sh`.

### Policies

@docs/policies/security.md

Index: `docs/policies/README.md`.

### Standards

Read the matching standard in `docs/standards/` before writing code, shell scripts, docs or specs. Standards are followed by default, not enforced. Policies must be followed: `docs/policies/README.md`. Terms: `docs/GLOSSARY.md`. Index: `docs/standards/README.md`.

### Domain docs

Single-context. Glossary is at `docs/GLOSSARY.md`. See `docs/agents/domain.md`.
