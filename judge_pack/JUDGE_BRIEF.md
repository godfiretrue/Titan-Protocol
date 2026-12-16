# Titan Protocol — Judge Brief

This pack is for Claude, ChatGPT, and the user to review the current prototype together.

## Context

Titan Protocol is an early Godot 4.7.2 prototype of a fast, Titanfall-inspired FPS. It is **not** a finished commercial game. The target is a future free itch.io release. The developer machine is an HP EliteBook with an Intel i5-8365U and Intel UHD 620 iGPU, so the internal render target is 720p-equivalent and the art is deliberately low-poly.

The public title is **Titan Protocol**, a Warp Studio game. "Titanfall" is a trademark and is only used here to describe the design inspiration.

## What is implemented

- Warp Studio splash → main menu → first mission.
- Pilot movement: WASD, sprint, double jump, air strafe, automatic wall-run, slide.
- Hitscan pulse rifle with ammo/reload and modular damage stats.
- Four enemy bots: three faction mission targets (Kestrel Contractors, Rust Hounds, Vulture Syndicate) and one non-target Helix robot.
- Titan: AI companion, pilotable mode, dash/evade, E ejection, low-health auto-eject.
- Data-driven loadouts, factions, and an **implicit in-world** spare-or-eliminate decision with visible consequences.
- Five Sculta-authored low-poly hard-surface models: Titan chassis, pilot rifle, Titan cannon, dropship, enemy bot.
- Player HUD with health, ammo, Titan state, objective, standing, and consequences; F3 toggles the debug block.
- The Neon District: a larger coherent level with arrival plaza, wall-run lane, jump platforms, combat plaza, towers, skybridge, and city perimeter.

## How to run

1. Open the project root in Godot 4.7.2.
2. Press Play. Main scene: `res://scenes/ui/studio_intro.tscn`.
3. Skip the splash with any key.
4. Click **Start Mission**, or use **Tab → Enter** if the window is not focused.
5. Controls are in the root `README.md`.

## Artifacts in this pack

- `screenshots/splash.png` — Warp Studio splash.
- `screenshots/main_menu.png` — main menu.
- `screenshots/mission.png` — in-mission HUD and the earlier greybox arena.
- `screenshots/district.png` — the Neon District combat plaza, corporate towers, and dropship.
- `screenshots/consequence.png` — implicit spare outcome shown in the world, with no choice panel.
- `screenshots/spare_outcome.png` — standing after sparing a target.
- `screenshots/mission_complete.png` — final standing after resolving all targets.
- `titan_protocol_showcase.mp4` — 10-second 1280×720 slideshow of the seven captures above.

## Rubric — score each 1 to 5

Use 1 = major problem, 3 = acceptable prototype, 5 = strong even for a larger game.

### 1. Game design

- Do the movement, Titan, and choice pillars feel coherent?
- Is the unaligned-pilot identity clear from what is shown?
- Does spare-or-eliminate change anything meaningful, even at prototype scale?
- Are factions distinguishable, or still just recolored bots?

### 2. Code quality

- Read `scripts/` with scalability in mind. Are responsibilities separated sensibly?
- Are signals, Resources, and groups used appropriately?
- Are there obvious bugs, fragile node paths, or GDScript anti-patterns?
- Is the code teachable for a beginner developer, or overly clever?

### 3. Gameplay feel

- Do wall-run, double jump, slide, and Titan dash read as fast and responsive?
- Is the HUD readable without clutter?
- Is the in-world spare/eliminate consequence readable without a written prompt?
- Does the Titan read as both a companion and a vehicle?

### 4. Art and presentation

- Is the low-poly hard-surface style consistent across Sculta assets?
- Do the Warp Studio splash and menu feel like the same game as the arena?
- Are colors and faction markers readable at gameplay distance?
- What one art change would most improve the prototype?

### 5. Performance and technical direction

- Is the 720p/iGPU target handled plausibly?
- Are draw calls, materials, lights, and collision shapes used conservatively?
- Is the Sculta → GLB → Godot pipeline reproducible from the repo?
- What is the next bottleneck likely to be?

## Questions for the judges

1. What is the single strongest idea here?
2. What is the single biggest risk?
3. What should be cut, simplified, or fixed before adding more content?
4. What should be preserved exactly as-is?
5. If you were the user, what would you work on next?

## Ground rules

- Judge the **current prototype**, not the implied full game.
- Be specific and kind. Point to files or screenshots when possible.
- Treat feedback as advisory; the user remains the final design authority.
