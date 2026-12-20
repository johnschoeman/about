# build Specification

## Purpose

How the site is built for development and release, and the toolchain that does it.

## Requirements

### Requirement: Development environment provides the toolchain
The system SHALL provide `cargo`, `trunk` and `tailwindcss` inside `devenv shell`.

#### Scenario: Tools present
- **WHEN** a developer runs `--version` for each tool in `devenv shell`
- **THEN** all three succeed

### Requirement: Code compiles for the browser target
The system SHALL compile for `wasm32-unknown-unknown` with no errors.

#### Scenario: Type check
- **WHEN** `cargo check --target wasm32-unknown-unknown` runs
- **THEN** it exits 0

#### Scenario: Lint
- **WHEN** `cargo clippy --target wasm32-unknown-unknown` runs
- **THEN** it exits 0, and warnings are acceptable

### Requirement: Trunk produces a site
The system SHALL produce a `dist/` directory from `trunk build`, with Rust compiled to WASM and Tailwind CSS processed.

#### Scenario: Development build
- **WHEN** `trunk build` runs
- **THEN** it exits 0 and `dist/` exists

#### Scenario: Release build
- **WHEN** `trunk build --release` runs
- **THEN** it exits 0 and the WASM bundle is under 2 MB uncompressed
