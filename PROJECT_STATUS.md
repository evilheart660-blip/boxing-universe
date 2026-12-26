# AAA Boxing Universe — PROJECT STATUS

Engine: Godot 4.4.1 (verified `4.4.1.stable.official.49a5bc7b6` in the sandbox)
Repository: https://github.com/evilheart660-blip/boxing-universe
Target: Android APK (landscape), mobile renderer with Compatibility fallback

## Architecture: 19-phase modular pipeline

Master Control (00) orchestrates 18 production/QA phases. Every phase owns its
directory and a PHASE.md contract: Input, Output, Dependencies, Quality Gate,
Integration Contract, Revision System. Cross-phase edits go through phase 14.
Full registry: `00_MASTER_CONTROL/PHASE_MANIFEST.md`.

## Phase status

| Phase | Dir | Status | Key evidence |
|---|---|---|---|
| 00 Master control | `00_MASTER_CONTROL/` | Active | PHASE_MANIFEST.md, main.gd (menu + save) |
| 01 Game architecture | `01_GAME_ARCHITECTURE/` | Done | project.godot (Jolt, mobile, 60 tick), scene map |
| 02 Asset production | `02_ASSET_PRODUCTION/` | In progress | license whitelist: MIT/CC0/CC-BY only |
| 03 World production | `03_WORLD_PRODUCTION/` | Done (7 styles) | arena_maker/arena_builder.gd |
| 04 Character production | `04_CHARACTER_PRODUCTION/` | Done (procedural) | fighter_maker/boxer_visual.gd |
| 05 Animation studio | `05_ANIMATION_STUDIO/` | Done | animation_director/boxer_anim_director.gd (AnimationTree, 10 clips) |
| 06 Physics & movement | `06_PHYSICS_AND_MOVEMENT/` | Done (Jolt) | project.godot physics block |
| 07 Combat engine | `07_COMBAT_ENGINE/` | Done (core) | fighter.gd, punch_library.gd, fight.gd |
| 08 AI department | `08_AI_DEPARTMENT/` | Done (4 diff, 7 archetypes) | opponent_ai/boxer_ai.gd |
| 09 Gameplay systems | `09_GAMEPLAY_SYSTEMS/` | Roster done | customization_system/roster.gd (56 fighters) |
| 10 UI/UX studio | `10_UI_UX_STUDIO/` | Done (HUD) | hud_maker/fight_hud.gd |
| 11 Audio studio | `11_AUDIO_STUDIO/` | Done (procedural) | audio_director/audio_director.gd |
| 12 Camera & cinematics | `12_CAMERA_AND_CINEMATICS/` | Partial (impact cam) | in fight.gd |
| 13 Rendering & VFX | `13_RENDERING_AND_VFX/` | Config done | mobile renderer, MSAA |
| 14 Integration engine | `14_INTEGRATION_ENGINE/` | Active | tagged green builds |
| 15 Quality assurance | `15_QUALITY_ASSURANCE/` | Active | functional_testing/test_runner.gd (42 pass / 0 fail) |
| 16 Optimization | `16_OPTIMIZATION/` | Baseline profiled | profiling/profiler.gd — 54 tests pass; llvmpipe baseline draw_calls=314 (budget 120), prims=151805, nodes=160, video_mem=50.6MB |
| 17 Build & release | `17_BUILD_AND_RELEASE/` | Not started | — |
| 18 Documentation | `18_DOCUMENTATION_AND_MEMORY/` | Active | this file, phase reports |

## Recent fixes

- AnimationTree travel bug (2026-12-24): one-shot->idle transitions used
  SWITCH_MODE_IMMEDIATE, so the AUTO transition fired in the same advance()
  as travel() and punched states bounced back to idle. Now SWITCH_MODE_AT_END
  (commit on master). 42/42 tests pass.

- Dodge never triggered: `set_dodge()` set the cooldown before the idle loop
  could start the dodge, so the gate always failed. Now `set_dodge()` starts
  the dodge immediately (commit b85c376).
- Impact camera: null-tree guard on `create_timer` inside punch callbacks.
- Phase 16: baseline profiler (`16_OPTIMIZATION/profiling/profiler.gd`) samples engine
  Performance monitors after 40-frame warmup under xvfb+opengl3 (2026-12-26, run 51989435010).
  Baseline: fps=2.4 (llvmpipe software rasteriser, not a device number), draw_calls=314
  (budget 120 -> main gap: per-mesh materials in arena builder), primitives=151805,
  nodes=160, static_mem=69.5MB, video_mem=50.6MB.
- Arena/HUD/visual build made explicit and idempotent for headless tests (ceab0f2).
- 19-phase modular restructure (00-18) with per-phase PHASE.md contracts (commit 3333ea8).

## How to run

- Headless tests: `godot --headless --path . -s res://15_QUALITY_ASSURANCE/functional_testing/test_runner.gd`
- Main scene: `godot --headless --path . --quit-after 60`
