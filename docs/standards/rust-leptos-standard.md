# Rust and Leptos Standard

Conventions for the site code in `src/`. Leptos 0.8, client-side rendered, Rust nightly, edition 2024.

## Tooling

Run these before calling a change done:

```bash
devenv shell -- cargo fmt
devenv shell -- cargo clippy --target wasm32-unknown-unknown
devenv shell -- cargo check --target wasm32-unknown-unknown
devenv shell -- trunk build
```

- Leave no clippy warning you introduced.
- Do not downgrade the toolchain. `rust-toolchain.toml` pins nightly.

## Layout

- One page per directory under `src/app/pages/<page>/`. The page component, its parts and `mod.rs` live there.
- Use `mod.rs` files to re-export.
- Name a file in snake_case after the component it holds: `work_summary.rs` holds `WorkSummary`.
- Keep a component file under about 500 lines. Split by concept before it grows past that.
- Put a component used by one page in that page's directory. Put one used by several in `src/app/`.

## Components

- Write each component as `#[component] pub fn Name() -> impl IntoView`.
- Pass data as typed props. Do not read globals inside a component.
- Define links and navigation items as inline data in the component. Do not extract them to config files.
- Keep logic that has no view out of `view!`. Put it in a plain function and call it.
- Extract a pure function for anything worth a unit test, such as parsing and sorting.

## Styling

- Apply Tailwind utility classes directly in `view!` templates. Do not add per-component CSS files.
- Order classes layout, spacing, typography, color, state.
- Write mobile first. Add `sm:`, `md:` and `lg:` variants for wider screens.
- Reuse the class strings of the nearest similar element, such as the link style on the home page, before inventing a new one.

## Errors and panics

- Do not call `unwrap()` or `expect()` on data that can vary at runtime. Handle the `None` or `Err`.
- Use `expect("<why this cannot fail>")` for values fixed at compile time, such as an embedded file.
- The release profile sets `panic = "abort"`. A panic stops the page.

## Content and HTML

- Render blog Markdown through `pulldown-cmark` only. Do not execute raw HTML or script from content.
- Treat `inner_html` as a security boundary. Pass it only output from the Markdown renderer.
- Embed content at compile time with `include_str!`.

## Dependencies

- Add a crate only when hand-rolling costs more. Prefer hand-rolled parsing for simple fixed formats such as front matter.
- Check WASM compatibility and bundle size before adding one. Release builds use `opt-level = "z"`.
- Randomness uses `rand` with `getrandom`'s `wasm_js` feature, configured in `.cargo/config.toml`.

## Accessibility

- Give every interactive control an accessible name. Use `aria-*` attributes where a native element does not carry the meaning.
- Give every `img` an `alt`. Use `alt=""` for decoration.
- Use one `h1` per page and do not skip heading levels.
- Keep tap targets usable at 375 px width.
- Hold the Lighthouse targets in `openspec/specs/site-quality/spec.md`.

## Verification

- Run `trunk serve` and check the change in a browser.
- Check 375, 768 and 1280 px widths.
- Run `devenv shell -- lighthouse` before calling a UI change done.
