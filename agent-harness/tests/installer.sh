#!/usr/bin/env bash
# Test module: the daemon harness installer (agent-harness/install.sh). Hermetic: it
# installs into a temp directory and asserts on the settings file it generates.
. "$(dirname "$0")/../lib.sh"

secrets="$root/agent-harness/config/protected-secrets.json"
AGENT_HARNESS_TOOLCHAIN_PATH="/opt/tools/bin:/usr/bin" AGENT_HARNESS_CACHE="$tmp/cache" AGENT_HARNESS_DIR="$tmp/harness" bash "$root/agent-harness/install.sh" > /dev/null 2>&1
hs="$tmp/harness/mika-settings.json"

if jq -e --arg c "bash $tmp/harness/block-dangerous-git.sh --agent" \
  '.hooks.PreToolUse[0].matcher == "Bash" and .hooks.PreToolUse[0].hooks[0].command == $c' "$hs" > /dev/null 2>&1
then pass "installer registers the hook by absolute path in agent mode"; else fail "installer registers the hook by absolute path in agent mode"; fi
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
if jq -e '.sandbox.network.strictAllowlist == true and ([.sandbox.excludedCommands[] | select(test("agent-git.sh|netlify-readonly.sh|^multica"))] | length) == 3 and (.sandbox.excludedCommands | length) == 3' "$hs" > /dev/null 2>&1
then pass "sandbox excludes only multica and the two wrappers, and refuses other hosts"; else fail "sandbox excludes only multica and the two wrappers, and refuses other hosts"; fi

if jq -e '.env.PATH == "/opt/tools/bin:/usr/bin"' "$hs" > /dev/null 2>&1
then pass "installed settings put the toolchain on PATH"; else fail "installed settings put the toolchain on PATH"; fi
AGENT_HARNESS_TOOLCHAIN_PATH="" bash "$root/agent-harness/install.sh" --print-settings > "$tmp/no-path.json" 2> /dev/null
if jq -e '.env | has("PATH") | not' "$tmp/no-path.json" > /dev/null 2>&1
then pass "installed settings omit PATH when there is no toolchain"; else fail "installed settings omit PATH when there is no toolchain"; fi

if jq -e --arg c "$tmp/cache" '.env.CARGO_HOME == ($c + "/cargo") and .env.XDG_CACHE_HOME == ($c + "/xdg") and (.sandbox.filesystem.allowWrite | index($c)) != null' "$hs" > /dev/null 2>&1
then pass "builds use a dedicated cache the sandbox may write"; else fail "builds use a dedicated cache the sandbox may write"; fi
if jq -e '.sandbox.network.allowedDomains | index("release-assets.githubusercontent.com")' "$hs" > /dev/null 2>&1
then pass "sandbox allows GitHub release downloads"; else fail "sandbox allows GitHub release downloads"; fi

finish
