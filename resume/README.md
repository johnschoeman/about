# Resume

## Build the PDF

```bash
devenv shell -- resume-build
```

Commit `public/resume.pdf`. Trunk copies it to `dist/` (`copy-file` in `index.html`). Netlify serves it at `/resume.pdf`.

## Validate before publishing

```bash
devenv shell -- resume-check
```

Fails if the PDF is missing or differs from a fresh build of `master.toml`. `trunk build` also fails if the PDF is missing.

## Edit content

Edit `resume/master.toml`. Entries with `generic = true` appear in the base resume and at `/resume`.

## Tailored variants

1. Copy `master.toml` to `resume/variants/<role>.toml`.
2. Set `generic` per entry, reorder, and rewrite bullets.
3. Build:

```bash
devenv shell -- typst compile --input data=variants/<role>.toml resume/resume.typ resume/variants/<role>.pdf
```

The repo is public. Keep secrets and private details out of variants.

`resume/variants/` is committed. Trunk copies only files named in `index.html`, so variants stay out of `dist/`.
