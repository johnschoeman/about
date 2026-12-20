---
name: audit-production
description: Audit the deployed site (https://www.johnschoeman.com) or a PR deploy preview for deploy health and Lighthouse scores on every route. Checks the build is live, deep links return 200, the WASM is the release build and compressed, then runs Lighthouse mobile and desktop. Use after merging to main, when asked to re-audit production, or to compare live scores with a baseline.
---

# Audit Production

Audit the live site. Read-only except the optional Multica comment.

## Arguments

- Base URL. Default: `https://www.johnschoeman.com`.
- Baseline. Default: the scores in the last audit comment on the Multica issue the user names. Ask which issue when none is given.
- Issue key to post results to. Optional.

## Preview mode

Audit a pull request's deploy preview before merging. Use when the user names a PR.

1. Run `bash scripts/pr-checks.sh <pr-number>`. Stop and report if a check run failed or is not completed.
2. Take the preview URL from the `netlify/*/deploy-preview` status (`https://deploy-preview-<n>--<site>.netlify.app`).
3. Use that URL as the base URL in steps 2 to 4. Skip step 1.
4. Run the Lighthouse step against the preview: `devenv shell -- lighthouse <preview-url>`.

## Process

### 1. Confirm the deploy is live

Production deploys from `main` on Netlify. Merge first, then check.

Preferred: the read-only wrapper. It needs `~/.config/agent-secrets/netlify.env` (see `CLAUDE.md`, Netlify).

```bash
bash agent-harness/netlify-readonly.sh listSiteDeploys > "$SCRATCH/deploys.json"
git fetch -q && git rev-parse origin/main
```

- Take the newest entry with `context` `production`. It is live when `state` is `ready` and `commit_ref` equals `origin/main`.
- `state` `building` or `enqueued`: wait 30 seconds and list again. Run the poll in the background.
- `state` `error`: run `bash agent-harness/netlify-readonly.sh getDeploy <id>` and report `error_message`. The wrapper does not return build logs. Ask the user for the log from the Netlify UI.
- Never print the env file or the token.

Fallback when the env file is missing or the call fails: probe the live site.

```bash
B=https://www.johnschoeman.com
W=$(curl -s $B/ | grep -o '[A-Za-z0-9_-]*_bg\.wasm' | head -1)
curl -s -H 'Accept-Encoding: identity' $B/$W | wc -c
```

- Release WASM is under 2 MB raw. A debug build is about 12 MB.
- To wait for a deploy, poll every 30 seconds until `/blog` returns 200 and the WASM is under 2 MB. Run the poll in the background.
- Compare the WASM filename with the previous audit to see whether a new build shipped.

### 2. Check routes and assets

Each must return 200 on a direct request: `/blog`, `/blog/hello-world`, `/doodles`, `/doodles/increment`, `/work_history`, `/resume`, `/resume.pdf`, `/robots.txt`.

- A 404 on a route means the `[[redirects]]` rewrite in `netlify.toml` is missing or broken.
- Check `Content-Encoding: br` on `/` and on the WASM with `curl -sI -H 'Accept-Encoding: br, gzip'`.

### 3. Run Lighthouse

```bash
devenv shell -- lighthouse https://www.johnschoeman.com
```

Reports land in `.local/lighthouse-live/`. Read the `*.report.json` files and print one table: route, form factor, performance, accessibility, best practices, SEO, FCP, LCP.

### 4. Compare and report

- List every score below the baseline and every category under 100.
- For each failing audit, name it and the element or file responsible.
- Do not fix anything. Present findings and ask.

### 5. Post results (optional)

When the user names an issue, post the table:

```bash
multica issue comment add <KEY> --content-stdin
```

Never change issue status or assignee unless asked.

## Notes

- The script uses the public npm registry. The user `.npmrc` points at JFrog with expired credentials.
- Netlify config changes (`netlify.toml`, `netlify.sh`) need user confirmation. See `.claude/rules/security.md`.
- Local release-build audit: `devenv shell -- lighthouse` with no argument.
