# 03_WORLD_PRODUCTION — World & Arena Production

**Responsibility.** Builds arenas, environment, lighting and atmosphere. Owns arena_builder.

## 1. Input Contract
- Arena style list, crowd density target, lighting mood per tier

## 2. Output Contract
- Arena scenes/scripts (7 styles), lights, sky/environment resources, crowd placement

## 3. Dependencies
- 01, 02, 13

## 4. Quality Gate
- [ ] Arena builds headless without warnings; FPS target met with crowd enabled; no z-fighting on canvas

## 5. Integration Contract
- Exposes build_arena(style: String) -> Node3D; returns a node the fight loop parents under itself

## 6. Revision System
- Style variants are data-driven; adding a style must not touch combat code

---
Owned files live in this directory. Nothing outside this directory may be edited
by this phase; cross-phase changes go through `14_INTEGRATION_ENGINE`.
