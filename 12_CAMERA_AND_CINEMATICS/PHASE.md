# 12_CAMERA_AND_CINEMATICS — Camera & Cinematics

**Responsibility.** Gameplay camera, impact push-in, replays, slow motion, entrances, victory.

## 1. Input Contract
- Framing rules, impact intensity values from 07, arena bounds

## 2. Output Contract
- Camera rig with modes (gameplay/close/cinematic), shake curves, slow-mo controller, replay buffer

## 3. Dependencies
- 03, 07, 13

## 4. Quality Gate
- [ ] Camera never clips through ropes or canvas; mode transitions are frame-stable; no null tree timer crash

## 5. Integration Contract
- Exposes set_mode(name) and on_impact(strength) consumed by the fight loop

## 6. Revision System
- Camera changes are visual-only and must not alter combat timing or physics

---
Owned files live in this directory. Nothing outside this directory may be edited
by this phase; cross-phase changes go through `14_INTEGRATION_ENGINE`.
