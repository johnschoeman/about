# Shared helpers for the harness check modules. Source it: `. "$(dirname "$0")/lib.sh"`.
# A module prints PASS, FAIL or SKIP lines and ends with `finish`, which exits non-zero on any FAIL.
# The runner (scripts/harness-check.sh) sets HARNESS_MACHINE=1 and HARNESS_LIVE=1 for the
# --machine and --live flags.
set -u

root=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)
fails=0
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

pass() { echo "PASS  $1"; }
fail() { echo "FAIL  $1"; fails=$((fails + 1)); }
skip() { echo "SKIP  $1"; }
finish() { [ "$fails" -eq 0 ]; }

# machine_checks / live_checks: true when the runner enabled that tier.
machine_checks() { [ "${HARNESS_MACHINE:-0}" = 1 ]; }
live_checks() { [ "${HARNESS_LIVE:-0}" = 1 ]; }

# expect <name> <expected exit> <expected output substring> -- <command...>
expect() {
  local name=$1 want=$2 needle=$3
  shift 4
  local out code
  out=$("$@" 2>&1) && code=0 || code=$?
  if [ "$code" = "$want" ] && [[ "$out" == *"$needle"* ]]; then pass "$name"; else fail "$name (exit $code)"; fi
}

# A commit message in the repo format.
good=$'Add a thing\n\nWhy:\n\nIt is needed.\n\nThis commit:\n\n- Adds the thing.'

# Sandbox repo with an origin and a given branch.
mkrepo() { # <dir> <branch>
  git init -q -b "$2" "$1"
  git -C "$1" remote add origin https://github.com/example/example.git
  git -C "$1" -c user.name=t -c user.email=t@t commit -q --allow-empty -m init
}
