# Bash/Shell Coding Standard

Conventions for Bash scripts in this repo, in `scripts/`, `agent-harness/` and `netlify.sh`.

## Shebang and Strict Mode

- Start with `#!/usr/bin/env bash`.
- Set `set -euo pipefail` right after the header comment.
- Drop `-e` (keep `set -uo pipefail`) in a script that branches on exit codes, and say why in a `Notes:` line. `-e` exits before the branch runs.

## Header Comment Block

Open every script with a comment block after the shebang, in this order:

1. One-line summary.
2. `Usage:` with example invocations, if the script takes arguments.
3. `Requires:` with required env vars and tools, if any.
4. `Notes:` with the non-obvious *why*: a design decision, a gotcha, a constraint.

## Paths

Resolve paths from the script's own location. Never assume the caller's `cwd`.

```bash
REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
```

## Variables and Quoting

- Name env vars and config-like values `UPPER_CASE`. Name locals `lower_case` and declare them with `local`.
- Double-quote every expansion and command substitution: `"$VAR"`, `"$(cmd)"`, `"${arr[@]}"`.
- Use `${VAR:-default}` for defaults.
- Put multi-value data in arrays, never unquoted strings.
- Use `[[ ... ]]` for conditionals.

## Inputs and Errors

- Print usage and `exit 1` on missing or invalid arguments.
- Never prompt in a script that CI or an agent runs. Read configuration from env vars and validate required ones at the top.
- Print errors to stderr (`>&2`), then `exit 1`.
- A finding from the tool's actual job does not fail a CI script. Only the tool's inability to run does.

## Functions

- Name in `lower_snake_case`.
- Declare parameters as named `local` variables at the top. Do not use `$1` or `$2` through the body.
- Keep each function to one task. Compose them as described in `general-code-standard.md`.

## Comments

Explain *why*, not *what*. Reserve comments for a non-obvious constraint, a workaround or a decision that looks arbitrary.

## Embedded Code

- Put logic written in another language in its own file next to the script, such as `scripts/<name>.py`. Call it from the shell script.
- Keep a snippet inline only when it is one statement on one line, such as reading one JSON field with `jq`.
- Move a snippet to its own file when it has a function, a loop, a branch, `try`/`catch`, or more than one statement.
- Pass inputs as arguments or standard input. Never interpolate shell variables into the code.
- Give the extracted file a test next to it, named `<name>_test.py` or the equivalent.
- Heredocs that hold text, such as usage messages, are fine.

**Signal**: a `.sh` file containing `python3 - <<'EOF'`, a multi-line `node -e '…'`, or a multi-statement `python3 -c` block.

## Exclusions

- POSIX `sh`, `zsh` and `fish` syntax. Scripts pin to Bash.
- Claude Code hook scripts. See `agent-harness/README.md`.
