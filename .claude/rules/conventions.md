# Coding Conventions

Design conventions that require judgment — things linters can't enforce.

## Universal

See `docs/standards/general-code-standard.md`.

## Project-Specific

See `docs/standards/rust-leptos-standard.md`. Summary:


- Module structure uses `mod.rs` files for re-exports
- Component filenames use snake_case matching the component name
- Tailwind utility classes applied directly in `view!` macro templates — no separate CSS files per component
- Links and navigation items defined as inline data within components, not extracted to config files
- Rust nightly, edition 2024 — do not downgrade to stable without checking `rust-toolchain.toml`
