# Graph Report - bu  (2026-12-26)

## Corpus Check
- 53 files · ~23,833 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 3 file(s) not represented in the graph (top: (none) 2, .godot 1)

## Summary
- 469 nodes · 776 edges · 38 communities (36 shown, 2 thin omitted)
- Extraction: 100% EXTRACTED · 0% INFERRED · 0% AMBIGUOUS
- Token cost: 0 input · 0 output

## Community Hubs (Navigation)
- build_boxer.py
- BxFighter
- BxBoxerVisual
- main
- BxFight
- BxHud
- BxArena
- BxAudio
- test_runner
- BxAnimationDirector
- Phase sequence (visual/AAA first, gameplay integrated per phase)
- 02_ASSET_PRODUCTION — Asset Production
- AGENT_STATE — read this FIRST every work cycle
- 00_MASTER_CONTROL — Master Control
- 01_GAME_ARCHITECTURE — Game Architecture & Technical Foundation
- 03_WORLD_PRODUCTION — World & Arena Production
- 04_CHARACTER_PRODUCTION — Character Production
- 05_ANIMATION_STUDIO — Animation Studio
- 06_PHYSICS_AND_MOVEMENT — Physics & Movement
- 07_COMBAT_ENGINE — Combat Engine
- 08_AI_DEPARTMENT — AI Department
- 09_GAMEPLAY_SYSTEMS — Gameplay Systems
- 10_UI_UX_STUDIO — UI/UX Studio
- 11_AUDIO_STUDIO — Audio Studio
- 12_CAMERA_AND_CINEMATICS — Camera & Cinematics
- 13_RENDERING_AND_VFX — Rendering & VFX
- 14_INTEGRATION_ENGINE — Integration Engine
- 15_QUALITY_ASSURANCE — Quality Assurance
- 16_OPTIMIZATION — Optimization
- 17_BUILD_AND_RELEASE — Build & Release
- 18_DOCUMENTATION_AND_MEMORY — Documentation & Memory
- Game Development Agent Workflow
- AAA Boxing Universe — PROJECT STATUS
- probe_tracks
- Phase Manifest — Boxing Universe
- BxPunchData
- AAA Boxing Universe — DEVELOPMENT LOG

## God Nodes (most connected - your core abstractions)
1. `BxFighter` - 48 edges
2. `BxFight` - 39 edges
3. `BxFight._build()` - 38 edges
4. `BxBoxerVisual` - 35 edges
5. `BxFighter.State (enum)` - 28 edges
6. `BxHud` - 28 edges
7. `test_runner.test_fight()` - 25 edges
8. `BxArena` - 22 edges
9. `BxAudio` - 17 edges
10. `main` - 15 edges

## Surprising Connections (you probably didn't know these)
- `test_runner.test_fight()` --calls--> `BxAnimationDirector.get_current_state()`  [EXTRACTED]
  15_QUALITY_ASSURANCE/functional_testing/test_runner.gd → 05_ANIMATION_STUDIO/animation_director/boxer_anim_director.gd
- `test_runner.test_fight()` --calls--> `BxAnimationDirector.get_clip_names()`  [EXTRACTED]
  15_QUALITY_ASSURANCE/functional_testing/test_runner.gd → 05_ANIMATION_STUDIO/animation_director/boxer_anim_director.gd
- `BxFight._update_player_movement()` --calls--> `BxHud.get_move_input()`  [EXTRACTED]
  07_COMBAT_ENGINE/combat_director/fight.gd → 10_UI_UX_STUDIO/hud_maker/fight_hud.gd
- `main` --references--> `BxFight`  [EXTRACTED]
  00_MASTER_CONTROL/master_orchestrator/main.gd → 07_COMBAT_ENGINE/combat_director/fight.gd
- `main._start_fight()` --references--> `BxFight`  [EXTRACTED]
  00_MASTER_CONTROL/master_orchestrator/main.gd → 07_COMBAT_ENGINE/combat_director/fight.gd

## Import Cycles
- None detected.

## Communities (38 total, 2 thin omitted)

### Community 0 - "build_boxer.py"
Cohesion: 0.06
Nodes (8): capsule(), ellipsoid(), capsule(), ell(), author(), clear_pose(), main(), main()

### Community 1 - "BxFighter"
Cohesion: 0.14
Nodes (36): BxAI, BxFighter, BxFighter.State (enum), test_runner.test_fight(), BxAI._physics_process(), BxAI._profile(), BxAI._throw_from_range(), BxFight._update_player_movement() (+28 more)

### Community 2 - "BxBoxerVisual"
Cohesion: 0.10
Nodes (30): probe_anim, probe_retarget2, probe_retarget, BxBoxerVisual, probe_anim._initialize(), probe_retarget2._initialize(), probe_retarget._initialize(), BxBoxerVisual._apply_materials() (+22 more)

### Community 3 - "main"
Cohesion: 0.13
Nodes (22): main, diag_dodge, render_shots, BxRoster, main._build_ui(), main._clear_menu(), main._load_save(), main._mk_btn() (+14 more)

### Community 4 - "BxFight"
Cohesion: 0.15
Nodes (28): BxFight, BxAudio.on_knockdown(), BxBoxerVisual.set_expression(), BxFight._animate_visuals(), BxFight._apply_look(), BxFight._apply_profile(), BxFight._build(), BxFight._build_pause_menu() (+20 more)

### Community 5 - "BxHud"
Cohesion: 0.15
Nodes (23): BxHud, BxHud._bar(), BxHud._build_joystick(), BxHud._build_misc(), BxHud._build_punches(), BxHud._build_top(), BxHud._dots(), BxHud._lbl() (+15 more)

### Community 6 - "BxArena"
Cohesion: 0.25
Nodes (18): BxArena, BxArena._add_tube(), BxArena._box(), BxArena._build_backdrop(), BxArena._build_corner_posts(), BxArena._build_crowd(), BxArena._build_floor(), BxArena._build_lighting() (+10 more)

### Community 7 - "BxAudio"
Cohesion: 0.21
Nodes (12): BxAudio, BxAudio._ensure_buses(), BxAudio._make_crowd(), BxAudio._make_music(), BxAudio._make_tone(), BxAudio._ready(), BxAudio._set_bus(), BxAudio.apply_volumes() (+4 more)

### Community 8 - "test_runner"
Cohesion: 0.29
Nodes (10): test_runner, BxPunches, test_runner._initialize(), test_runner._test_library(), test_runner._test_punch_library(), test_runner._test_roster(), test_runner.check(), BxFight._on_punch_landed() (+2 more)

### Community 9 - "BxAnimationDirector"
Cohesion: 0.24
Nodes (11): BxAnimationDirector, BxAnimationDirector._build(), BxAnimationDirector._build_transitions(), BxAnimationDirector._create_clips(), BxAnimationDirector._source_path(), BxAnimationDirector._travel_if_different(), BxAnimationDirector.get_clip_names(), BxAnimationDirector.get_current_state() (+3 more)

### Community 10 - "Phase sequence (visual/AAA first, gameplay integrated per phase)"
Cohesion: 0.18
Nodes (10): BUILD PLAN — Boxing Universe (autonomous, phase-wise), Non-negotiables, Phase sequence (visual/AAA first, gameplay integrated per phase), V0 — Asset pipeline (MPFB2 + mocap)      [IN PROGRESS], V1 — Character variants, V2 — Mocap animation (CMU BVH), V3 — Arena + lighting realism, V4 — Camera + HUD (sketch-driven) (+2 more)

### Community 11 - "02_ASSET_PRODUCTION — Asset Production"
Cohesion: 0.20
Nodes (9): 02_ASSET_PRODUCTION — Asset Production, 1. Input Contract, 2. Output Contract, 3. Dependencies, 4. Quality Gate, 5. Integration Contract, 6. Revision System, Active Scripts (+1 more)

### Community 12 - "AGENT_STATE — read this FIRST every work cycle"
Cohesion: 0.25
Nodes (7): AGENT_STATE — read this FIRST every work cycle, Current focus, Done (2026-12-26 cycle), Hard rules (do not relearn these the hard way), Log discipline (keeps context small), Next actions, in order, Verified baseline (update with real numbers only)

### Community 13 - "00_MASTER_CONTROL — Master Control"
Cohesion: 0.25
Nodes (7): 00_MASTER_CONTROL — Master Control, 1. Input Contract, 2. Output Contract, 3. Dependencies, 4. Quality Gate, 5. Integration Contract, 6. Revision System

### Community 14 - "01_GAME_ARCHITECTURE — Game Architecture & Technical Foundation"
Cohesion: 0.25
Nodes (7): 01_GAME_ARCHITECTURE — Game Architecture & Technical Foundation, 1. Input Contract, 2. Output Contract, 3. Dependencies, 4. Quality Gate, 5. Integration Contract, 6. Revision System

### Community 15 - "03_WORLD_PRODUCTION — World & Arena Production"
Cohesion: 0.25
Nodes (7): 03_WORLD_PRODUCTION — World & Arena Production, 1. Input Contract, 2. Output Contract, 3. Dependencies, 4. Quality Gate, 5. Integration Contract, 6. Revision System

### Community 16 - "04_CHARACTER_PRODUCTION — Character Production"
Cohesion: 0.25
Nodes (7): 04_CHARACTER_PRODUCTION — Character Production, 1. Input Contract, 2. Output Contract, 3. Dependencies, 4. Quality Gate, 5. Integration Contract, 6. Revision System

### Community 17 - "05_ANIMATION_STUDIO — Animation Studio"
Cohesion: 0.25
Nodes (7): 05_ANIMATION_STUDIO — Animation Studio, 1. Input Contract, 2. Output Contract, 3. Dependencies, 4. Quality Gate, 5. Integration Contract, 6. Revision System

### Community 18 - "06_PHYSICS_AND_MOVEMENT — Physics & Movement"
Cohesion: 0.25
Nodes (7): 06_PHYSICS_AND_MOVEMENT — Physics & Movement, 1. Input Contract, 2. Output Contract, 3. Dependencies, 4. Quality Gate, 5. Integration Contract, 6. Revision System

### Community 19 - "07_COMBAT_ENGINE — Combat Engine"
Cohesion: 0.25
Nodes (7): 07_COMBAT_ENGINE — Combat Engine, 1. Input Contract, 2. Output Contract, 3. Dependencies, 4. Quality Gate, 5. Integration Contract, 6. Revision System

### Community 20 - "08_AI_DEPARTMENT — AI Department"
Cohesion: 0.25
Nodes (7): 08_AI_DEPARTMENT — AI Department, 1. Input Contract, 2. Output Contract, 3. Dependencies, 4. Quality Gate, 5. Integration Contract, 6. Revision System

### Community 21 - "09_GAMEPLAY_SYSTEMS — Gameplay Systems"
Cohesion: 0.25
Nodes (7): 09_GAMEPLAY_SYSTEMS — Gameplay Systems, 1. Input Contract, 2. Output Contract, 3. Dependencies, 4. Quality Gate, 5. Integration Contract, 6. Revision System

### Community 22 - "10_UI_UX_STUDIO — UI/UX Studio"
Cohesion: 0.25
Nodes (7): 10_UI_UX_STUDIO — UI/UX Studio, 1. Input Contract, 2. Output Contract, 3. Dependencies, 4. Quality Gate, 5. Integration Contract, 6. Revision System

### Community 23 - "11_AUDIO_STUDIO — Audio Studio"
Cohesion: 0.25
Nodes (7): 11_AUDIO_STUDIO — Audio Studio, 1. Input Contract, 2. Output Contract, 3. Dependencies, 4. Quality Gate, 5. Integration Contract, 6. Revision System

### Community 24 - "12_CAMERA_AND_CINEMATICS — Camera & Cinematics"
Cohesion: 0.25
Nodes (7): 12_CAMERA_AND_CINEMATICS — Camera & Cinematics, 1. Input Contract, 2. Output Contract, 3. Dependencies, 4. Quality Gate, 5. Integration Contract, 6. Revision System

### Community 25 - "13_RENDERING_AND_VFX — Rendering & VFX"
Cohesion: 0.25
Nodes (7): 13_RENDERING_AND_VFX — Rendering & VFX, 1. Input Contract, 2. Output Contract, 3. Dependencies, 4. Quality Gate, 5. Integration Contract, 6. Revision System

### Community 26 - "14_INTEGRATION_ENGINE — Integration Engine"
Cohesion: 0.25
Nodes (7): 14_INTEGRATION_ENGINE — Integration Engine, 1. Input Contract, 2. Output Contract, 3. Dependencies, 4. Quality Gate, 5. Integration Contract, 6. Revision System

### Community 27 - "15_QUALITY_ASSURANCE — Quality Assurance"
Cohesion: 0.25
Nodes (7): 15_QUALITY_ASSURANCE — Quality Assurance, 1. Input Contract, 2. Output Contract, 3. Dependencies, 4. Quality Gate, 5. Integration Contract, 6. Revision System

### Community 28 - "16_OPTIMIZATION — Optimization"
Cohesion: 0.25
Nodes (7): 16_OPTIMIZATION — Optimization, 1. Input Contract, 2. Output Contract, 3. Dependencies, 4. Quality Gate, 5. Integration Contract, 6. Revision System

### Community 29 - "17_BUILD_AND_RELEASE — Build & Release"
Cohesion: 0.25
Nodes (7): 17_BUILD_AND_RELEASE — Build & Release, 1. Input Contract, 2. Output Contract, 3. Dependencies, 4. Quality Gate, 5. Integration Contract, 6. Revision System

### Community 30 - "18_DOCUMENTATION_AND_MEMORY — Documentation & Memory"
Cohesion: 0.25
Nodes (7): 18_DOCUMENTATION_AND_MEMORY — Documentation & Memory, 1. Input Contract, 2. Output Contract, 3. Dependencies, 4. Quality Gate, 5. Integration Contract, 6. Revision System

### Community 31 - "Game Development Agent Workflow"
Cohesion: 0.33
Nodes (5): Game Development Agent Workflow, Phase 1: Project Analysis, Phase 2: Technical Architecture, Phase 3: Implementation, Phase 4-9: Iterative Debug Cycle

### Community 32 - "AAA Boxing Universe — PROJECT STATUS"
Cohesion: 0.33
Nodes (5): AAA Boxing Universe — PROJECT STATUS, Architecture: 19-phase modular pipeline, How to run, Phase status, Recent fixes

### Community 33 - "probe_tracks"
Cohesion: 0.60
Nodes (4): probe_tracks, probe_tracks._find_ap(), probe_tracks._find_skel(), probe_tracks._initialize()

### Community 34 - "Phase Manifest — Boxing Universe"
Cohesion: 0.50
Nodes (3): Phase Manifest — Boxing Universe, Pipeline, Status board

### Community 35 - "BxPunchData"
Cohesion: 0.50
Nodes (3): BxPunchData, BxPunchData.Hand (enum), BxPunchData.Target (enum)

## Knowledge Gaps
- **2 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `BxFight` connect `BxFight` to `BxFighter`, `BxBoxerVisual`, `main`, `BxHud`, `BxArena`, `BxAudio`, `test_runner`, `BxAnimationDirector`?**
  _High betweenness centrality (0.083) - this node is a cross-community bridge._
- **Should `build_boxer.py` be split into smaller, more focused modules?**
  _Cohesion score 0.05920444033302498 - nodes in this community are weakly interconnected._
- **Why does `BxFight._build()` connect `BxFight` to `BxFighter`, `BxBoxerVisual`, `main`, `BxHud`, `BxArena`, `BxAudio`, `test_runner`, `BxAnimationDirector`?**
  _High betweenness centrality (0.070) - this node is a cross-community bridge._
- **Should `BxFighter` be split into smaller, more focused modules?**
  _Cohesion score 0.14487179487179488 - nodes in this community are weakly interconnected._
- **Why does `BxBoxerVisual` connect `BxBoxerVisual` to `BxFight`?**
  _High betweenness centrality (0.053) - this node is a cross-community bridge._
- **Should `BxBoxerVisual` be split into smaller, more focused modules?**
  _Cohesion score 0.09815078236130868 - nodes in this community are weakly interconnected._
- **Should `main` be split into smaller, more focused modules?**
  _Cohesion score 0.12561576354679804 - nodes in this community are weakly interconnected._