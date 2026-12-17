# ADR Format

Use this format only for a repo with no ADR convention. Evolv Confluence ADRs use `/evolv-sdlc:adr-write`.

## Location and Numbering

- Store ADRs in `docs/adr/` as `0001-slug.md`, `0002-slug.md`.
- Scan `docs/adr/` for the highest number. Increment by one.
- Ask before creating `docs/adr/`.

## Template

```md
# {Short title of the decision}

{1-3 sentences: context, decision, and why.}
```

One paragraph is enough.

## Optional Sections

Add only when they carry real value.

- **Status** frontmatter: `proposed | accepted | deprecated | superseded by ADR-NNNN`.
- **Considered Options**: when the rejected alternatives are worth remembering.
- **Consequences**: when downstream effects are non-obvious.

## When to Offer an ADR

All three must hold:

1. **Hard to reverse.** Changing course later has a meaningful cost.
2. **Surprising without context.** A future reader will ask why.
3. **A real trade-off.** There were genuine alternatives.

### What Qualifies

- Architectural shape. A monorepo. An event-sourced write model.
- Integration patterns between contexts. Domain events instead of synchronous HTTP.
- Technology choices with lock-in. Database, message bus, auth provider, deployment target.
- Boundary and scope decisions. Which context owns which data. Explicit no-s count.
- Deliberate deviations from the obvious path. Manual SQL instead of an ORM.
- Constraints invisible in the code. Compliance limits. Partner API contracts.
- Rejected alternatives with a non-obvious rejection.
