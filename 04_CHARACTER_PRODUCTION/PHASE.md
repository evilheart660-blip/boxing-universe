# 04_CHARACTER_PRODUCTION — Character Production

**Responsibility.** Builds fighters, rigs, gear and customization. Owns boxer_visual.

## 1. Input Contract
- Roster entries (56 fighters), archetype stats, color palettes

## 2. Output Contract
- Fighter visual nodes (procedural or GLB), rig binding, glove/trunks materials, customization hooks

## 3. Dependencies
- 01, 02

## 4. Quality Gate
- [ ] Fighter renders correctly at all 7 body scales; bone/limb animation hooks resolve; no missing material warnings

## 5. Integration Contract
- Exposes build_fighter(profile: Dictionary) -> Node3D and set_glove_color/set_trunks_color

## 6. Revision System
- Visual is swappable: procedural body and GLB body implement the same interface

---
Owned files live in this directory. Nothing outside this directory may be edited
by this phase; cross-phase changes go through `14_INTEGRATION_ENGINE`.
