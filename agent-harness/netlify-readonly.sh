#!/usr/bin/env bash
# Read-only Netlify API wrapper for agents.
# Usage: agent-harness/netlify-readonly.sh <operation> [deploy_id]
# Requires: npx (netlify CLI); NETLIFY_AUTH_TOKEN and NETLIFY_SITE_ID in the file named by NETLIFY_ENV_FILE (mode 600)
#
# Loads NETLIFY_AUTH_TOKEN and NETLIFY_SITE_ID from a file outside the repo.
# Only the operations below are allowed. This is a guardrail, not a boundary:
# the token itself has full account access (Netlify has no scoped tokens).
set -euo pipefail

env_file="${NETLIFY_ENV_FILE:-$HOME/.config/agent-secrets/netlify.env}"
op="${1:-}"
deploy_id="${2:-}"

case "$op" in
  listSiteDeploys | getSite) data='{"site_id":"%SITE%"}' ;;
  getDeploy | getSiteDeploy) data='{"deploy_id":"%DEPLOY%"}' ;;
  *)
    echo "Allowed operations: listSiteDeploys, getSite, getDeploy <deploy_id>, getSiteDeploy <deploy_id>" >&2
    exit 2
    ;;
esac

if [[ ! -f "$env_file" ]]; then
  echo "Missing $env_file. See CLAUDE.md, Netlify." >&2
  exit 1
fi
if [[ "$(stat -c %a "$env_file")" != "600" ]]; then
  echo "$env_file must have mode 600." >&2
  exit 1
fi

set -a
# shellcheck disable=SC1090
. "$env_file"
set +a

: "${NETLIFY_AUTH_TOKEN:?not set in $env_file}"
: "${NETLIFY_SITE_ID:?not set in $env_file}"

case "$data" in
  *%DEPLOY%*)
    [[ -n "$deploy_id" ]] || { echo "$op needs a deploy_id." >&2; exit 2; }
    case "$deploy_id" in *[!A-Za-z0-9]*) echo "Invalid deploy_id." >&2; exit 2 ;; esac
    data="${data/\%DEPLOY\%/$deploy_id}"
    ;;
  *) data="${data/\%SITE\%/$NETLIFY_SITE_ID}" ;;
esac

export npm_config_registry=https://registry.npmjs.org/
export NPM_CONFIG_USERCONFIG=/dev/null

exec npx --yes netlify-cli@27.23.0 api "$op" --data "$data"
