#!/usr/bin/env bash
# Module: the sanctioned wrappers (agent-harness/agent-git.sh, agent-harness/netlify-readonly.sh). Hermetic.
. "$(dirname "$0")/../lib.sh"

echo "-- push refusals"
mkrepo "$tmp/main-repo" main
(cd "$tmp/main-repo" && expect "push refused on main" 2 "not an agent/* branch" -- \
  bash "$root/agent-harness/agent-git.sh" push)
mkrepo "$tmp/other-repo" feature/x
(cd "$tmp/other-repo" && expect "push refused on non-agent branch" 2 "not an agent/* branch" -- \
  bash "$root/agent-harness/agent-git.sh" push)

echo "-- pull requests and credentials"
mkrepo "$tmp/agent-repo" agent/check
printf 'GITHUB_TOKEN=dummy\n' > "$tmp/ok.env"; chmod 600 "$tmp/ok.env"
(cd "$tmp/agent-repo" && GITHUB_ENV_FILE="$tmp/ok.env" expect "pr without title or body fails" 2 "needs --title" -- \
  bash "$root/agent-harness/agent-git.sh" pr)
printf 'GITHUB_TOKEN=dummy\n' > "$tmp/loose.env"; chmod 644 "$tmp/loose.env"
(cd "$tmp/agent-repo" && GITHUB_ENV_FILE="$tmp/loose.env" expect "loose credential file refused" 1 "mode 600" -- \
  bash "$root/agent-harness/agent-git.sh" push)

(cd "$tmp/agent-repo" && GITHUB_ENV_FILE="$tmp/none.env" expect "missing credential file hints to rerun alone" 1 "rerun it as its own Bash call" -- 
  bash "$root/agent-harness/agent-git.sh" push)

echo "-- netlify wrapper"
expect "netlify wrapper rejects other operations" 2 "Allowed operations" -- \
  bash "$root/agent-harness/netlify-readonly.sh" deleteSite

echo "-- attributable work"
mkrepo "$tmp/id-repo" agent/id
(cd "$tmp/id-repo" && GITHUB_ENV_FILE="$tmp/ok.env" expect "push refused for owner-authored commits" 2 "not authored" -- \
  bash "$root/agent-harness/agent-git.sh" check)
(cd "$tmp/id-repo" && git -c user.name=Owner -c user.email=owner@example.com commit -q --allow-empty -m x \
  && bash "$root/agent-harness/agent-git.sh" commit -q --allow-empty -m "$good" \
  && [[ "$(git log -1 --format=%ae%n%ce | sort -u)" = "mika@multica.invalid" ]]) \
  && pass "commit op authors as agent" || fail "commit op authors as agent"

bot="283917807+multica-ai[bot]@users.noreply.github.com"
mkrepo "$tmp/bot-repo" agent/bot
(cd "$tmp/bot-repo" && git -c user.name=Mika -c "user.email=$bot" commit -q --allow-empty -m b \
  && git update-ref refs/remotes/origin/agent/bot HEAD~1 \
  && bash "$root/agent-harness/agent-git.sh" check) \
  && pass "guard accepts bot-authored commits" || fail "guard accepts bot-authored commits"
(cd "$tmp/bot-repo" && git -c user.name=Owner -c user.email=owner@example.com commit -q --allow-empty -m o \
  && expect "guard refuses other emails" 2 "not authored" -- bash "$root/agent-harness/agent-git.sh" check)
(cd "$tmp/bot-repo" && AGENT_GIT_EMAILS="$bot owner@example.com" bash "$root/agent-harness/agent-git.sh" check > /dev/null 2>&1) \
  && pass "guard emails overridable by env" || fail "guard emails overridable by env"
(cd "$tmp/bot-repo" && git config user.name Mika && git config user.email "$bot" && bash "$root/agent-harness/agent-git.sh" commit -q --allow-empty -m "$good" \
  && [[ "$(git log -1 --format=%ae)" = "$bot" ]]) \
  && pass "commit op keeps bot identity" || fail "commit op keeps bot identity"
# An older foreign commit already on the remote branch does not block a new agent commit.
mkrepo "$tmp/old-repo" agent/old
(cd "$tmp/old-repo" && git update-ref refs/remotes/origin/agent/old HEAD \
  && bash "$root/agent-harness/agent-git.sh" commit -q --allow-empty -m "$good" \
  && bash "$root/agent-harness/agent-git.sh" check) \
  && pass "older foreign commit on remote branch does not block" || fail "older foreign commit on remote branch does not block"

echo "-- commit refuses a bad message"
mkrepo "$tmp/msg-repo" agent/msg
msgc() { (cd "$tmp/msg-repo" && bash "$root/agent-harness/agent-git.sh" commit -q --allow-empty "$@"); }
if msgc -m "$good" > /dev/null 2>&1; then pass "agent commit accepts the repo format"; else fail "agent commit accepts the repo format"; fi
printf '%s\n' "$good" > "$tmp/msg.txt"
if msgc -F "$tmp/msg.txt" > /dev/null 2>&1; then pass "agent commit accepts a message file"; else fail "agent commit accepts a message file"; fi
# Combined short options, as git accepts them.
if msgc -am "$good" > /dev/null 2>&1; then pass "agent commit accepts -am"; else fail "agent commit accepts -am"; fi
if msgc -qm "$good" > /dev/null 2>&1; then pass "agent commit accepts -qm"; else fail "agent commit accepts -qm"; fi
if msgc "-m$good" > /dev/null 2>&1; then pass "agent commit accepts an attached -m<message>"; else fail "agent commit accepts an attached -m<message>"; fi
if msgc "-F$tmp/msg.txt" > /dev/null 2>&1; then pass "agent commit accepts an attached -F<file>"; else fail "agent commit accepts an attached -F<file>"; fi
for form in -am -qm; do
  out=$(msgc "$form" "chore: x" 2>&1) && code=0 || code=$?
  if [[ "$code" = 2 ]] && [[ "$out" == *"type prefix"* ]]; then pass "agent commit refuses a bad message given with $form"; else fail "agent commit refuses a bad message given with $form (exit $code)"; fi
done
out=$(msgc -m "chore: x" 2>&1) && code=0 || code=$?
if [[ "$code" = 2 ]] && [[ "$out" == *"type prefix"* ]]; then pass "agent commit refuses a bad message with the script's reason"; else fail "agent commit refuses a bad message (exit $code)"; fi
out=$(msgc 2>&1) && code=0 || code=$?
if [[ "$code" = 2 ]] && [[ "$out" == *"-m or -F"* ]]; then pass "agent commit refuses when no message is given"; else fail "agent commit refuses when no message is given (exit $code)"; fi

finish
