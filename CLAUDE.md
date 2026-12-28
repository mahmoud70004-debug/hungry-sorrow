# Hungry Sorrow

Godot 4.7.2 horror survival game for phones. The user writes in Arabic and works from a phone; reply in Arabic. All in-game text is English.

## Design
- Source of truth: `docs/design/*.md`. Tags: [معتمد] decided by the user, [أساس] from the first design document, [مقترح] proposed by Claude and not approved yet. Do not treat [مقترح] as decided.
- To find something, run in `docs/design/`: `uvx --from graphifyy==0.9.137 graphify query "<question>"`, then read only the lines it points to.
- When a decision changes, edit the design file first. The graph is a derived index.

## Godot
- The `godot` MCP server comes from `.mcp.json`. Shell equivalent: `tools/godot.sh --path .`.
- Cloud sessions have no display, so Godot runs headless and `launch_editor` is not useful there.
- Before each commit: `tools/godot.sh --path . --import`, then `tools/godot.sh --path . --fixed-fps 60 --script res://tests/playthrough.gd` must print PASS.
- To see the game: `xvfb-run -a tools/godot.sh --path . --rendering-driver opengl3 --audio-driver Dummy --fixed-fps 60 --script res://tests/playthrough.gd -- --shots=DIR`. Look at the pictures: passing tests do not prove it looks right.
- All level positions are in `scripts/world/layout.gd`. After changing it or `surface_nets.gd`, run `tools/godot.sh --path . --script res://scripts/bake/bake_world.gd`.
- Sounds and the soil texture come from `tools/make_assets.py`. The creature's lines are in `data/monologue.json`.
- Compatibility renderer only. Keep to phone budgets: few dynamic lights, few materials, low-poly meshes.

## Web build
- The user tests every change at https://mahmoud70004-debug.github.io/hungry-sorrow/. A push to `main` publishes it.
- Before pushing gameplay or visual changes: run `tools/export-web.sh` and open the result in Chromium at phone size, checking for console errors. The browser build must stay single-threaded.
- This repository is public. Never commit secrets.
