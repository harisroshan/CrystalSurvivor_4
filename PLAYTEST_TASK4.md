# Task 4 — Game Feel, Accessibility, and Playtest

## Implemented in this revised build
- Short sound feedback for defeated enemies and player damage.
- Brief damage flash; the reduced-motion option disables this flash.
- Keyboard movement (WASD and arrow keys), Space to shoot, and mouse aiming.
- Keyboard-focusable UI buttons and toggles. Use Tab/Shift+Tab to move focus and Enter/Space to activate a focused control.
- Pause/resume, restart, sound mute, and reduced-motion settings.
- On-screen directional and shoot buttons for touch devices. On touch devices the player automatically aims at the nearest enemy.
- Health, score, timer, and control instructions remain visible during play.

## Three-person playtest — fill in after real tests
Do not submit invented results. Ask at least three people to play the same build and answer the same questions below.

### Questions to ask each tester
1. Was it clear how to move, aim, and shoot? (1–5, where 5 is very clear)
2. Could you see the health, score, and timer while playing? (Yes/No)
3. Did the damage and enemy-defeat feedback help you understand what happened? (1–5)
4. Could you find and use pause, mute, and reduced-motion settings? (Yes/No)
5. Did any control feel difficult or uncomfortable? What happened?
6. What one change would make the game more enjoyable or accessible?

### Tester notes
| Tester | Device / input | Clarity (1–5) | HUD visible? | Settings usable? | Issue / suggestion |
|---|---|---:|---|---|---|
| 1 | | | | | |
| 2 | | | | | |
| 3 | | | | | |

## Before-and-after evidence to capture
- Before: capture the original build's gameplay and its available controls/settings.
- After: capture the revised build showing the HUD, touch controls, pause/settings, and game-over/restart state.
- Keep the three completed tester responses and screenshots in this same repository folder (for example `evidence/`).
- Record any change made after the playtest in the table below.

| Feedback observed | Change made in revised build | Evidence file |
|---|---|---|
| Fill after testing | | |

## Submission checklist
- [ ] Run the project in Godot and verify no runtime errors.
- [ ] Test keyboard controls and keyboard focus using Tab, Shift+Tab, and Enter.
- [ ] Test mute and reduced-motion settings.
- [ ] Test touch controls on an actual touchscreen device.
- [ ] Complete the same questionnaire with at least three people.
- [ ] Add genuine before-and-after screenshots and completed playtest notes.
- [ ] Commit the revised project and evidence to the public/view-only repository link.
