#!/usr/bin/env bash
# Test module: the daemon harness installer (agent-harness/install.sh). Hermetic: it
# installs into a temp directory and asserts on the settings file it generates.
. "$(dirname "$0")/../lib.sh"

secrets="$root/agent-harness/config/protected-secrets.json"
AGENT_HARNESS_DIR="$tmp/harness" bash "$root/agent-harness/install.sh" > /dev/null 2>&1
hs="$tmp/harness/mika-settings.json"

if jq -e --arg c "bash $tmp/harness/block-dangerous-git.sh" \
  '.hooks.PreToolUse[0].matcher == "Bash" and .hooks.PreToolUse[0].hooks[0].command == $c' "$hs" > /dev/null 2>&1
then pass "installer registers the hook by absolute path"; else fail "installer registers the hook by absolute path"; fi
while read -r d; do
  if jq -e --arg r "Read($d/**)" '.permissions.deny | index($r)' "$hs" > /dev/null 2>&1
  then pass "installed settings deny Read $d"; else fail "installed settings deny Read $d"; fi
done < <(jq -r '.directories[]' "$secrets")
printf '%s' '{"tool_input":{"command":"git push origin main"}}' | bash "$tmp/harness/block-dangerous-git.sh" > /dev/null 2>&1; rc=$?
[[ "$rc" = 2 ]] && pass "installed hook blocks a push of main" || fail "installed hook blocks a push of main"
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
if jq -e '.sandbox.network.strictAllowlist == true and ([.sandbox.excludedCommands[] | select(test("agent-git.sh|netlify-readonly.sh|^multica|MULTICA_CLI_PATH"))] | length) == 4 and (.sandbox.excludedCommands | length) == 4' "$hs" > /dev/null 2>&1
then pass "sandbox excludes only multica, its CLI-path form and the two wrappers, and refuses other hosts"; else fail "sandbox excludes only multica and the two wrappers, and refuses other hosts"; fi

finish
