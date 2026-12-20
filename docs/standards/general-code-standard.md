# General Code Standard

General coding conventions for this repo. Language-specific rules live in the language standards.

## Simplicity

- Implement only what is requested. No speculative features.
- Match existing patterns before inventing new ones.
- Use early returns to reduce nesting.
- Keep functions under about 40 lines and files under about 500 lines.
- Keep one concept per file. Split a file that does two unrelated things.
- Prefer hand-rolled parsing over a crate for a simple, fixed-shape format, such as blog front matter. This avoids WASM compatibility risk and bundle growth.

## Naming

Name things for the domain, not the implementation. Name folders for the feature.

| Do | Avoid |
| --- | --- |
| `work_history/`, `doodles/`, `blog/` | `utils/`, `helpers/` |
| `full_timeline`, `detailed_experience` | `list_view`, `data_component` |

Naming is thoughtful and time-boxed. It is not a full DDD methodology.

## Types and Tests

- Write types before implementations. Types ensure soundness: what the program will not do.
- Write tests before implementations where the code is testable, such as harness scripts and pure functions.
- Verify UI by hand against the specs. The site has no automated UI tests.
- When types and tests compete for limited time, prefer types.

## Style

Favor small pure functions. Push I/O and mutation to the edges.

## Composed Functions

- Split work into small functions. Each does one task.
- Name each function after the domain concept it handles, such as `heading`, `output`, `publish_verdict`. Do not name it after the mechanism.
- Write one main function that composes them. It reads as the sequence of steps.
- Keep decisions in the main function. Keep formatting and I/O in the helpers.
- Keep side effects at the edges, such as the output function or the entry point.

## Comments

Before adding a comment, ask in order:

1. Could this code be refactored to avoid needing the comment?
2. Could this explanation go in the commit message instead?
3. Could a better name replace the comment?

Comment the *why*, only when it is not obvious. Do not leave `TODO` comments. Create a Multica ticket that describes the work.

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

## Legacy Code

- All new code follows the current standards.
- Modernize legacy code you modify for new work.
- Leave legacy code as is where modernizing is too costly or risky. Examples: broad refactors, cross-module changes, code without tests.
- Update whole functions, not individual lines. Do not mix styles inside one function.
- Keep modernization-only changes out of unrelated feature commits.
