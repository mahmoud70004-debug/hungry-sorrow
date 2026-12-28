# Hungry Sorrow

First-person psychological horror survival, low poly, for phones. You are the thing under the cemetery.

**Status:** Phase 1 playable: wake, dig through a wall, dig up into one grave, feed.

- Engine: Godot 4.7.2, Compatibility renderer
- Design: [`docs/design/`](docs/design/) (Arabic). All in-game text is English.
- Godot MCP: `.mcp.json` starts `tools/godot-mcp.sh`, which installs a pinned Godot and a pinned [godot-mcp](https://github.com/mahmoud70004-debug/godot-mcp) on first use (Linux x86_64; needs `node`, `npm`, `git`, `curl`, `unzip`).

```bash
tools/godot-mcp.sh --setup      # install only
tools/godot.sh --path . --quit  # boot check
```

## Play in the browser

Every push to `main` is published by `.github/workflows/pages.yml` to
https://mahmoud70004-debug.github.io/hungry-sorrow/. The corner shows the build number.
Repository setting needed once: Settings → Pages → Source → GitHub Actions.
