# OpenSpec Spec Standard

Rules for writing and maintaining durable behavior specs in `openspec/specs/`. Agents build against them and validate against them.

## Definition

| Spec is | Spec is not | Signals |
| --- | --- | --- |
| A durable, normative statement of current behavior for one capability | A task list, work plan or migration plan | checkbox, TODO, phase, milestone, "next steps" |
| Read by agents to build new functionality | A design doc or proposal | architecture, alternatives, approvals |
| Read by agents to validate existing functionality | An ADR | "we decided", rationale, tradeoffs |
| Updated in the same PR as the behavior it describes | A how-to or README | step-by-step usage, onboarding |

## Folder Structure

| Rule | Detail |
| --- | --- |
| Path | `openspec/specs/<capability>/spec.md` |
| Depth | One level. No domain directories. |
| Capability | One directory per capability. One concept per capability. |
| Naming | Name a capability for a durable behavior. Never for a change, ticket or feature. Do not use a ticket key, `add-`, `fix-`, `new-`, or the name of the change that introduced it. |
| Filenames | Directory names are lowercase and hyphenated. The spec file is always `spec.md`. |
| Size | Split a spec that passes about 15 requirements. |
| Merge | Merge two specs that govern the same files and change together. |

Current capabilities: `agent-harness`, `agent-sandbox`, `agent-secrets`, `blog`, `build`, `deploy`, `site-quality`.

## Body Format

| Section | Required | Detail |
| --- | --- | --- |
| `# <capability> Specification` | Yes | Capability name, for example `build` |
| `## Purpose` | Yes | One short paragraph: what the capability does and for whom |
| Domain sections | No | Optional reference sections between Purpose and Requirements |
| `## Requirements` | Yes | One `### Requirement: <Name>` block per requirement |
| `## Out of Scope` | No | Bullets naming adjacent behavior this spec does not cover. Include it when a reader could mistake adjacent behavior for in scope. |

Requirement rules:

| Rule | Detail |
| --- | --- |
| One behavior | Each requirement states one behavior using SHALL. Keep the description to 500 characters or fewer. Put detail in scenarios. |
| Scenarios | Each requirement has at least one `#### Scenario: <Name>`. |
| Scenario steps | Bullets using bold **WHEN**, **THEN** and **AND**. |
| Testable | A reader can check each scenario against the system without interpretation. |
| Current behavior | Requirements describe what the system does now. |

Example:

```markdown
# build Specification

## Purpose

How the site is built for development and release.

## Requirements

### Requirement: Code compiles for the browser target

The system SHALL compile for `wasm32-unknown-unknown` with no errors.

#### Scenario: Type check

- **WHEN** `cargo check --target wasm32-unknown-unknown` runs
- **THEN** it exits 0

## Out of Scope

- Deployment
```

## Writing Requirements

- Lead with the outcome. One condition per WHEN. One result per THEN.
- Replace "behaves as before" and similar with the stated behavior.
- Drop scenarios that describe removed code or a step that no longer exists.
- Name the real file and command.
- State each behavior once, in the capability that owns it. Point to the owner instead of repeating it.
- Give each rule one home.
- Keep a requirement that governs a README or index in the capability it documents.

## Content Rules

| Banned | Detail | Signals |
| --- | --- | --- |
| Task or checklist state | No `- [ ]` or `- [x]` items | checkbox, done, todo |
| Plans | No work plans, phases, milestones or migration steps | phase 1, rollout, next steps, migrate |
| In-flight language | No "currently", "will be", "planned", "soon", "temporary" | planned, upcoming, not yet |
| Dates and status | No dates, ticket status or "as of" claims | as of, Q3, sprint |
| Rationale | No "why we decided". Link an ADR from Purpose if needed. | because, we chose, tradeoff |
| Filler | No restating the title, marketing adjectives, hedging or summaries of the spec | robust, seamless, comprehensive, generally, typically |
| Duplication | State each behavior once | repeated requirement, same scenario twice |
| Implementation detail | Name interfaces and observable behavior, not internal code structure | function names, private modules |

## Maintenance

| Rule | Detail |
| --- | --- |
| Same PR | A PR that changes governed behavior updates the spec in that PR, or states "no spec impact" in the PR description. |
| Changes | Edit main specs through an OpenSpec change that carries delta specs. Do not edit a main spec directly, except its Purpose section. |
| Archive | Run `openspec archive <name> --yes`, then `openspec validate --specs`. |
| Deprecation | Remove a capability through a change that removes its requirements. Delete the empty directory after archive. Do not delete spec files directly. |

### Moving behavior

- Move a requirement with a REMOVED entry in the old spec and an ADDED entry in the new one. Name the new home in each REMOVED entry.
- Rename a requirement that loses scenarios. Archive refuses a MODIFIED block that drops scenarios.
- Diff every old scenario against its new home before archive.

## Rules

- When a spec and the implementation disagree, treat it as a defect. Fix whichever is wrong in the same PR.
- When content is a plan, task or in-progress migration, put it in a Multica ticket. Do not put it in a spec.
- When a requirement cannot be written as a testable scenario, rewrite the requirement or drop it.
- Report a layout or naming violation as `improvement`. Report a cosmetic gap as `minor`. Never report one as `critical`.

## Examples

Refuse: "Add a checklist of build migration tasks to `openspec/specs/build/spec.md`". Task lists are banned in specs. Write them as a Multica ticket.

Rewrite `- [ ] The job passes` under Acceptance Criteria as a `### Requirement:` block with a SHALL statement and a `#### Scenario:` using WHEN and THEN.

## Exclusions

- Design documents and proposals.
- Decision records. ADRs live in `docs/adr/`.
- Archived changes in `openspec/changes/archive/`. They are history.
