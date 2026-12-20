# Markdown Standard

Conventions for Markdown in this repo: filenames, structure, formatting and docs voice.

## File and Directory Conventions

| Rule | Detail |
| --- | --- |
| Hyphenated filenames | `coding-conventions.md`, never `coding_conventions.md`. Names that tools fix stay: `CLAUDE.md`, `GLOSSARY.md`, `SKILL.md`, `.github/pull_request_template.md`. |
| Every directory of documents has a `README.md` | It is that directory's table of contents. Read it before drilling into files. Exempt: `.claude/`, `.github/`, `openspec/` (specs and archived changes) and a directory that holds one tool-defined file. |
| One concept per file | Split a file that covers two unrelated topics. |

## Formatting Rules

| Rule | Detail |
| --- | --- |
| ATX-style headings | Use `#`, `##`. Never Setext underline headings. |
| Dash bullets | Use `-` for unordered lists, not `*` or `+`. |
| No hard tabs | Indent with spaces. |
| No trailing spaces | Strip trailing whitespace. |
| Consistent fenced code blocks | Use triple-backtick fences. Do not mix fence styles in a file. |

## Docs Voice

| Rule | Detail |
| --- | --- |
| Action first | Lead with what to do. Put reference content (how it works, why) after. |
| Short declarative sentences | No embedded motivation or justification inline. |
| No transitional prose between sections | Headers carry the structure. |
| Omit soft constructions | Avoid "this allows you to", "which enables", "in order to". State the action. |
| No repetition | Do not repeat content in multiple sections. |

## Instruction Readability

Applies to markdown that tells a reader what to do: skill files, READMEs, runbooks, rules and agent instructions.

| Rule | Detail |
| --- | --- |
| One action per sentence | Each sentence or bullet holds one action. |
| Short sentences | Split long sentences. Aim for 25 words or fewer. |
| No nesting | Remove nested clauses and parenthetical asides. Put background in its own sentence after the action. |
| No conditional preamble | State the action first. Put the condition after it or in its own sentence. |
| Numbered steps for sequences | Use a numbered list when order matters. Use bullets when it does not. |
| Plain language | Use direct verbs. Say "run", not "you might run". |
| Complete the step in place | Do not defer a step to "described later". |

Reference tables, specs, quoted text and code blocks are exempt.

## Rules

- When voice rules conflict with clarity on a complex topic, prefer clarity.
- Report a readability violation as `improvement`. Report one long sentence as `minor`. Never report either as `critical`.

## Examples

Flag the heading `## Setup` followed by `=====`: headings are ATX-style.

Flag `api_reference.md`: rename it `api-reference.md`.

Flag this line: "To install, after downloading and extracting the archive into a directory you have write access to, you might run the installer." It holds three actions in one nested sentence with a hedged verb. Rewrite:

1. Download the archive.
2. Extract it to a directory you can write to.
3. Run the installer.

## Exclusions

- Prose style for code comments, commit messages and PR descriptions.
- Markdown linting. This repo has no markdownlint config.
