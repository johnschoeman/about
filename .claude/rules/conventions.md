# Coding Conventions

Design conventions that require judgment — things linters can't enforce.

## Universal

- ALWAYS prefer simplicity — implement only what's requested, no speculative features
- ALWAYS match existing patterns in the codebase before inventing new ones
- Use early returns to reduce nesting
- Small functions (<40 lines) and small files (<500 lines)
- Name things for the domain, not the implementation
- One concept per file — if a file does two unrelated things, split it

## Project-Specific

- Module structure uses `mod.rs` files for re-exports
- Component filenames use snake_case matching the component name
- Tailwind utility classes applied directly in `view!` macro templates — no separate CSS files per component
- Links and navigation items defined as inline data within components, not extracted to config files
- Rust nightly, edition 2024 — do not downgrade to stable without checking `rust-toolchain.toml`
- Prefer hand-rolled parsing over adding a crate for simple, fixed-shape formats (e.g. blog front matter) to avoid WASM-compatibility risk and bundle size growth
