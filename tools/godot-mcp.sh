#!/usr/bin/env bash
# Starts the Godot MCP server for this project (Linux x86_64).
# First run downloads a pinned Godot and builds a pinned godot-mcp into the cache.
# stdout belongs to the MCP protocol, so all setup output goes to stderr.
# "--setup" only installs. "--setup-godot" only installs Godot.
set -euo pipefail

GODOT_VERSION="4.7.2-stable"
GODOT_SHA512="9aa00f7a605200940bce3027a567b782f49bd8e940dd06ae9e987bd65aee1b1467edd56ed84fcdcbdd44354bf613bdbb4e5d2913e925850368e150c59ed54c65"
MCP_REPO="https://github.com/mahmoud70004-debug/godot-mcp"
MCP_COMMIT="f9160821a3f73fb38084ae1aacb1eb72972db69e"

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CACHE="${XDG_CACHE_HOME:-$HOME/.cache}/hungry-sorrow"
export HS_GODOT_BIN="$CACHE/godot-$GODOT_VERSION"
MCP_DIR="$CACHE/godot-mcp-$MCP_COMMIT"
mkdir -p "$CACHE"

setup() {
  if [ ! -x "$HS_GODOT_BIN" ]; then
    local tmp name="Godot_v${GODOT_VERSION}_linux.x86_64"
    tmp="$(mktemp -d "$CACHE/tmp.XXXXXX")"
    curl -fsSL -o "$tmp/godot.zip" \
      "https://github.com/godotengine/godot/releases/download/$GODOT_VERSION/$name.zip"
    echo "$GODOT_SHA512  $tmp/godot.zip" | sha512sum -c -
    unzip -q "$tmp/godot.zip" -d "$tmp"
    mv "$tmp/$name" "$HS_GODOT_BIN"
    rm -r "$tmp"
  fi
  [ "$1" = "--setup-godot" ] && return 0
  if [ ! -f "$MCP_DIR/build/index.js" ]; then
    [ -d "$MCP_DIR/.git" ] || git init -q "$MCP_DIR"
    git -C "$MCP_DIR" fetch -q --depth 1 "$MCP_REPO" "$MCP_COMMIT"
    git -C "$MCP_DIR" checkout -q --detach FETCH_HEAD
    (cd "$MCP_DIR" && npm ci --no-audit --no-fund)
  fi
}

(
  flock 9
  setup "${1:-}"
) 9>"$CACHE/setup.lock" >&2

case "${1:-}" in --setup|--setup-godot) exit 0 ;; esac

export GODOT_PATH="${GODOT_PATH:-$ROOT/tools/godot.sh}"
exec node "$MCP_DIR/build/index.js"
