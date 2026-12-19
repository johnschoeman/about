#!/usr/bin/env bash
# Release build, then Lighthouse (mobile and desktop) on every route.
set -eu

port=4173
out=.local/lighthouse
routes="/ /about /blog /blog/hello-world /doodles /doodles/increment /work_history /resume"

mkdir -p "$out"
trunk build --release

python3 scripts/spa-server.py "$port" &
server=$!
trap 'kill $server' EXIT
sleep 1

export CHROME_PATH=$(command -v google-chrome)
export npm_config_registry=https://registry.npmjs.org/
export NPM_CONFIG_USERCONFIG=/dev/null

for route in $routes; do
  name=$(echo "$route" | tr / _)
  for form in mobile desktop; do
    preset=""
    [ "$form" = desktop ] && preset="--preset=desktop"
    npx --yes lighthouse@13.7.0 "http://127.0.0.1:$port$route" $preset \
      --only-categories=performance,accessibility,best-practices,seo \
      --chrome-flags="--headless=new" --quiet \
      --output=json --output=html --output-path="$out/$form$name"
  done
done
echo "Reports in $out"
