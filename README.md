# Titan Protocol

A Warp Studio game — early playable prototype built in Godot 4.7.2 with GDScript.

Titan Protocol is a Titanfall-inspired, fast 3D FPS about an **unaligned pilot** with no faction, guided only by a personal sense of justice. The first playable slice is a single-player mission across a connected three-district cyberpunk city: fight through Helix robots and mercenary forces, use pilot mobility, call or pilot a Titan, and face the consequences when you spare or eliminate defeated enemies through your actions.

> Public title note: "Titanfall" is a trademark. The public project name is **Titan Protocol**.

## Status

This is an **early prototype**, not a finished game.

Implemented so far:

- Warp Studio splash → centered main menu → connected city mission flow.
- Pilot movement: WASD, sprint, jump + double jump, air strafe, automatic wall-run near walls, slide with a real speed burst.
- Pilot weapon: hitscan pulse rifle with ammo, 1.1 s reload, tracers, hit markers, and modular damage stats.
- Pilot death: brief downed state, checkpoint respawn after two seconds, mouse release and recapture.
- Enemy bots: faction-specific stats, colors, and behaviors (guard, flank, rush, snipe), three mission targets plus one non-target Helix bot.
- Titan: AI companion that supports only when you fire, pilotable mode, dash/evade, ejection, low-health auto-eject.
- Modular loadout data: chassis, weapon, ability, cosmetic; speed/armor/damage multipliers.
- Implicit spare-or-eliminate: spare a glowing downed target with `E` to gain an ally; shoot it to eliminate and trigger a Helix reinforcement. No written prompt or paused panel.
- A connected **three-district city slice**: The Flats/Undercity, Neon Market and Corporate Core, linked by elevated highways, with dense instanced facades, window grids, signs, awnings, hovercars, crowds, plazas and skybridges.
- Key interiors: a neon market bar, a corporate lobby and a maintenance tunnel.
- Atmosphere: emissive neon, ambient fill lighting, ACES tonemap and a screen-space rain overlay.
- District checkpoints and a nearest-target waypoint that shows distance and relative direction.
- Low-poly hard-surface assets authored in Sculta: Titan chassis, pilot rifle, Titan cannon, dropship, enemy bot, plus a ten-module city kit and a denser facade tile.
- CC0 1K texture sets from ambientCG for wet asphalt, rusted metal and glass facades, with provenance in `assets/textures/cc0/PROVENANCE.md`.
- Player HUD with objective, consequence text, health, ammo, Titan state, standing, waypoint and hit marker; press `F3` for the debug block (speed, state, FPS).

Planned later:

- More lore and branching decisions.
- Online co-op.
- Full game and free itch.io release.

## Requirements

- Godot **4.7.2** (the project targets Godot 4.7 with Forward Plus + D3D12 on Windows).
- No third-party game assets are required to run. The vendored `addons/godot_ai/` plugin is for AI-tooling only. CC0 textures and Sculta sources are committed in the repo.

## Running

1. Open this folder in Godot 4.7.2.
2. Press Play (F6/F5). The main scene is `res://scenes/ui/studio_intro.tscn`.
3. The Warp Studio splash plays first. Press any key to skip it.
4. On the main menu, click **Start Mission**, or use **Tab → Enter**. Mouse clicks require the game window to be focused.

## Controls

| Action | Input |
|---|---|
| Move | W / A / S / D |
| Sprint | Shift |
| Jump / double jump | Space |
| Slide | C |
| Wall-run | Automatic while airborne near a wall |
| Look | Mouse |
| Fire | Left mouse button |
| Reload | R |
| Enter / exit Titan | E |
| Eject | Q |
| Titan dash | Shift while piloting |
| Spare a downed target | E near the glowing downed body |
| Eliminate a downed target | Shoot the glowing downed body |
| Toggle debug HUD | F3 |

## Project layout

- `scenes/ui/` — splash and main menu. The choice is handled in-world with no UI scene.
- `scenes/levels/city_world.tscn` — connected playable city and first mission; district chunks live in `undercity_district.tscn`, `neon_market_district.tscn` and `corporate_core_district.tscn`.
- `scenes/levels/greybox_arena.tscn` and `neon_district.tscn` — earlier test/blockout levels, kept for comparison.
- `scenes/player/`, `scenes/titan/`, `scenes/enemies/` — playable actors.
- `scripts/` — GDScript for movement, weapons, AI, Titan, mission logic, district builders, UI and quality settings.
- `data/` — loadout, faction, and choice-tuning Resources (`.tres`).
- `assets/source/sculta/` — Sculta-Pipe sources for actors and the city kit.
- `assets/models/` — exported GLB models and preview PNGs.
- `assets/textures/cc0/` — ambientCG CC0 texture sets and provenance.
- `assets/materials/` — Godot material resources using those textures.
- `assets/branding/`, `shaders/` — Warp Studio splash assets and city rain shader.
- `judge_pack/` — screenshots and a short showcase clip for external review.

## Sculta and CC0 tooling

Hard-surface models are authored with [Sculta](https://github.com/wrong-nebula/sculta), a pure-Rust headless 3D modeling engine. Source `.sculta` files are kept in the repo so the models remain reproducible. Sculta itself is GPL-3.0; generated meshes are normally not derivative works, but provenance is preserved here. City textures come from ambientCG under CC0 1.0; see `assets/textures/cc0/PROVENANCE.md`.

## AI tooling

The project includes the native `godot-ai` MCP addon (v4.5.3) under `addons/godot_ai/`, wired as an autoload and editor plugin. It lets an AI assistant drive a live Godot editor. It is development tooling only and is not required to play the game.

## Known issues

- Performance is tuned for an Intel UHD 620 iGPU at a 720p-equivalent internal render scale. Settings can be raised through `scripts/systems/quality_settings.gd`.
- The city is a dense playable slice, not a fully simulated open world. Most detail geometry is visual-only and collision is deliberately simple.
- Mouse clicks on menu buttons require the game window to be focused; keyboard navigation works reliably.
- AI-driven MCP input can hold an action but does not always produce just-pressed events; real keyboard input is authoritative for edge-triggered actions like reload and interact.
- Stale editor-log parser entries from earlier class-cache reloads may remain in the Godot editor log, but they do not appear during runs.

## Roadmap

1. Toolchain: Sculta + MCP, folders, quality settings — done.
2. Greybox movement slice — done.
3. Combat, bots, Titan core, loadouts — done.
4. First mission, factions, choices, Warp Studio splash — done.
5. Review-driven fixes: implicit choice, player HUD, death/respawn, feedback — done.
6. Three-district connected city, interiors, rain, mission spread — done.
7. Online co-op.
8. Full game, measured performance pass, free itch.io release.
