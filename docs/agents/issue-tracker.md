# Issue tracker: Multica

Issues live in Multica. Use the `multica` CLI. Pass `--output table` for readable output.

## Conventions

- Search before creating: `multica issue search <term>`.
- Create: `multica issue create --title "..." --description-stdin`. Pass `--priority`, `--project` and `--parent` as needed.
- Fetch: `multica issue get <KEY> --output table`.
- Comment: `multica issue comment add <KEY> --content-stdin`.
- Labels: `multica issue label`. See `triage-labels.md` for the role strings.
- Pass multi-line text through `--description-stdin` or `--content-stdin`. `--description-file` only reads paths inside the cwd unless `--allow-external-file` is set.
- Statuses: `backlog`, `todo`, `in_progress`, `in_review`, `blocked`, `done`, `cancelled`.
- Never delete issues or change status or assignee unless asked.

## When a skill says "publish to the issue tracker"

Create a Multica issue.

## When a skill says "fetch the relevant ticket"

Run `multica issue get <KEY>`. The user passes the key (for example `T-27`).

## Wayfinding operations

Used by `/wayfinder`.

- **Map**: a parent issue. Its body holds Notes, Decisions-so-far and Fog.
- **Child ticket**: a sub-issue created with `--parent <map KEY>`. The question is in the body.
- **Blocking**: `--blocked-by <KEY>`. A ticket is unblocked when every blocker is `done`.
- **Frontier**: `multica issue children <map KEY>`. Take the open, unblocked, unassigned issue with the lowest number.
- **Claim**: `multica issue update <KEY> --status in_progress` before any work.
- **Resolve**: comment the answer, set the child to `done`, then append a pointer to the map's Decisions-so-far.
