#!/usr/bin/env bash
# Module: the ruleset on main (agent-harness/config/main-ruleset.json). The file checks are hermetic.
# --live compares the file with the ruleset on GitHub through the unauthenticated API.
# The repository comes from `origin`. Override it with HARNESS_REPO=owner/name.
. "$(dirname "$0")/../lib.sh"

rs="$root/agent-harness/config/main-ruleset.json"
for q in \
  '.bypass_actors == []' \
  '[.rules[].type] | contains(["deletion","non_fast_forward","required_linear_history","pull_request","required_status_checks"])' \
  '.enforcement == "active"'; do
  if jq -e "$q" "$rs" > /dev/null; then pass "ruleset file: $q"; else fail "ruleset file: $q"; fi
done

if ! live_checks; then
  skip "live ruleset (run with --live)"
  finish
  exit
fi

repo="${HARNESS_REPO:-$(git -C "$root" remote get-url origin 2> /dev/null | sed -E 's#^(git@github.com:|https://github.com/)##; s#\.git$##')}"
if [[ -z "$repo" ]]; then
  fail "live ruleset: no repository (set HARNESS_REPO)"
  finish
  exit
fi

live=$(curl -fsS --max-time 10 "https://api.github.com/repos/$repo/rulesets" 2> /dev/null) || live=""
if [[ -z "$live" ]]; then
  skip "live ruleset (offline or rate limited)"
else
  id=$(echo "$live" | jq -r '[.[] | select(.name == "Protect main")][0].id // empty')
  if [[ -z "$id" ]]; then fail "live ruleset 'Protect main' exists"
  else
    detail=$(curl -fsS --max-time 10 "https://api.github.com/repos/$repo/rulesets/$id" 2> /dev/null) || detail=""
    if [[ -z "$detail" ]]; then skip "live ruleset detail"
    else
      want=$(jq -S '{enforcement, bypass_actors: (.bypass_actors // []), rules: [.rules[] | .type] | sort}' "$rs")
      have=$(echo "$detail" | jq -S '{enforcement, bypass_actors: (.bypass_actors // []), rules: [.rules[] | .type] | sort}')
      if [[ "$want" = "$have" ]]; then pass "live ruleset matches file"; else fail "live ruleset matches file"; fi
    fi
  fi
fi

finish
