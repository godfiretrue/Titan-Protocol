# Titan Protocol

A Warp Studio game — early playable prototype built in Godot 4.7.2 with GDScript.

Titan Protocol is a Titanfall-inspired, fast 3D FPS about an **unaligned pilot** with no faction, guided only by a personal sense of justice. The first playable slice is a single-player mission in a neon corporate district: fight through Helix robots and mercenary forces, use pilot mobility, call or pilot a Titan, and decide whether defeated enemies are spared or eliminated.

> Public title note: "Titanfall" is a trademark. The public project name is **Titan Protocol**.

## Status

This is an **early prototype**, not a finished game.

Implemented so far:

- Warp Studio splash → main menu → first mission flow.
- Pilot movement: WASD, sprint, jump + double jump, air strafe, automatic wall-run near walls, slide.
- Pilot weapon: hitscan pulse rifle with ammo, reload, tracers, and modular damage stats.
- Enemy bots: chase, shoot, faction-specific stats and colors, three mission targets plus one non-target Helix bot.
- Titan: AI companion, pilotable mode, dash/evade, ejection, low-health auto-eject.
- Modular loadout data: chassis, weapon, ability, cosmetic; speed/armor/damage multipliers.
- Choice system: spare-or-eliminate with standing changes and mission completion state.
- Low-poly hard-surface assets authored in Sculta: Titan chassis, pilot rifle, Titan cannon, dropship, enemy bot.
- Debug HUD showing speed, movement state, FPS, pilot HP, ammo, Titan HP, loadout, objective, and standing.

Planned later:

- More lore and branching decisions.
- Online co-op.
- Full game and free itch.io release.

## Requirements

- Godot **4.7.2** (the project targets Godot 4.7 with Forward Plus + D3D12 on Windows).
- No third-party game assets are required to run. The vendored `addons/godot_ai/` plugin is for AI-tooling only.

## Running

1. Open this folder in Godot 4.7.2.
2. Press Play (F6/F5). The main scene is `res://scenes/ui/studio_intro.tscn`.
3. The Warp Studio splash plays first. Press any key to skip it.
4. On the main menu, use **Tab → Enter** to press *Start Mission*. Mouse clicks may require the game window to be focused.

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
| Choice: spare | 1 |
| Choice: eliminate | 2 |

## Project layout

- `scenes/ui/` — splash, main menu, choice panel.
- `scenes/levels/greybox_arena.tscn` — first mission arena.
- `scenes/player/`, `scenes/titan/`, `scenes/enemies/` — playable actors.
- `scripts/` — GDScript for movement, weapons, AI, Titan, mission logic, UI, and quality settings.
- `data/` — loadout, faction, and choice Resources (`.tres`).
- `assets/source/sculta/` — Sculta-Pipe source files for hard-surface models.
- `assets/models/` — exported GLB models and preview PNGs.
- `assets/branding/`, `shaders/` — Warp Studio splash assets.
- `judge_pack/` — screenshots and a short showcase clip for external review.

## Sculta tooling

Hard-surface models are authored with [Sculta](https://github.com/wrong-nebula/sculta), a pure-Rust headless 3D modeling engine. Source `.sculta` files are kept in the repo so the models remain reproducible. Sculta itself is GPL-3.0; generated meshes are normally not derivative works, but provenance is preserved here.

## AI tooling

The project includes the native `godot-ai` MCP addon (v4.5.3) under `addons/godot_ai/`, wired as an autoload and editor plugin. It lets an AI assistant drive a live Godot editor. It is development tooling only and is not required to play the game.

## Known issues

- Performance is tuned for an Intel UHD 620 iGPU at a 720p-equivalent internal render scale. On stronger GPUs, settings can be raised through `scripts/systems/quality_settings.gd`.
- The mission is intentionally short and greybox-styled; visual polish and full level art are later phases.
- Mouse click on menu buttons may not register when the game window is not focused; keyboard navigation works reliably.
- Stale editor-log parser entries from earlier class-cache reloads may remain in the Godot editor log, but they do not appear during runs.

## Roadmap

1. Toolchain: Sculta + MCP, folders, quality settings — done.
2. Greybox movement slice — done.
3. Combat, bots, Titan core, loadouts — done.
4. First mission, factions, choices, Warp Studio splash — done.
5. Online co-op.
6. Full game, performance pass, free itch.io release.
