## Why

The "writing and talks" list on `/blog` had no dates and a different layout from the posts list. The two lists read as unrelated.

## What Changes

- Each "writing and talks" entry shows a date, a linked title and its label.
- Entries are ordered newest first.
- Both lists share one entry layout.
- The blog spec requirement "Blog index lists posts newest first" covers both lists.

## Capabilities

### New Capabilities

### Modified Capabilities

- `blog`: modify one requirement.

## Impact

- `src/app/pages/blog/blog.rs`, `openspec/specs/blog/spec.md`.
