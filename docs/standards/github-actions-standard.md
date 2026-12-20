# GitHub Actions Standard

Conventions for workflow files in `.github/workflows/`.

## Jobs and Steps

| Rule | Detail |
| --- | --- |
| Name the job for the action | `check`, `deploy-preview`. Not the tool it invokes. |
| Keep the required job name | The `main` ruleset requires the `check` job (`agent-harness/config/main-ruleset.json`). Renaming it blocks every PR. |
| Name every `run` step | Add `name:` with what it verifies or does, such as `Run harness tests`. |
| Call repo scripts | Put logic in a script under `agent-harness/` or `scripts/`. Keep `run:` to one command. |
| Fail fast in order | Run the cheapest steps first. |

## Version Pinning

| Rule | Detail |
| --- | --- |
| Pin third-party actions to a major tag at least | `actions/checkout@v5`. Never `@main` or `@master`. |
| Pin to a commit SHA for actions that handle secrets | Add the tag in a trailing comment. |
| Pin the runner image | Use `ubuntu-latest` only for a job whose result does not depend on the image. Otherwise pin, such as `ubuntu-24.04`. |
| Pin tool versions | Pin Rust through `rust-toolchain.toml`. Pin npm tools such as Lighthouse to an exact version. |

## Permissions and Secrets

| Rule | Detail |
| --- | --- |
| Set `permissions:` explicitly | Start with `contents: read`. Add a scope only for a step that needs it. |
| Never put a secret value in a workflow file | Use repository secrets. |
| Name a secret by credential type | `_PAT` for a personal access token, `_API_KEY` for an API key. Not a generic `_TOKEN`. |
| Do not print secrets | Masking has gaps. Keep secrets out of build output. |
| Do not expose secrets to fork PRs | Avoid `pull_request_target` with a checkout of PR code. |

## Triggers

- Run CI on `pull_request` and on push to `main`.
- Add `concurrency:` with `cancel-in-progress: true` to PR workflows.
- Filter with `paths:` only when the skipped workflow cannot be a required check.

## Caching

- Cache Cargo builds with `Swatinem/rust-cache`.
- Never cache secrets or credentials.

## Comments

- Comment only why, never what. Step and job names carry the what.
- Place the comment next to the line it applies to.
- Skip the comment when a reader infers the reason.
- Use a short `# Note:` for a temporary state. Delete it when the state ends.

## Legacy

`ci.yml` has unnamed steps and no `permissions:`. Bring it to this standard when you next modify the file.

## Exclusions

- The commands the workflow runs. See `agent-harness/README.md` and `.claude/rules/testing.md`.
- Netlify deploys. Netlify builds from `netlify.toml`, not Actions.
