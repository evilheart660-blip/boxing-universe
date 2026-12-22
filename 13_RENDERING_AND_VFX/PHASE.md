# 13_RENDERING_AND_VFX — Rendering & VFX

**Responsibility.** Renderer settings, particles, impact VFX, post-processing, atmosphere.

## 1. Input Contract
- Mobile GPU budget, renderer choice (mobile), MSAA target

## 2. Output Contract
- project.godot rendering block, GPUParticles3D effects, post-process resources, environment

## 3. Dependencies
- 01, 02, 03

## 4. Quality Gate
- [ ] Holds target FPS on a mid-range Android GPU profile; no per-frame allocations in VFX hot path

## 5. Integration Contract
- Exposes spawn_impact(pos, strength) and a quality tier switch

## 6. Revision System
- Quality tiers are data-driven; low tier must never look broken, only simpler

---
Owned files live in this directory. Nothing outside this directory may be edited
by this phase; cross-phase changes go through `14_INTEGRATION_ENGINE`.
