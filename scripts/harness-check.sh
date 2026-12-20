#!/usr/bin/env bash
# Deterministic checks for the agent harness (openspec/specs/agent-harness).
# Usage: scripts/harness-check.sh
#
# No credentials needed. Never pushes. Prints PASS/FAIL per check and exits 1 on any FAIL.
# The live ruleset check calls the unauthenticated GitHub API and is skipped when offline.
set -u

root=$(cd "$(dirname "$0")/.." && pwd)
fails=0
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

pass() { echo "PASS  $1"; }
fail() { echo "FAIL  $1"; fails=$((fails + 1)); }
skip() { echo "SKIP  $1"; }
# expect <name> <expected exit> <expected stderr substring> -- <command...>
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

echo "== Agents push only agent branches"
mkrepo "$tmp/main-repo" main
(cd "$tmp/main-repo" && expect "push refused on main" 2 "not an agent/* branch" -- \
  bash "$root/scripts/agent-git.sh" push)
mkrepo "$tmp/other-repo" feature/x
(cd "$tmp/other-repo" && expect "push refused on non-agent branch" 2 "not an agent/* branch" -- \
  bash "$root/scripts/agent-git.sh" push)
# hook <name> <expected exit> <command>: feed the hook the JSON Claude Code sends on stdin.
hook() {
  local code
  jq -n --arg c "$3" '{tool_input: {command: $c}}' | bash "$root/.claude/hooks/block-dangerous-git.sh" > /dev/null 2>&1 && code=0 || code=$?
  if [ "$code" = "$2" ]; then pass "hook: $1"; else fail "hook: $1 (exit $code)"; fi
}
hook "allows push of an agent branch" 0 "git push -u origin agent/x"
hook "allows push with refspec to agent branch" 0 "git push origin HEAD:agent/x"
hook "allows creating a branch" 0 "git switch -c agent/x"
hook "blocks push to main" 2 "git push origin main"
hook "blocks push of HEAD to main" 2 "git push origin HEAD:main"
hook "blocks push with no named branch" 2 "git push"
hook "blocks force push" 2 "git push --force origin agent/x"
hook "blocks short force push" 2 "git push -f origin agent/x"
hook "blocks plus-refspec push" 2 "git push origin +agent/x"
hook "allows colon-refspec delete of an agent branch" 0 "git push origin :agent/x"
hook "blocks main push after an agent push" 2 "git push origin agent/x && git push origin main"
hook "allows deleting a local agent branch" 0 "git branch -D agent/x"
hook "allows deleting a remote agent branch" 0 "git push origin --delete agent/x"
hook "blocks deleting main" 2 "git branch -D main"
hook "blocks deleting main with an agent branch" 2 "git branch -D agent/x main"
hook "blocks deleting remote main" 2 "git push origin --delete main"
hook "blocks moving main" 2 "git branch -f main HEAD"
expect "hook falls back to TOOL_INPUT" 2 "BLOCKED" -- \
  env TOOL_INPUT='{"command":"git push origin main"}' bash "$root/.claude/hooks/block-dangerous-git.sh" < /dev/null

echo "== Agents open pull requests with a title and body"
mkrepo "$tmp/agent-repo" agent/check
printf 'GITHUB_TOKEN=dummy\n' > "$tmp/ok.env"; chmod 600 "$tmp/ok.env"
(cd "$tmp/agent-repo" && GITHUB_ENV_FILE="$tmp/ok.env" expect "pr without title or body fails" 2 "needs --title" -- \
  bash "$root/scripts/agent-git.sh" pr)

echo "== Credentials stay out of the repository and the model context"
printf 'GITHUB_TOKEN=dummy\n' > "$tmp/loose.env"; chmod 644 "$tmp/loose.env"
(cd "$tmp/agent-repo" && GITHUB_ENV_FILE="$tmp/loose.env" expect "loose credential file refused" 1 "mode 600" -- \
  bash "$root/scripts/agent-git.sh" push)
secrets="$root/scripts/protected-secrets.json"
if bash "$root/scripts/sync-protected-secrets.sh" --check 2> /dev/null
then pass "repo deny rules match the protected-secrets list"; else fail "repo deny rules match the protected-secrets list (run scripts/sync-protected-secrets.sh)"; fi
mkdir -p "$tmp/sync/scripts" "$tmp/sync/.claude"
cp "$root/scripts/sync-protected-secrets.sh" "$tmp/sync/scripts/"
cp "$root/.claude/settings.json" "$tmp/sync/.claude/"
jq '.directories += ["~/.config/extra"]' "$secrets" > "$tmp/sync/scripts/protected-secrets.json"
expect "a new protected directory makes the sync check fail" 1 "Stale" -- bash "$tmp/sync/scripts/sync-protected-secrets.sh" --check
bash "$tmp/sync/scripts/sync-protected-secrets.sh"
if bash "$tmp/sync/scripts/sync-protected-secrets.sh" --check 2> /dev/null && grep -q 'Read(~/.config/extra/\*\*)' "$tmp/sync/.claude/settings.json"
then pass "sync adds the new directory and the check passes"; else fail "sync adds the new directory and the check passes"; fi
while read -r d; do
  if jq -e --arg r "Read($d/**)" '.permissions.deny | index($r)' "$root/.claude/settings.json" > /dev/null 2>&1
  then pass "deny Read $d"; else fail "deny Read $d"; fi
done < <(jq -r '.directories[]' "$secrets")
for f in github.env netlify.env; do
  p="$HOME/.config/agent-secrets/$f"
  if [ ! -f "$p" ]; then skip "$f mode (file absent)"
  elif [ "$(stat -c %a "$p")" = 600 ]; then pass "$f mode 600"; else fail "$f mode 600"; fi
done

echo "== Harness applies to daemon runs"
AGENT_HARNESS_DIR="$tmp/harness" bash "$root/scripts/install-agent-harness.sh" > /dev/null 2>&1
hs="$tmp/harness/mika-settings.json"
if jq -e --arg c "bash $tmp/harness/block-dangerous-git.sh" \
  '.hooks.PreToolUse[0].matcher == "Bash" and .hooks.PreToolUse[0].hooks[0].command == $c' "$hs" > /dev/null 2>&1
then pass "installer registers the hook by absolute path"; else fail "installer registers the hook by absolute path"; fi
while read -r d; do
  if jq -e --arg r "Read($d/**)" '.permissions.deny | index($r)' "$hs" > /dev/null 2>&1
  then pass "installed settings deny Read $d"; else fail "installed settings deny Read $d"; fi
done < <(jq -r '.directories[]' "$secrets")
printf '%s' '{"tool_input":{"command":"git push origin main"}}' | bash "$tmp/harness/block-dangerous-git.sh" > /dev/null 2>&1; rc=$?
[ "$rc" = 2 ] && pass "installed hook blocks a push of main" || fail "installed hook blocks a push of main"
if jq -e '.sandbox.enabled == true and .sandbox.failIfUnavailable == true and .sandbox.allowUnsandboxedCommands == false' "$hs" > /dev/null 2>&1
then pass "installed settings enable the sandbox and fail closed"; else fail "installed settings enable the sandbox and fail closed"; fi
while read -r d; do
  if jq -e --arg p "$d" '(.sandbox.filesystem.denyRead | index($p)) != null and ([.sandbox.credentials.files[].path] | index($p)) != null' "$hs" > /dev/null 2>&1
  then pass "sandbox denies Bash reads of $d"; else fail "sandbox denies Bash reads of $d"; fi
done < <(jq -r '.directories[]' "$secrets")
while read -r v; do
  if jq -e --arg n "$v" '[.sandbox.credentials.envVars[].name] | index($n)' "$hs" > /dev/null 2>&1
  then pass "sandbox hides $v"; else fail "sandbox hides $v"; fi
done < <(jq -r '.envVars[]' "$secrets")
if jq -e '.sandbox.network.strictAllowlist == true and ([.sandbox.excludedCommands[] | select(test("agent-git.sh|netlify-readonly.sh|^multica"))] | length) == 3 and (.sandbox.excludedCommands | length) == 3' "$hs" > /dev/null 2>&1
then pass "sandbox excludes only multica and the two wrappers, and refuses other hosts"; else fail "sandbox excludes only multica and the two wrappers, and refuses other hosts"; fi
live="$HOME/.config/agent-harness"
if [ ! -f "$live/mika-settings.json" ]; then
  fail "harness installed (run scripts/install-agent-harness.sh)"
elif cmp -s "$root/.claude/hooks/block-dangerous-git.sh" "$live/block-dangerous-git.sh" \
  && [ "$(jq -S . "$live/mika-settings.json")" = "$(AGENT_HARNESS_DIR="$live" bash "$root/scripts/install-agent-harness.sh" --print-settings | jq -S .)" ]
then pass "installed harness matches the repo"
else fail "installed harness matches the repo (rerun scripts/install-agent-harness.sh)"; fi

echo "== Deploy checks are read-only"
expect "netlify wrapper rejects other operations" 2 "Allowed operations" -- \
  bash "$root/scripts/netlify-readonly.sh" deleteSite

echo "== Main changes only through pull requests"
rs="$root/scripts/main-ruleset.json"
for q in \
  '.bypass_actors == []' \
  '[.rules[].type] | contains(["deletion","non_fast_forward","required_linear_history","pull_request","required_status_checks"])' \
  '.enforcement == "active"'; do
  if jq -e "$q" "$rs" > /dev/null; then pass "ruleset file: $q"; else fail "ruleset file: $q"; fi
done
live=$(curl -fsS --max-time 10 https://api.github.com/repos/johnschoeman/about/rulesets 2> /dev/null) || live=""
if [ -z "$live" ]; then
  skip "live ruleset (offline or rate limited)"
else
  id=$(echo "$live" | jq -r '[.[] | select(.name == "Protect main")][0].id // empty')
  if [ -z "$id" ]; then fail "live ruleset 'Protect main' exists"
  else
    detail=$(curl -fsS --max-time 10 "https://api.github.com/repos/johnschoeman/about/rulesets/$id" 2> /dev/null) || detail=""
    if [ -z "$detail" ]; then skip "live ruleset detail"
    else
      want=$(jq -S '{enforcement, bypass_actors: (.bypass_actors // []), rules: [.rules[] | .type] | sort}' "$rs")
      have=$(echo "$detail" | jq -S '{enforcement, bypass_actors: (.bypass_actors // []), rules: [.rules[] | .type] | sort}')
      if [ "$want" = "$have" ]; then pass "live ruleset matches file"; else fail "live ruleset matches file"; fi
    fi
  fi
fi

echo "== Agent work is attributable"
mkrepo "$tmp/id-repo" agent/id
(cd "$tmp/id-repo" && GITHUB_ENV_FILE="$tmp/ok.env" expect "push refused for owner-authored commits" 2 "not authored" -- \
  bash "$root/scripts/agent-git.sh" check)
(cd "$tmp/id-repo" && git -c user.name=Owner -c user.email=owner@example.com commit -q --allow-empty -m x \
  && bash "$root/scripts/agent-git.sh" commit -q --allow-empty -m "$good" \
  && [ "$(git log -1 --format=%ae%n%ce | sort -u)" = "mika@multica.invalid" ]) \
  && pass "commit op authors as agent" || fail "commit op authors as agent"

echo "== Commit messages follow the repo format"
fmt="$root/scripts/commit-format.sh"
# fmt_ok <name> <message>: the format script accepts it. fmt_bad <name> <needle> <message>: it refuses with needle.
fmt_ok() {
  printf '%s\n' "$2" > "$tmp/m.txt"
  if bash "$fmt" "$tmp/m.txt" > /dev/null 2>&1; then pass "commit format: $1"; else fail "commit format: $1"; fi
}
fmt_bad() {
  local out code
  printf '%s\n' "$3" > "$tmp/m.txt"
  out=$(bash "$fmt" "$tmp/m.txt" 2>&1) && code=0 || code=$?
  if [ "$code" = 1 ] && [[ "$out" == *"$2"* ]]; then pass "commit format: $1"; else fail "commit format: $1 (exit $code)"; fi
}
fmt_ok "accepts the repo format" "$good"
fmt_ok "accepts a trailer after the bullets" "$good"$'\n\nCo-Authored-By: Claude <noreply@anthropic.com>'
fmt_bad "refuses a type prefix" "type prefix" $'chore: add a thing\n\nWhy:\n\nx\n\nThis commit:\n\n- y'
fmt_bad "refuses a long title" "limit is 50" $'Add a thing with a title that is far too long to read\n\nWhy:\n\nx\n\nThis commit:\n\n- y'
fmt_bad "refuses a title-only message" "Why:" "Add a thing"
fmt_bad "refuses a missing This commit section" "This commit:" $'Add a thing\n\nWhy:\n\nx'
fmt_bad "refuses a long body line" "limit is 72" "$good"$'\n- '"$(printf 'x%.0s' $(seq 1 80))"
# The worked example in the skill must pass the format script.
awk '/^Example:/{f=1} f&&/^```/{n++; next} f&&n==1{print} n==2{exit}' "$root/.claude/skills/agent-git/SKILL.md" > "$tmp/example.txt"
if [ -s "$tmp/example.txt" ] && bash "$fmt" "$tmp/example.txt" > /dev/null 2>&1
then pass "commit format: the SKILL.md example passes"; else fail "commit format: the SKILL.md example passes"; fi
# Every example in the commit-message skill's reference must pass too.
ref="$root/.claude/skills/commit-message/REFERENCE.md"
n=$(grep -c '^```$' "$ref"); n=$((n / 2)); bad=0
[ "$n" -gt 0 ] || bad=1
for i in $(seq 1 "$n"); do
  awk -v n="$i" '/^```$/{c++; next} c==2*n-1{print}' "$ref" > "$tmp/ref$i.txt"
  bash "$fmt" "$tmp/ref$i.txt" > /dev/null 2>&1 || bad=1
done
if [ "$bad" = 0 ]; then pass "commit format: all $n commit-message reference examples pass"; else fail "commit format: the commit-message reference examples pass"; fi

echo "== Agent commit refuses a bad message"
mkrepo "$tmp/msg-repo" agent/msg
msgc() { (cd "$tmp/msg-repo" && bash "$root/scripts/agent-git.sh" commit -q --allow-empty "$@"); }
if msgc -m "$good" > /dev/null 2>&1; then pass "agent commit accepts the repo format"; else fail "agent commit accepts the repo format"; fi
printf '%s\n' "$good" > "$tmp/msg.txt"
if msgc -F "$tmp/msg.txt" > /dev/null 2>&1; then pass "agent commit accepts a message file"; else fail "agent commit accepts a message file"; fi
out=$(msgc -m "chore: x" 2>&1) && code=0 || code=$?
if [ "$code" = 2 ] && [[ "$out" == *"type prefix"* ]]; then pass "agent commit refuses a bad message with the script's reason"; else fail "agent commit refuses a bad message (exit $code)"; fi
out=$(msgc 2>&1) && code=0 || code=$?
if [ "$code" = 2 ] && [[ "$out" == *"-m or -F"* ]]; then pass "agent commit refuses when no message is given"; else fail "agent commit refuses when no message is given (exit $code)"; fi

bot="283917807+multica-ai[bot]@users.noreply.github.com"
mkrepo "$tmp/bot-repo" agent/bot
(cd "$tmp/bot-repo" && git -c user.name=Mika -c "user.email=$bot" commit -q --allow-empty -m b \
  && git update-ref refs/remotes/origin/agent/bot HEAD~1 \
  && bash "$root/scripts/agent-git.sh" check) \
  && pass "guard accepts bot-authored commits" || fail "guard accepts bot-authored commits"
(cd "$tmp/bot-repo" && git -c user.name=Owner -c user.email=owner@example.com commit -q --allow-empty -m o \
  && expect "guard refuses other emails" 2 "not authored" -- bash "$root/scripts/agent-git.sh" check)
(cd "$tmp/bot-repo" && AGENT_GIT_EMAILS="$bot owner@example.com" bash "$root/scripts/agent-git.sh" check > /dev/null 2>&1) \
  && pass "guard emails overridable by env" || fail "guard emails overridable by env"
(cd "$tmp/bot-repo" && git config user.email "$bot" && bash "$root/scripts/agent-git.sh" commit -q --allow-empty -m "$good" \
  && [ "$(git log -1 --format=%ae)" = "$bot" ]) \
  && pass "commit op keeps bot identity" || fail "commit op keeps bot identity"
# An older foreign commit already on the remote branch does not block a new agent commit.
mkrepo "$tmp/old-repo" agent/old
(cd "$tmp/old-repo" && git update-ref refs/remotes/origin/agent/old HEAD \
  && bash "$root/scripts/agent-git.sh" commit -q --allow-empty -m "$good" \
  && bash "$root/scripts/agent-git.sh" check) \
  && pass "older foreign commit on remote branch does not block" || fail "older foreign commit on remote branch does not block"

echo
[ "$fails" -eq 0 ] && echo "All checks passed." || echo "$fails check(s) failed."
[ "$fails" -eq 0 ]
