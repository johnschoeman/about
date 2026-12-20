#!/usr/bin/env bash
# Print each route path declared in src/app/app.rs, one per line.
# Usage: scripts/list-routes.sh
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
ROUTES_FILE="$REPO_ROOT/src/app/app.rs"

route_paths() {
  local file="$1"
  grep -o 'path=path!("[^"]*")' "$file" | sed 's/^path=path!("//; s/")$//'
}

route_paths "$ROUTES_FILE"
