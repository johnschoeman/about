# Standards

Coding and writing standards for this repo. Agents and people read the same files.

## Files

- [general-code-standard.md](general-code-standard.md) — naming, types and tests, comments, legacy code, composed functions
- [bash-shell-coding-standard.md](bash-shell-coding-standard.md) — shell scripts in `scripts/` and `agent-harness/`
- [github-actions-standard.md](github-actions-standard.md) — workflows in `.github/workflows/`
- [rust-leptos-standard.md](rust-leptos-standard.md) — site code in `src/`
- [testing-standard.md](testing-standard.md) — verifying a change
- [markdown-standard.md](markdown-standard.md) — filenames, formatting, docs voice
- [openspec-spec-standard.md](openspec-spec-standard.md) — specs in `openspec/specs/`

## Standards and policies

A standard is the typical way to do something. Follow it by default. Deviate when it is not practical. A deviation does not block a merge.

A policy must be followed. A change that violates a policy must not be merged. Policies are indexed in `docs/policies/README.md`.

## Reading order

Read the matching standard before writing or reviewing code, scripts, docs or specs.

## Maintenance

- Edit the standard in place. Each file is the whole rule set.
- Keep one rule in one file.
- New code follows the standards. Legacy code follows them when you modify it (see the general code standard).
