# General Code Standard

General coding conventions for this repo. They are defaults. Reliability, testability, readability and maintainability win when they conflict with a convention.

Language-specific rules, such as Rust formatting and lint, live in `.claude/rules/conventions.md` and `rustfmt`/`clippy`.

## Convention Summary

| Convention | Rule | Avoid |
| --- | --- | --- |
| Solve problems | Measure success by problems solved, not code volume | Optimizing for lines of code |
| Mostly-functional style | Favor a [mostly functional style](https://github.com/MostlyAdequate/mostly-adequate-guide) | Bikeshedding category theory |
| Domain-driven naming | Name constructs after real concepts in the site and the work | `utils`, `helpers`, `components` folders |
| Type-driven development | Write types before implementations | — |
| Test-driven development | Write tests before implementations | — |
| Types vs. tests | If forced to choose, spend time on types | — |
| Comments | Describe *why*, not *how*, only when non-obvious. Track work in tickets | Comments restating the code; `TODO` comments |
| Legacy code | New code follows current standards. Modernize legacy code you modify | Standalone modernization mixed into feature work |

## Domain-Driven Naming

| Do | Avoid |
| --- | --- |
| `work_history/`, `doodles/`, `blog/` (feature-named folders) | `utils/`, `helpers/` |
| `full_timeline`, `detailed_experience` | `list_view`, `data_component` |

Naming is thoughtful and time-boxed. It is not a full DDD methodology.

## Type-Driven vs. Test-Driven Development

| Technique | What it ensures | Boundary |
| --- | --- | --- |
| Type-driven development | Soundness: what the program *will not* do | Bottom boundary |
| Test-driven development | Correctness: what the program *will* do | Top boundary |

When types and tests compete for limited time, prefer types.

## Comments

Before adding a comment, ask in order:

1. Could this code be refactored to avoid needing the comment?
2. Could this explanation go in the commit message instead?
3. Could a better name replace the comment?

Do not leave `TODO` comments. Create a Multica ticket that describes the work. Source code does not track work.

**Don't:**

```rust
// Check if the user is signed in, is an admin, and the page is not loading,
// before allowing the edit
if is_signed_in && is_admin && !loading {
    edit();
}
```

**Do:**

```rust
let can_edit = is_signed_in && is_admin && !loading;

if can_edit {
    edit();
}
```

## Composed Functions

- Split work into small functions. Each does one task.
- Name each function after the domain concept it handles, such as `heading`, `output`, `publish_verdict`. Do not name it after the mechanism.
- Write one main function that composes them. It reads as the sequence of steps.
- Keep decisions in the main function. Keep formatting and I/O in the helpers.
- Keep side effects at the edges, such as the output function or the entry point.

## Legacy Code

- All new code follows the current standards.
- Modernize legacy code you modify for new work.
- Leave legacy code as is where modernizing is too costly or risky. Examples: broad refactors, cross-module changes, code without tests.
- Update whole functions, not individual lines. Do not mix styles inside one function.
- Keep modernization-only changes out of unrelated feature commits.

## Further Reading

- ["Mostly" functional style](https://github.com/MostlyAdequate/mostly-adequate-guide)
- [Type-Driven Development](https://blog.ploeh.dk/2015/08/10/type-driven-development/)
- [Test-Driven Development](https://testdriven.io/test-driven-development/)
- [Nuanced TDD](https://thoughtbot.com/blog/nuanced-tdd)
- [CodeAesthetic on comments](https://www.youtube.com/watch?v=Bf7vDBBOBUA)
