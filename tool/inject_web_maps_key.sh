#!/usr/bin/env bash
# Replaces the GOOGLE_MAPS_API_KEY placeholder in the built web/index.html.
# Usage: GOOGLE_MAPS_API_KEY=... tool/inject_web_maps_key.sh [build/web]
set -euo pipefail
: "${GOOGLE_MAPS_API_KEY:?GOOGLE_MAPS_API_KEY is required}"
target="${1:-build/web}/index.html"
sed -i.bak "s|js?key=GOOGLE_MAPS_API_KEY|js?key=${GOOGLE_MAPS_API_KEY}|" "$target"
rm -f "$target.bak"
