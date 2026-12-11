# Crystal Survivor — Task 4 revised Godot project

A top-down survival shooter for Godot 4.2+. Move around the arena, avoid chasing slimes, and shoot them to increase your crystal score.

## Run in Godot
1. Extract this ZIP.
2. Open Godot 4.2 or newer.
3. In Project Manager choose **Import** and select `project.godot` from this folder.
4. Open the project and press **F6** or **F5**.

## Controls
### Keyboard / desktop
- Move: **WASD** or **Arrow keys**
- Aim: **Mouse**
- Shoot: **Space** or hold **left mouse button**
- UI navigation: **Tab / Shift+Tab**, then **Enter** or **Space**
- Pause/resume: click or focus the **PAUSE** button

### Touchscreen
- Use the on-screen arrow pad to move.
- Hold **SHOOT** to fire. On touch devices the player automatically aims at the nearest enemy.

## Accessibility and game-feel options
- **Mute sound** disables synthesized sound feedback.
- **Reduce motion** disables the brief damage flash.
- UI controls can be reached by keyboard focus and activated with Enter/Space.
- Health, score, timer, and control instructions are displayed during gameplay.
- Damage and enemy defeat have short audio/visual feedback.

## Task 4 playtest evidence
See [`PLAYTEST_TASK4.md`](PLAYTEST_TASK4.md) for the consistent six-question playtest script, three-tester results table, and before/after evidence checklist. Complete it with real testers; no playtest results are fabricated or pre-filled.

## Project structure
- `scenes/main.tscn` — main scene
- `scripts/game.gd` — game loop, HUD, settings, touch controls, audio feedback, pause/restart
- `scripts/player.gd` — movement, aiming, shooting, health
- `scripts/enemy.gd` — chasing enemies and contact damage
- `scripts/bullet.gd` — projectile movement and hit detection
- `assets/` — game sprites
