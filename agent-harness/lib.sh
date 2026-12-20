# Shared helpers for the harness tests and checks. Source it from a module:
#   . "$(dirname "$0")/../lib.sh"
#
# A module prints PASS, FAIL or SKIP lines and ends with `finish`, which exits non-zero on any FAIL.
# Tests (agent-harness/tests/) are hermetic. Checks (agent-harness/checks/) may need the machine or network:
# harness-check.sh sets HARNESS_MACHINE=1 and HARNESS_LIVE=1 for --machine and --live.
# Vocabulary: docs/GLOSSARY.md (Test, Check, Eval, Tier).
set -u

root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
fails=0
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

pass() { echo "PASS  $1"; }
fail() { echo "FAIL  $1"; fails=$((fails + 1)); }
skip() { echo "SKIP  $1"; }
finish() { [[ "$fails" -eq 0 ]]; }

# machine_checks / live_checks: true when the runner enabled that tier.
machine_checks() { [[ "${HARNESS_MACHINE:-0}" = 1 ]]; }
live_checks() { [[ "${HARNESS_LIVE:-0}" = 1 ]]; }

# expect <name> <expected exit> <expected output substring> -- <command...>
expect() {
  local name=$1 want=$2 needle=$3
  shift 4
  local out code
  out=$("$@" 2>&1) && code=0 || code=$?
  if [[ "$code" = "$want" ]] && [[ "$out" == *"$needle"* ]]; then pass "$name"; else fail "$name (exit $code)"; fi
}

# A commit message in the repo format.
good=$'Add a thing\n\nWhy:\n\nIt is needed.\n\nThis commit:\n\n- Adds the thing.'

# Sandbox repo with an origin and a given branch.
mkrepo() { # <dir> <branch>
  local dir=$1 branch=$2
  git init -q -b "$branch" "$dir"
  git -C "$dir" remote add origin https://github.com/example/example.git
  git -C "$dir" -c user.name=t -c user.email=t@t commit -q --allow-empty -m init
}

# run_modules <directory> <module...>: run each module, print its heading, collect failures.
# Exits 1 and names the failed modules when any module fails.
run_modules() {
  local dir=$1; shift
  local failed=() m
  for m in "$@"; do
    echo "== $m"
    bash "$dir/$m.sh" || failed+=("$m")
  done
  echo
  if [[ ${#failed[@]} -eq 0 ]]; then
    echo "All $(basename "$dir") passed."
  else
    echo "Failed modules: ${failed[*]}"
    return 1
  fi
}

# parse_modules <directory> <arg...>: set `modules` from names in the arguments, default all
# modules in the directory. Flags are handled by the caller before this is called.
parse_modules() {
  local dir=$1; shift
  modules=()
  local a
  for a in "$@"; do
    [[ -f "$dir/$a.sh" ]] || { echo "Unknown module: $a" >&2; return 2; }
    modules+=("$a")
  done
  if [[ ${#modules[@]} -eq 0 ]]; then
    local f
    for f in "$dir"/*.sh; do modules+=("$(basename "$f" .sh)"); done
  fi
}
