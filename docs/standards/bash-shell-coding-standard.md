# Bash/Shell Coding Standard

Conventions for Bash scripts in this repo, in `scripts/` and `agent-harness/`.

## Scope

| Script kind | Definition | Example paths |
| --- | --- | --- |
| Standalone script | Run by a person or agent from a terminal. Takes arguments or flags. May print freely. | `scripts/*.sh`, `agent-harness/*.sh` |
| CI script | Run by a GitHub Actions step or the Netlify build. Non-interactive. Configured through environment variables. Its exit code gates the build. | `netlify.sh`, `agent-harness/test.sh`, `agent-harness/check.sh` |

Rules apply to both kinds unless a section says otherwise.

## Shebang and Strict Mode

| Script kind | Shebang | Strict mode |
| --- | --- | --- |
| Standalone or CI script | `#!/usr/bin/env bash` | `set -euo pipefail` at the top, right after the header comment |
| Script with manual exit-code branching | `#!/usr/bin/env bash` | `set -uo pipefail` (no `-e`) |

**Signal**: `set -e` before `foo; STATUS=$?; if [ "$STATUS" -ne 0 ]...` is a bug. `-e` exits on `foo` before the check runs. Drop `-e` in that case.

## Header Comment Block

Every script opens with a comment block after the shebang, in this order:

1. One-line summary of what the script does.
2. `Usage:` with example invocations, if the script takes arguments.
3. `Requires:` with required env vars or tools, if any.
4. `Notes:` with the non-obvious *why*: a design decision, a gotcha, a constraint.

CI scripts list every env var they read under `Requires:` and mark optional ones.

## Path Resolution

Resolve the repo root from the script's own location. Never assume the caller's `cwd`.

```bash
REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
```

Adjust the `/..` count to the script's depth.

## Variables

| Rule | Example |
| --- | --- |
| Env vars, exported and config-like names: `UPPER_CASE` | `REPO_ROOT`, `GITHUB_TOKEN` |
| Local, function-scoped vars: `lower_case`, declared with `local` | `local name="$1"` |
| Always quote variable expansions | `"$CLI" "$@"`, `"${ignores[@]}"` |
| Defaults via `${VAR:-default}` | `"${CHROME_PATH:-}"` |
| Multi-value data goes in arrays, never unquoted strings | `ignores+=("$path")` then `"${ignores[@]}"` |

## Inputs

| Script kind | Convention |
| --- | --- |
| Standalone script | Accept arguments or flags. Print usage and `exit 1` on missing or invalid arguments. |
| CI script | Read configuration from environment variables. Never prompt. Validate required vars at the top, before doing work. Use `${VAR:-default}` for optional vars. |

## Functions

- Name in `lower_snake_case`.
- Declare parameters as named `local` variables at the top of the function. Do not use `$1`/`$2` inline through the body.
- Keep functions small. One script-level task each.
- Compose them as described in "Composed Functions" in `general-code-standard.md`.

## Error Handling and Exit Codes

- Print the error to stderr (`>&2`), then `exit 1`.
- CI script: exit 1 for setup and environment failures, such as a missing tool or env var. A finding from the tool's actual job does not fail the build. Only the tool's inability to run does.

## Quoting and Word Splitting

- Double-quote every variable expansion and command substitution: `"$VAR"`, `"$(cmd)"`.
- Use `[[ ... ]]` for conditionals. New code uses `[[ ]]`. Existing `[ ]` is not a blocker.
- Never leave a glob or list unquoted where word splitting could apply. Write `"${arr[@]}"`, not `${arr[@]}` or `${arr[*]}`.

## Comments

Comments explain *why*, not *what*. Reserve them for a non-obvious constraint, a workaround or a design decision that looks arbitrary. An example is why `set -e` is omitted in a branching script.

## Embedded Code

- Put logic written in another language in its own file next to the script, such as `scripts/<name>.py`. Call it from the shell script.
- Keep a snippet inline only when it is one statement on one line, such as reading one JSON field with `jq` or `python3 -c`.
- Move a snippet to its own file when it has a function, a callback, a loop, a branch, `try`/`catch`, or more than one statement.
- Pass inputs to the file as arguments or standard input. Never interpolate shell variables into the code.
- Give the extracted file a test next to it, named `<name>_test.py` or the equivalent for its language.
- Heredocs that hold text, such as usage messages, are fine.

**Signal**: a `.sh` file containing `node - ... <<'JS'`, a multi-line `node -e '…'`, `python3 - <<'EOF'`, or a multi-statement `python3 -c` block.

## Rules

- When a script needs strict-mode safety and manual exit-code branching, drop `-e`. Keep `-u -o pipefail`. Do not fight `-e` with subshells or `|| true`.
- For a convention not covered here, follow the [Google Shell Style Guide](https://google.github.io/styleguide/shellguide.html).

## Exclusions

- POSIX `sh` portability. Scripts pin to Bash, never `#!/bin/sh`.
- `zsh` and `fish` syntax. Scripts run under Bash regardless of the interactive shell.
- Claude Code hook scripts: see `agent-harness/README.md`.
- ShellCheck wiring in CI.
