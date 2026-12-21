# AAA Boxing Universe — DEVELOPMENT LOG

## 2026-12-21
- Created Godot 4.4.1 project `boxing-universe` (Mobile renderer, Jolt Physics, 1280x720 landscape, touch-from-mouse).
- Combat core: `BxFighter` state machine (IDLE/ATTACK/DODGE/HURT/DOWN/GETUP), stamina, guard (high/body), dodge, hit detection by reach, knockdowns.
- Punch library: 8 punches with distinct startup/active/recovery/reach/arc/stamina/damage/knockback/counter-vulnerability.
- Procedural boxer visuals (torso, head, face, gloves, shorts, shoes, legs) with stance/punch/guard animation.
- Arena builder: 7 styles (championship, stadium, club, underground, gym, outdoor, tournament), ring, ropes, posts, truss lights, crowd, WorldEnvironment.
- AI: per-difficulty reaction/aggression/defense/accuracy/combo/stamina care; per-archetype range/combo/power/defense.
- HUD: health/stamina bars, round/timer, knockdown dots, virtual joystick, touch punch buttons, guard, dodge, pause menu.
- Main menu: Quick Fight, Career, Tournament, Training, Settings, Exit + save/load with backup.
- Tests: `tests/test_runner.gd` (headless).
- Sandbox run 50795158324: parse errors fixed (String.to_lower, typed inference, shadowed `floor`, back button).
- Sandbox run 50798558664: 11 pass / 2 fail -> root causes found: roster duplicate names (30 unique of 56), `TouchScreenButton.button_down` -> `pressed/released`, AI `d["range"]` missing key.
- Fixed all three; re-running tests.
