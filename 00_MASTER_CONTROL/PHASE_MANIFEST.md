# Phase Manifest — Boxing Universe

Master orchestrator registry. Every phase declares six contracts: Input, Output,
Dependencies, Quality Gate, Integration Contract, Revision System.

Rule: no phase may edit another phase's owned files. Cross-phase needs go through
the Integration Engine (14).

## Pipeline

```
00 Master Control
 └─ 01 Architecture
     ├─ 02 Assets ── 03 World ── 13 Rendering
     ├─ 04 Characters ── 05 Animation
     ├─ 06 Physics ── 07 Combat ── 08 AI
     ├─ 09 Gameplay ── 10 UI
     └─ 11 Audio ── 12 Camera
                 └─ 14 Integration ── 15 QA ── 16 Optimization ── 17 Release
                                                                    └─ 18 Docs
```

## Status board

| Phase | Owner dir | Status |
|---|---|---|
| 00_MASTER_CONTROL | `00_MASTER_CONTROL/` | scaffolded |
| 01_GAME_ARCHITECTURE | `01_GAME_ARCHITECTURE/` | scaffolded |
| 02_ASSET_PRODUCTION | `02_ASSET_PRODUCTION/` | scaffolded |
| 03_WORLD_PRODUCTION | `03_WORLD_PRODUCTION/` | scaffolded |
| 04_CHARACTER_PRODUCTION | `04_CHARACTER_PRODUCTION/` | scaffolded |
| 05_ANIMATION_STUDIO | `05_ANIMATION_STUDIO/` | scaffolded |
| 06_PHYSICS_AND_MOVEMENT | `06_PHYSICS_AND_MOVEMENT/` | scaffolded |
| 07_COMBAT_ENGINE | `07_COMBAT_ENGINE/` | scaffolded |
| 08_AI_DEPARTMENT | `08_AI_DEPARTMENT/` | scaffolded |
| 09_GAMEPLAY_SYSTEMS | `09_GAMEPLAY_SYSTEMS/` | scaffolded |
| 10_UI_UX_STUDIO | `10_UI_UX_STUDIO/` | scaffolded |
| 11_AUDIO_STUDIO | `11_AUDIO_STUDIO/` | scaffolded |
| 12_CAMERA_AND_CINEMATICS | `12_CAMERA_AND_CINEMATICS/` | scaffolded |
| 13_RENDERING_AND_VFX | `13_RENDERING_AND_VFX/` | scaffolded |
| 14_INTEGRATION_ENGINE | `14_INTEGRATION_ENGINE/` | scaffolded |
| 15_QUALITY_ASSURANCE | `15_QUALITY_ASSURANCE/` | scaffolded |
| 16_OPTIMIZATION | `16_OPTIMIZATION/` | scaffolded |
| 17_BUILD_AND_RELEASE | `17_BUILD_AND_RELEASE/` | scaffolded |
| 18_DOCUMENTATION_AND_MEMORY | `18_DOCUMENTATION_AND_MEMORY/` | scaffolded |
