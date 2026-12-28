#!/usr/bin/env bash
# Exports the browser build to build/web. GitHub Pages runs this on every push.
set -euo pipefail
TEMPLATES_SHA512="ca4d71c4d7b81dfc15d1a98baa07534aa95b03fdda78a0075b06672e1648d2e5f40980c9adc28d23e1b92e732ee7bf3461997aa804af74ec2fcd7a93ccb84079"
VERSION="4.7.2"
cd "$(dirname "${BASH_SOURCE[0]}")/.."

tools/godot-mcp.sh --setup-godot

# Keep only the single-thread web templates: Pages cannot send the headers threads need.
DIR="${XDG_DATA_HOME:-$HOME/.local/share}/godot/export_templates/$VERSION.stable"
if [ ! -f "$DIR/web_nothreads_release.zip" ]; then
  tmp="$(mktemp -d)"
  trap 'rm -r "$tmp"' EXIT
  curl -fsSL --retry 3 -o "$tmp/t.zip" \
    "https://github.com/godotengine/godot/releases/download/$VERSION-stable/Godot_v$VERSION-stable_export_templates.tpz"
  echo "$TEMPLATES_SHA512  $tmp/t.zip" | sha512sum -c -
  mkdir -p "$DIR"
  unzip -qoj "$tmp/t.zip" templates/version.txt templates/web_nothreads_debug.zip \
    templates/web_nothreads_release.zip -d "$DIR"
fi

# Shown in the corner of the game, so a cached old page is easy to spot.
echo "$(git rev-parse --short HEAD) $(date -u +'%Y-%m-%d %H:%M') UTC" > build_info.txt

rm -rf build/web
mkdir -p build/web
touch build/.gdignore
tools/godot.sh --path . --import
tools/godot.sh --path . --export-release Web build/web/index.html
test -s build/web/index.pck && test -s build/web/index.wasm
