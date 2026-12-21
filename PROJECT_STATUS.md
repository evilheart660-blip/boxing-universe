# AAA Boxing Universe — PROJECT STATUS

Engine: Godot 4.4.1 (verified `4.4.1.stable.official.49a5bc7b6` in the sandbox)
Repository: https://github.com/evilheart660-blip/boxing-universe
Target: Android APK (landscape), mobile renderer with Compatibility fallback

## Current milestone: Phase 1-2 foundation (playable boxing core)

| System | Status | Evidence |
|---|---|---|
| Godot project + main menu | Done | `scenes/main.tscn`, `scripts/main.gd` |
| Ring/arena (7 styles) | Done | `scripts/arenas/arena_builder.gd` |
| Fighter controller (move, guard, dodge, punch state machine) | Done | `scripts/combat/fighter.gd` |
| Punch data system (8 distinct punches) | Done | `scripts/combat/punch_library.gd` |
| Procedural 3D boxer visuals | Done | `scripts/combat/boxer_visual.gd` |
| Opponent AI (4 difficulties, 7 archetypes) | Done | `scripts/ai/boxer_ai.gd` |
| HUD (touch joystick + punch/guard/dodge buttons) | Done | `scripts/ui/fight_hud.gd` |
| Fight loop (rounds, timer, knockdowns, result) | Done | `scripts/gameplay/fight.gd` |
| Roster (56 fictional fighters) | Done | `scripts/data/roster.gd` |
| Save system (safe write + backup) | Done | `scripts/main.gd` |
| Headless tests | In progress | `tests/test_runner.gd` |
| Android APK export | Not started | — |
| Career / training / equipment / localization / online | Not started | — |

## How to run
- Headless tests: `godot --headless --path . -s res://tests/test_runner.gd`
- Main scene: `godot --headless --path . --quit-after 60`
