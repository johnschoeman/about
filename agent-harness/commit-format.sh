#!/usr/bin/env bash
# Check a commit message against the repo format.
# Usage: agent-harness/commit-format.sh <message-file | ->
# Requires: awk
#
# Exit 0 when the message conforms. Exit 1 and print each broken rule to stderr when not.
# Format: title of 50 characters or fewer, no type prefix, blank second line, a "Why:" section
# then a "This commit:" section with at least one bullet, no line over 72 characters.
# Trailers (Co-Authored-By, Signed-off-by, AI-Generated-By) are allowed and exempt from the
# line limit. Prose and a worked example: .claude/skills/agent-git/SKILL.md.
set -euo pipefail

file="${1:-}"
if [[ -z "$file" ]]; then
  echo "Usage: commit-format.sh <message-file | ->" >&2
  exit 2
fi
if [[ "$file" != - ]] && [[ ! -f "$file" ]]; then
  echo "Message file '$file' not found." >&2
  exit 2
fi

awk '
  function fail(m) { print "Refusing: " m > "/dev/stderr"; bad = 1 }
  { line[NR] = $0 }
  END {
    title = line[1]
    if (title == "") fail("empty title.")
    if (length(title) > 50) fail("title is " length(title) " characters, the limit is 50.")
    if (title ~ /^[A-Za-z]+(\([^)]*\))?!?: /) fail("title has a type prefix (e.g. \"chore:\"). Use a plain imperative summary.")
    if (NR > 1 && line[2] != "") fail("line 2 must be blank.")
    why = 0; tc = 0
    for (i = 2; i <= NR; i++) {
      l = line[i]
      if (l == "Why:") why = i
      else if (l == "This commit:") tc = i
      if (length(l) > 72 && l !~ /^(Co-Authored-By|Signed-off-by|AI-Generated-By):/) fail("line " i " is " length(l) " characters, the limit is 72.")
    }
    if (!why) fail("missing a \"Why:\" line.")
    if (!tc) fail("missing a \"This commit:\" line.")
    if (why && tc && why > tc) fail("\"Why:\" must come before \"This commit:\".")
    if (why && tc && why < tc) {
      n = 0
      for (i = why + 1; i < tc; i++) if (line[i] != "") n++
      if (!n) fail("\"Why:\" has no text.")
    }
    if (tc) {
      n = 0
      for (i = tc + 1; i <= NR; i++) if (line[i] != "" && line[i] !~ /^(Co-Authored-By|Signed-off-by|AI-Generated-By):/) n++
      if (!n) fail("\"This commit:\" has no bullets.")
    }
    if (bad) { print "Format: see .claude/skills/agent-git/SKILL.md" > "/dev/stderr"; exit 1 }
  }' "$file"
