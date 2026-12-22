# 02_ASSET_PRODUCTION — Asset Production

**Responsibility.** Produces and imports 3D models, textures, materials and shaders; enforces poly/texture budgets.

## 1. Input Contract
- Character/arena specs from 01, license whitelist (MIT/CC0/CC-BY only)

## 2. Output Contract
- Imported GLB/GLTF scenes, texture atlases, StandardMaterial3D resources, shader files with .import metadata

## 3. Dependencies
- 01 (paths, budgets), 04/03 (what is needed)

## 4. Quality Gate
- [ ] Import completes with no errors; mobile draw-call and texture-memory budget met; license recorded in CREDITS

## 5. Integration Contract
- Assets land under res://assets/ with a stable uid; referenced only via exported Resource fields

## 6. Revision System
- Failed import is quarantined, never half-committed; credits file updated in the same commit

---
Owned files live in this directory. Nothing outside this directory may be edited
by this phase; cross-phase changes go through `14_INTEGRATION_ENGINE`.
