# Titan Protocol: Claude's review (grumpy senior dev edition)

Date: 15 December 2026

## What I actually did (and did not do)

I read the judge brief, the README, ChatGPT's review, and the main scripts (pilot controller, weapon, enemy bot, Titan, mission director, arena, quality settings, HUD, choice panel). I launched the game through the Godot MCP, clicked Start Mission, looked at the first seconds of the mission, resolved one spare/eliminate choice, and dumped the live game state.

I did NOT get to test: wall-running, double jump, sliding feel, piloting the Titan, the eliminate path, a full mission completion, or performance on your EliteBook. The session ended before that. Everything about those areas below comes from reading the code, and I mark it as such. Treat "read, not tested" items as strong suspicions, not facts.

## Verdict

There is a real idea here and a surprisingly sane project structure for something made on a whim. But right now it is a feature checklist wearing a Titanfall coat, not a game. Nothing in the first ten seconds says "fast", nothing says "Titan", and the thing the game is about (the choice) has no consequence. It is a decent skeleton. Do not add content yet.

## Scores (1 to 5, 3 = acceptable prototype)

| Area | Score | One line |
|---|---|---|
| Game design | 2 | Pillars exist on paper, none are felt. Spare = eliminate in practice. |
| Code quality | 3 | Cleaner than expected, a handful of real bugs and one soft-lock. |
| Gameplay feel | 2 | Limited evidence, but the first moments are passive and unreadable. |
| Art and presentation | 2 | Dark, flat, default-grey UI. Models are fine, the world is not. |
| Performance / tech | 3 | Plausible plan for the iGPU, but unmeasured and settings half-wired. |

## What I saw running

1. It launches cleanly. ChatGPT's "QualitySettings not found" blocker did not reproduce for me: no errors, helper live in under 2 seconds. That was a stale global class cache. It is still a fragility worth fixing for good (see technical section), because a first-time visitor with a fresh clone could hit the same thing.
2. Mouse click on Start Mission worked fine. The README "mouse may not work" warning is not something I could reproduce.
3. The main menu is default Godot grey with a text title in the top-left. The menu root control reports size 0x0 and the content block is 440x271 inside a 1152x648 window, so it does not anchor or scale to the screen. Your splash has branding work, the menu has none. They do not feel like the same game.
4. Within roughly ten seconds of the mission starting, without me firing, a mission target was already downed and the choice prompt was up, and the pilot was already at 94/100 HP. I could not confirm who made the kill (my menu click may have fired a shot, and the Titan AI auto-fires at the nearest enemy), but either way the opening of your mission plays itself. The player's first interaction is a pause menu. That is backwards.
5. The mission screenshot is mostly a huge dark wall plane and floor, spawn is facing a surface, and a block of debug text covers the top-left. I cannot tell where to go or where the enemies are.
6. After I chose Spare, standing went to +10, the bot was removed from the arena, and that was it. Visually and mechanically that is identical to eliminating it. The prompt says "they may remember it" and "the district will notice", and nothing in the game does either.
7. Live state snapshot: two of the remaining bots (a Vulture Syndicate target and the Helix non-target) were standing about 0.8 m apart, basically stacked. One Rust Hounds bot had taken damage (52 HP) and sat near the spawn. Titan at full health, still in AI mode.
8. FPS read 60 on the machine used for this session. That is not your laptop, so it says nothing about the iGPU target.
9. One thing I could not explain: Input.mouse_mode read as visible (0) during play, while the pilot script sets it to captured on ready. That may be an artifact of the window not being focused under MCP control, so I am not calling it a bug. Check it on a normal run.

## Bugs and risks found by reading the code (not play-tested)

Roughly in order of how much they will hurt:

1. **Possible mission soft-lock.** `MissionDirector._on_target_downed` ignores any downed target while `_resolving` is true, but it never re-queues it. If two targets go down in the same frame (very possible with Titan splash-free hitscan plus the rifle), the second one is never counted and `targets_resolved` can never reach `targets_total`. Queue downed targets instead of dropping them.
2. **Slide boost is overwritten.** In `pilot_controller.gd`, when the slide starts you set `velocity = horizontal.normalized() * slide_speed`, but later in the same frame you write `velocity.x = horizontal.x` using the OLD horizontal vector. The 13 m/s burst is lost and the slide just ramps slowly from sprint speed. For a game whose pitch is movement, this is the first thing I would fix. Update `horizontal` when the slide starts.
3. **Pilot rifle likely keeps firing while you are in the Titan.** `PilotWeapon` runs in `_process` and only checks the fire action. `set_piloting` disables the pilot's physics processing but not the weapon. So firing the Titan cannon probably also fires the pilot rifle from the parked pilot position. Gate it on `not player.piloting`.
4. **The Titan is immortal as a companion.** Bots only ever target the player node. Titan in AI mode cannot be hit, so it is a free turret that solves your fights for you. That is why the mission plays itself. It also means "risk" in piloting does not exist outside the player-redirect path.
5. **Enemy shots always hit and are invisible.** `_shoot` is a hitscan with no spread, no tracer, no sound, no wind-up, and it only needs line of sight. You will be taking damage from things you cannot read. Same problem for Titan fire: there is no visual at all for its shots.
6. **Bots walk straight at the player, forever, with no stopping distance and no navigation.** They will press against walls and the player. Stacked bots are the visible symptom.
7. **Pilot death is a teleport to the origin with full health.** No failure, no feedback, no stakes.
8. **Choice panel and mouse.** The pilot captures the mouse, and the panel never releases it. The buttons are only reachable with the 1 and 2 keys. Fine for now, but the on-screen buttons imply otherwise.
9. **HUD stats freeze while piloting** because speed and state only update from the pilot's physics signal, which is disabled in the Titan.
10. **Dead settings.** `QualitySettings` exposes shadows, shadow atlas size, dynamic light cap and particles, but `apply_to` only sets FSR and render scale. Four of the five knobs do nothing. Either wire them or delete them so the file stops lying.
11. **Small stuff:** a new material is allocated for every tracer shot; instant reload with no animation or time; no coyote time or jump buffering; `PilotWeapon` hard-depends on `../Camera3D`; some scripts use tabs and others (weapon, Titan) use spaces, so a beginner will hit indentation errors when copying between them.

## What is good (keep it)

- Script separation is sensible. Pilot, weapon, bot, Titan, mission director, panel, HUD each own one job, and signals connect them. For a beginner-friendly codebase that is genuinely good.
- Data-driven factions, loadouts and the choice as Resources. This is the right call and will scale.
- Spawning the HUD, choice and mission through signals instead of node-path soup in the arena script.
- The low-poly direction and the GLB pipeline are right for the UHD 620. The source files in the repo are good practice.
- The idea of a pilot who can walk away from a durable Titan, plus a moral choice at the end of a fight, is a distinct pitch.

## What to change, in order

1. **Make the first 30 seconds playable.** Spawn the player with a clear view of the first enemies, and stop the Titan from clearing the encounter on its own. Make it follow and support, not win. Let the player cause the first downed target.
2. **Fix the three code issues that wreck the pitch:** slide boost, mission soft-lock, pilot weapon firing inside the Titan.
3. **Give Spare vs Eliminate one visible consequence.** Cheapest option: a spared target comes back later as a short radio line or an ally bot in the next fight, an eliminated one drops ammo or triggers a reinforcement wave. One consequence is enough. Right now the core theme of the game is a number.
4. **Make factions play differently.** One behavior each: one flanks, one holds range, one rushes. Right now `behavior_tag` is a label and they are re-statted bots with a coloured box on their heads (the faction band is a flat box above the model).
5. **Light and dress one lane.** One lit route with a wall-run, a slide under cover, a platform jump, and a clear landmark for the objective. Right now the arena is a ground plane, three boxes and two slabs. That cannot teach movement.
6. **Split the HUD.** Player HUD: crosshair, health, ammo, Titan state, objective. Debug HUD behind a key. Add hit markers and a damage direction indicator.
7. **Add the minimum feedback pass:** gun sound, hit sound, enemy hit flash, Titan tracer, bot telegraph before shooting, a real death and restart.
8. **Anchor the menu** (full rect root, scale with the window), and give it the same palette as the splash so it feels like one game.
9. **Measure on the laptop.** One repeatable test: 60 seconds of combat, log FPS, draw calls and render scale. Only then decide whether the iGPU plan holds.
10. **Fix the class-cache fragility** (the thing that bit ChatGPT). Commit `.godot/global_script_class_cache.cfg` guidance in the README or remove `class_name` from scripts that do not need it and use `preload`. Document "open the project, wait for the first import, then run".

## Answers to the judge questions

1. **Strongest idea:** the unaligned pilot with a Titan you can leave behind, tied to a choice after every fight.
2. **Biggest risk:** the movement and choice pillars are in the README but not in the experience, and the Titan removes the challenge that would make either matter.
3. **Cut or simplify first:** the loadout multiplier plumbing and the extra quality settings. Fix the Titan being invincible and auto-winning.
4. **Preserve exactly:** the Resource-driven data layout and the signal-based HUD wiring.
5. **If I were you, next:** one 2 to 3 minute slice. One lit traversal lane, one fight where the Titan helps but does not win, one choice with one visible payoff.

## Honest bottom line

For something made on a whim, the architecture is better than most first attempts and the concept is worth keeping. As a game, it is not there yet: I could not find the speed, the Titan, or the choice in the first minute. Fix the slide, fix the soft-lock, take the Titan's win button away, and make one lane good. Then it earns the Titanfall comparison. Until then it is a nicely organised prototype.

Next time I would like to test the movement chain, piloting and the eliminate path properly. Those are the parts I could not judge.
