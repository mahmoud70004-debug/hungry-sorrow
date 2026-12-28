#!/usr/bin/env bash
# Runs the pinned Godot. Without a display (cloud sessions) it adds --headless.
set -euo pipefail
BIN="${HS_GODOT_BIN:-$(ls "${XDG_CACHE_HOME:-$HOME/.cache}"/hungry-sorrow/godot-*-stable 2>/dev/null | sort -V | tail -1)}"
[ -x "$BIN" ] || { echo "Godot is not installed: run tools/godot-mcp.sh --setup" >&2; exit 1; }
if [ -z "${DISPLAY:-}${WAYLAND_DISPLAY:-}" ] && [[ " $* " != *" --headless "* ]]; then
  set -- --headless "$@"
fi
exec "$BIN" "$@"
