#!/usr/bin/env bash
# Lighthouse (mobile and desktop) on every route.
# Usage: scripts/lighthouse.sh [base-url]
# Requires: npx, python3, Chrome (CHROME_PATH); the release build needs trunk
#
# No argument: release build, served locally. Reports in .local/lighthouse/.
# With a base URL: audit that site, no build. Reports in .local/lighthouse-live/.
set -euo pipefail

routes="/ /blog /blog/hello-world /doodles /doodles/increment /work_history /resume"

if [[ $# -ge 1 ]]; then
  base="${1%/}"
  out=.local/lighthouse-live
  mkdir -p "$out"
else
  port=4173
  base="http://127.0.0.1:$port"
  out=.local/lighthouse
  mkdir -p "$out"
  trunk build --release
  python3 scripts/spa-server.py "$port" &
  server=$!
  trap 'kill $server' EXIT
  sleep 1
fi

export CHROME_PATH=$(command -v google-chrome)
export npm_config_registry=https://registry.npmjs.org/
export NPM_CONFIG_USERCONFIG=/dev/null

for route in $routes; do
  name=$(echo "$route" | tr / _)
  for form in mobile desktop; do
    preset=""
    [[ "$form" = desktop ]] && preset="--preset=desktop"
    npx --yes lighthouse@13.7.0 "$base$route" $preset \
      --only-categories=performance,accessibility,best-practices,seo \
      --chrome-flags="--headless=new" --quiet \
      --output=json --output=html --output-path="$out/$form$name"
  done
done
echo "Reports in $out"
