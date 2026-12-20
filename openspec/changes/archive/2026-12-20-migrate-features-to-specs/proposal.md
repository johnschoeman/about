## Why

`.claude/features.json` holds acceptance criteria as step lists with a `passes` flag. Specs hold the same criteria as requirements with scenarios, and sit next to the agent harness spec. One system is easier to keep current.

## What Changes

- Move the 16 `features.json` entries into four specs: `build`, `deploy`, `blog`, `site-quality`.
- Add the deploy and quality requirements learned since the file was written: release build, deep links, compression, Lighthouse targets.
- Remove `.claude/features.json`. Replace its references in `CLAUDE.md` (now a "Specs" section), `.claude/rules/testing.md` and `docs/CONTRIBUTING.md`.

## Capabilities

### New Capabilities

- `build`: the toolchain builds the site for development and release.
- `deploy`: the Netlify build and the live site serve every route.
- `blog`: blog routes, index, post rendering and navigation.
- `site-quality`: Lighthouse scores and layout at supported widths.

### Modified Capabilities

None.

## Impact

- Adds `openspec/specs/{build,deploy,blog,site-quality}/` on archive.
- Removes `features.json` and its documentation after acceptance.
- Out of scope: automated checks for these specs. `scripts/lighthouse.sh` and `/audit-production` already cover most of `site-quality` and `deploy`.
