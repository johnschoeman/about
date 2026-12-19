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
