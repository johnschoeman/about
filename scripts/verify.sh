#!/usr/bin/env bash
# Verify a change: script tests, format, lint, Rust tests, type check and a trunk build.
# Usage: bash scripts/verify.sh
# Requires: cargo, trunk and python3 on PATH (inside `devenv shell`, or the PATH of a daemon run)
#
# Notes: runs the same checks as the `check` job in .github/workflows/ci.yml, plus `trunk build`.
# It stops at the first failing step. Run it as `bash scripts/verify.sh`, never through `devenv shell`
# in a daemon run: the sandbox cannot start `devenv shell`.
set -euo pipefail

repo_root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$repo_root"

for tool in cargo trunk python3; do
  if ! command -v "$tool" > /dev/null; then
    echo "verify.sh: '$tool' is not on PATH." >&2
    exit 1
  fi
done

run_step() {
  local name="$1"
  shift
  echo "== $name"
  "$@"
}

run_step "script tests" python3 -m unittest discover -s scripts -p '*_test.py'
run_step "format" cargo fmt --check
run_step "lint" cargo clippy --target wasm32-unknown-unknown
run_step "rust tests" cargo test
run_step "type check" cargo check --target wasm32-unknown-unknown
run_step "build" trunk build

echo "verify.sh: all steps passed."
