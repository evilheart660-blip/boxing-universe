# 16_OPTIMIZATION — Optimization

**Responsibility.** FPS, memory, draw calls, textures, meshes, shaders, mobile profiling.

## 1. Input Contract
- Profiling captures from 15, device targets

## 2. Output Contract
- Optimized assets and settings, before/after profiles, budget compliance report

## 3. Dependencies
- 13, 15

## 4. Quality Gate
- [ ] Target FPS and memory ceiling met on device profile; no visual regression beyond agreed tolerance

## 5. Integration Contract
- Publishes the optimization report consumed by 17

## 6. Revision System
- Each optimization is its own commit with before/after numbers; revert if it regresses quality

---
Owned files live in this directory. Nothing outside this directory may be edited
by this phase; cross-phase changes go through `14_INTEGRATION_ENGINE`.
