# Titan Protocol — prototype review

**Review date:** 15 December 2026  
**Scope:** Current repository, judge-pack screenshots, source scripts, and attempted live launch. This is a prototype review, not a verdict on a planned full game.

## Verdict

There is a promising playable-slice concept here: a fast pilot, a powerful Titan, and a choice after combat can support a distinctive rhythm. The project already has a coherent set of systems and a useful source-art pipeline. Right now, though, it reads more like a feature checklist than a tightly designed vertical slice. The biggest blocker is basic reliability: the main scene did not run in this review because Godot reported `Could not find type "QualitySettings"` at `scripts/levels/greybox_arena.gd:5`. That blocks hands-on verification of movement, combat, and Titan handling.

The judge-pack mission capture shows the intended loop and a choice prompt, but the environment is mostly dark, broad unbroken surfaces with little spatial information. The debug HUD dominates the view, and it reports 5 FPS in that saved capture. This may be a capture/editor condition rather than representative performance; it needs a fresh, repeatable measurement before drawing a firm performance conclusion.

## Rubric scores

| Area | Score | Read |
|---|---:|---|
| Game design | 2/5 | Strong ingredients, but the mission’s core promise and choice consequences are not yet demonstrated. |
| Code quality | 2/5 | Reasonably separated scripts and signals, but the launch blocker and several fragile/gameplay shortcuts need attention. |
| Gameplay feel | 2/5 | Movement/combat are implemented in code, but live feel could not be verified. HUD and choice interruption need polish. |
| Art and presentation | 2/5 | Distinct studio splash/menu and a consistent low-poly direction are a start; mission readability and visual identity are weak in the capture. |
| Performance and technical direction | 2/5 | A low-end target is considered, but no current reliable benchmark is available and the saved capture reports 5 FPS. |

Scores reflect the current evidence and prototype state; the gameplay score is deliberately conservative because the build failed before play.

## What is working

- **The pilot/Titan contrast is the strongest idea.** The player can enter and leave a durable mech that also acts as a companion. That creates room for meaningful risk, tactical choices, and spectacle.
- **The project has a sensible first-slice footprint.** One arena, a small enemy set, a single weapon loop, and a moral decision are a reasonable prototype scope.
- **Several responsibilities are separated cleanly.** `PilotController`, `PilotWeapon`, `EnemyBot`, `Titan`, `MissionDirector`, and the data Resources each have understandable roles. Signals connect much of the HUD and mission flow.
- **The project keeps authored source alongside exports.** The Sculta source files and exported GLBs give the art pipeline a plausible reproducibility story.
- **The menu is legible and uncluttered.** The saved main-menu capture is simple and its primary action is obvious, even if its plain grey presentation does not yet sell the game’s world.

## Main design and implementation issues

### 1. Make the game launch reliably first

The editor launched the project, but the game did not become live. The captured error names `QualitySettings` as unresolved from `greybox_arena.gd`, despite `scripts/systems/quality_settings.gd` declaring `class_name QualitySettings`. I can confirm the error, but I cannot determine from this run alone whether the cause is a stale/broken global script class cache, an import/indexing problem, or something else. Resolve the cause and verify a clean editor restart and main-scene launch before evaluating the rest of the build.

### 2. Turn the movement list into a readable movement course

Wall-run, double jump, air strafe, and slide are present in `scripts/player/pilot_controller.gd`, but the arena capture does not show clear routes, affordances, or landmarks that teach and reward these moves. Build one short traversal sequence that makes the intended movement chain unmistakable, then tune the geometry around it. The player should understand where to go and feel a clear payoff for chaining movement.

### 3. Give choices consequences beyond a counter

`MissionDirector.resolve()` updates standing and spared/eliminated totals. The choice Resource supplies prompt text and score deltas, but there is no visible downstream effect in the reviewed slice. The design notes promise later options that react to standing; deliver one small consequence now (a changed line, ally response, route/access change, or mission ending variation). Otherwise the spare/eliminate prompt feels cosmetic. Also clarify why the target is downed and what the player is choosing in fiction.

### 4. Make faction identity mechanical and visual

`EnemyBot` applies faction health, movement speed, firing rate, damage, and a colored faction band. `behavior_tag` is currently descriptive data rather than behavior. That means the groups risk feeling like stat variants/recolors. Give each faction one readable combat behavior and a distinctive silhouette, weapon effect, or movement pattern before expanding the roster.

### 5. Separate player-facing HUD from debug instrumentation

The mission screenshot’s top-left text block occupies a large portion of the screen and combines FPS, movement state, speed, pilot health, ammo, Titan health, loadout, objective, and standing. That is useful for development, but too noisy as the default player presentation. Keep objective, health, ammo, Titan state, and choice feedback prominent; put FPS, speed, and movement state behind a debug toggle. Improve contrast and screen-space hierarchy, and make the objective actionable rather than just a counter.

### 6. Rework the combat/choice beat for legibility

The saved choice capture pauses gameplay and centers a prompt, which makes the decision hard to miss. However, the background remains visually busy and the prompt copy and button labels compete. Add a clean combat-to-choice transition, a concise summary of the downed target and stakes, and visible confirmation after selection. Ensure focus, keyboard, and mouse controls all work consistently.

## Code and gameplay risks to address

- **Pilot death currently teleports and restores health immediately.** `PilotController.take_damage()` resets the player at the origin with full health. This is easy to test but removes failure, feedback, and recovery stakes. Add a clear down/death/restart or checkpoint loop before balancing combat.
- **Enemy movement has no navigation or obstacle handling.** `EnemyBot` steers directly toward the player and raycasts shots; arena geometry can make bots press into walls or behave unreliably. For a tiny arena this may suffice, but test edge cases and add navigation or simple steering as soon as the layout needs it.
- **Weapon feedback is thin.** The pulse rifle makes a short-lived tracer and decreases ammo, but the reviewed implementation has no hit confirmation, reload time, recoil, or audio feedback. Instant reload also removes a useful combat decision. Add a minimum feedback pass before adding more weapons.
- **Choice-state bookkeeping deserves hardening.** The target is counted as resolved when downed, before the player makes a choice; the single `_resolving` flag gates the flow. It works for a sequential pause, but makes future multi-target or asynchronous decisions brittle. Track downed and resolved targets distinctly and guard against duplicate resolution.
- **Titan combat targeting is rudimentary.** The Titan picks the nearest enemy and fires a direct ray; it has no explicit line-of-sight acquisition feedback, target selection, or friendly-fire/occlusion explanation. The Titan should visibly communicate what it is doing when left as a companion.
- **The advertised loadout system is data, not yet a player-facing system.** The scripts apply a few multipliers and show a description, but there is no selection/customization flow in the reviewed slice. Keep the data architecture, but avoid presenting this as a playable customization feature until the player can choose and understand a tradeoff.
- **Static paths and scene assumptions are acceptable at this scale but should be surfaced.** For example, `PilotWeapon` assumes `../Camera3D`; the arena controller assumes all named nodes exist. Add clear validation/assertions or references as this prototype grows.

## Art, performance, and technical direction

The low-poly hard-surface direction is appropriate for the stated iGPU target, and the menu/splash can establish a studio identity. The mission needs more shape language and color discipline: purposeful silhouettes, navigable landmarks, faction color accents, readable lighting, and a focal point for the objective. From the supplied mission screenshot, the arena’s black/purple/cyan planes obscure rather than explain space. The single most valuable art change is to light and dress one compact combat lane so the player, enemies, cover, Titan, and traversal route are immediately distinguishable.

Do not treat the screenshot’s 5 FPS as a definitive benchmark, but do treat it as a red flag to investigate. Capture a fresh gameplay frame and record FPS, resolution, render scale, draw calls, and GPU/CPU conditions on the target machine. Test both a clean boot and a sustained combat scene. The current review could not validate the settings script because the main scene failed before gameplay.

## Recommended order of work

1. Fix and document the `QualitySettings` class resolution error; launch the main scene from a fresh editor session.
2. Verify the complete splash → menu → arena flow and test movement/combat/Titan with a short, repeatable play script.
3. Make one arena lane teach movement and one enemy encounter demonstrate pilot/Titan teamwork.
4. Make one spare/eliminate choice produce a concrete, visible consequence.
5. Replace the default debug block with a player HUD; leave developer telemetry on a toggle.
6. Add essential combat feedback and a real death/restart loop; then benchmark performance.
7. Only then add more weapons, factions, loadout UI, co-op, or mission content.

## Answers to the judge questions

1. **Strongest idea:** Switching between a high-mobility pilot and a vulnerable, powerful Titan companion/piloted vehicle.
2. **Biggest risk:** The prototype’s breadth outruns its reliability and polish; the present launch blocker makes every advertised feature hard to trust.
3. **Fix before adding content:** Resolve the startup error, then make one short mission loop readable and consequential.
4. **Preserve:** The pilot/Titan dual-mode concept, the modular Resource-driven data direction, and the retained Sculta source assets.
5. **Next:** Get a clean live run, then build a 2–3 minute vertical slice around one traversal route, one coordinated fight, one choice, and one consequence.

## Evidence and limits

- Live run attempted through the connected Godot 4.7.2 editor on 15 December 2026. It failed to become live with the parser error recorded above.
- Visual review used `judge_pack/screenshots/main_menu.png` and `judge_pack/screenshots/mission.png`; these are supplied captures, not frames captured during this review.
- Code review covered the principal player, weapon, enemy, Titan, mission, HUD, menu, choice, and data scripts. I did not run a test suite or obtain a valid runtime performance measurement.

**Plain verdict:** There is a real game idea in here, but the current build has not yet earned the “Titanfall-like movement shooter” label through a verified, polished play loop. Fix the launch, make one encounter feel excellent, and let every other system serve that slice. That’s the next level-up.
