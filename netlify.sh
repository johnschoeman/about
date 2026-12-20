#!/usr/bin/env bash
# Netlify build: install trunk and tailwindcss, then build the release site.
set -euo pipefail

echo "---- Start netlify.sh"

echo "---- Install trunk"
brew install trunk

echo "---- Install tailwindcss"
brew install tailwindcss

echo "---- Build app"
trunk build --release
