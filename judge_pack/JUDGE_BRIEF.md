# Titan Protocol — judge brief

## Context

Titan Protocol is a Titanfall-inspired single-player FPS vertical slice built in Godot 4.7 with GDScript. The first mission now takes place in a connected three-district neon city: The Flats / Undercity, Neon Market, and the Corporate Core. The player is an unaligned pilot with their own sense of justice, operating against Helix corporate robots and three mercenary groups (Kestrel Contractors, Rust Hounds, Vulture Syndicate).

The city rebuild is a deliberate art-direction pass: low-poly, semi-realistic cyberpunk with dense instanced facades, emissive signage, wet-looking surfaces, rain, and hand-authored Sculta hard-surface kits. It targets the Intel UHD 620 laptop the project was developed on, using MultiMesh instancing rather than thousands of unique nodes.

## Implemented features

- Warp Studio splash and centered main menu, skipping with any key.
- Connected playable city world with three districts placed at z=0, z=120, and z=260, linked by elevated highway spans, signs, a shared collision plane, and district checkpoints.
- Pilot movement: WASD, sprint, mouse look, jump, double jump, air strafe, automatic wall-run, wall jump, and slide.
- Hitscan pilot rifle with 1.1 s reload, tracers, hit markers, ammo HUD, and damage scaling from a modular loadout resource.
- Enemy bots with faction stats/colors and guard, flanker, rusher and sniper behaviors; downed mission targets remain in the world.
- Pilotable Titan with dash/eject, AI support fire that only triggers while the player fires, and auto-eject at low health.
- Implicit spare-or-eliminate: press E near a downed target to spare it; shoot a downed target to eliminate it. Spared bots become visible allies, eliminations spawn Helix reinforcements, and standing changes are shown in the HUD.
- District-spread mission targets with a compass waypoint and checkpoints as the player moves from Undercity to Neon Market to the Corporate Core.
- Three key interiors: Neon Market bar, Corporate Core lobby, maintenance tunnel.
- Screen-space rain overlay and ACES-tonemapped ambient lighting.
- Player HUD with health, ammo, Titan state, objective, standing, consequence text, waypoint, hit marker, and an F3 debug block.

## How to run

1. Open the project in Godot 4.7.2 and press F5 (main scene is `res://scenes/ui/studio_intro.tscn`).
2. Skip the splash with any key, then click **Start Mission** or press Tab then Enter.
3. Move with WASD, sprint with Shift, jump with Space, slide with C, fire with left mouse, reload with R.
4. Approach a Titan and press E to pilot, Q to eject, Shift to dash while piloted.
5. Down a marked target, then press E near the body to spare or shoot it to eliminate. Follow the waypoint marker to the next district.

## Artifacts

- `screenshots/splash.png` — Warp Studio reveal.
- `screenshots/main_menu.png` — centered TITAN PROTOCOL menu.
- `screenshots/city_world.png` — connected Undercity street with HUD and waypoint.
- `screenshots/district.png` — Neon Market street with dense facades, signs and crowd.
- `screenshots/market_bar.png` — Neon Market bar interior.
- `screenshots/corporate_lobby.png` — Corporate Core lobby interior.
- `screenshots/mission.png` — first-mission combat view.
- `screenshots/consequence.png` — implicit spare consequence with no modal panel.
- `screenshots/spare_outcome.png` — standing after sparing a target.
- `screenshots/mission_complete.png` — final standing after resolving all targets.
- `titan_protocol_showcase.mp4` — 10-second 1280x720 montage of the above views.

## Questions for review

1. Does the city read as a dense, coherent cyberpunk environment despite the low-poly style?
2. Are the three districts visually distinct and navigable using only the waypoint and checkpoints?
3. Are the spare/eliminate consequences readable in-world without a written prompt?
4. Do movement, shooting, Titan piloting and the HUD communicate the Titanfall-inspired loop clearly?
5. What single change would most improve the next iteration?

## Rubric (1 = poor, 5 = excellent)

- **Game design:** clarity of objective, movement/combat loop, consequence model.
- **Code quality:** organization, data-driven resources, signal wiring, GDScript idioms.
- **Gameplay feel:** movement responsiveness, fire feedback, Titan weight and readability.
- **Art:** city density, palette consistency, signage, interiors, rain and lighting.
- **Performance:** smoothness on the target Intel UHD 620 laptop at 720p internal render scale.

## Ground rules

The project is a prototype, not a commercial release. Review the playable build and artifacts as they are; do not assume assets or systems that are not listed above.
