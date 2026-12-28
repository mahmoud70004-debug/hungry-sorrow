# Hungry Sorrow

Godot 4.7.2 horror survival game for phones. The user writes in Arabic and works from a phone; reply in Arabic. All in-game text is English.

## Design
- Source of truth: `docs/design/*.md`. Tags: [معتمد] decided by the user, [أساس] from the first design document, [مقترح] proposed by Claude and not approved yet. Do not treat [مقترح] as decided.
- To find something, run in `docs/design/`: `uvx --from graphifyy==0.9.137 graphify query "<question>"`, then read only the lines it points to.
- When a decision changes, edit the design file first. The graph is a derived index.

## Godot
- The `godot` MCP server comes from `.mcp.json`. Shell equivalent: `tools/godot.sh --path .`.
- Cloud sessions have no display, so Godot runs headless and `launch_editor` is not useful there.
- Before each commit: `tools/godot.sh --path . --import` then `tools/godot.sh --path . --quit-after 5`, with no errors.
- Compatibility renderer only. Keep to phone budgets: few dynamic lights, few materials, low-poly meshes.

## Web build
- The user tests every change at https://mahmoud70004-debug.github.io/hungry-sorrow/. A push to `main` publishes it.
- Before pushing gameplay or visual changes: run `tools/export-web.sh` and open the result in Chromium at phone size, checking for console errors. The browser build must stay single-threaded.
- This repository is public. Never commit secrets.
