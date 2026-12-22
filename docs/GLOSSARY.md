# About

Personal portfolio site for John Schoeman. Leptos (Rust/WASM) client-side app styled with Tailwind CSS v4, deployed to Netlify.

## Language

<!-- Add terms with /domain-update. Format: .claude/skills/domain-update/GLOSSARY-FORMAT.md -->

### Standards and policies

**Standard**:
The typical way to do a kind of work, written down so a decision costs less thought. Follow it by default. Deviate when following it is not practical. A deviation does not block a change.
_Avoid_: rule, convention

**Policy**:
A requirement that must be followed. A change that violates a policy must not be merged.
_Avoid_: rule, standard

### Agents

**Interactive agent**:
A Claude Code session in the owner's terminal. It acts as the owner, with the owner's access, and makes progress while the owner is present. The owner controls its guardrails.
_Avoid_: local agent, assistant

**Daemon agent**:
An autonomous agent started by the Multica daemon. It has limited scope and reaches only what its scoped tokens and generated settings allow. It works without the owner present.
_Avoid_: background agent, bot

**Guardrail**:
A check that steers an agent away from a mistake, such as a hook, a deny rule or a sandbox setting. It can be bypassed by a determined actor. Never the only protection for something that matters.
_Avoid_: control, safeguard

**Boundary**:
A limit enforced outside the agent that it cannot cross, such as the `main` ruleset or a token's scope. Rely on boundaries for what must never happen.
_Avoid_: guardrail, restriction

## Decisions

### Local dev environment: devenv
Local development uses devenv (not rustup) for reproducible tooling. `devenv.nix` provides Rust nightly + wasm32 target (via rust-overlay), trunk, and tailwindcss v4. direnv auto-activates the shell on `cd`. Netlify CI is separate — it uses brew in `netlify.sh`.

### getrandom wasm_js configuration
The `wasm_js` feature is set in `Cargo.toml` on the `getrandom` dependency. The old `.cargo/config.toml` approach (`--cfg getrandom_backend="wasm_js"` rustflag) was deprecated in getrandom 0.3+ and removed. No config.toml is needed.

### rand 0.10 trait import
In rand 0.10, `random_range()` moved from the `Rng` trait to `RngExt`. Import `use rand::RngExt;` (not `use rand::Rng;`). The `rand::rng()` function and `.random_range()` method signatures are unchanged.

### Blog post front matter: hand-rolled parser, no YAML crate
Blog markdown files use `---` delimited front matter with `title`, `date`, and `tags` fields. Parsed by hand in `BlogPost::parse()` (split on `---`, parse `key: value` lines). No YAML crate — the shape is simple and avoids WASM-compatibility risk. Slug is derived from the filename passed to `parse()`, not from front matter.

### Blog post registration
To add a new blog post: create `content/blog/<slug>.md` with front matter, then add one `BlogPost::parse("<slug>", include_str!("..."))` call to `all_posts()` in `blog_posts.rs`. Title, date, and tags come from the markdown file's front matter.

## Learnings

### devenv `languages.rust.channel` requires rust-overlay input
Using `languages.rust.channel = "nightly"` in devenv requires adding the rust-overlay input: `devenv inputs add rust-overlay github:oxalica/rust-overlay --follows nixpkgs`. Without it, `devenv shell` fails with a clear error message telling you to add it.

### devenv direnv integration: use `eval "$(devenv direnvrc)"`
The modern `.envrc` approach (devenv v1.4+) is `eval "$(devenv direnvrc)"`. The older `source_url` approach pinning a GitHub commit hash breaks when upstream force-pushes or reorganizes — the URL 404s. The `eval` approach loads from the local devenv install and is self-updating.

### Tailwind CSS version
The project uses Tailwind CSS v4 via trunk's `data-trunk rel="tailwind-css"` directive. Locally, devenv provides `pkgs.tailwindcss_4`. Netlify gets v4 via `brew install tailwindcss`. The nixpkgs `tailwindcss` (no suffix) package is v3, which is incompatible.

### NixOS + rustup toolchain
On NixOS, rustup-installed toolchain binaries can break when nix garbage-collects the glibc they were linked against. The devenv setup avoids this entirely by providing Rust via rust-overlay (nix-native). If not using devenv, workaround: `nix-shell -p cargo rustc` or `rustup update nightly`.
