# 01_GAME_ARCHITECTURE — Game Architecture & Technical Foundation

**Responsibility.** Defines the technical skeleton: scenes, autoloads, data schemas, resource formats and coding standards.

## 1. Input Contract
- Game design pillars, target platform (Android mobile), performance budget

## 2. Output Contract
- project.godot settings, scene tree map, autoload registry, data schema (punch/roster/arena), folder layout, coding standard

## 3. Dependencies
- None (root dependency)

## 4. Quality Gate
- [ ] Project boots headless with zero script errors; schema files parse; folder layout matches registry

## 5. Integration Contract
- Publishes res:// paths and class_names that all other phases import

## 6. Revision System
- Architecture change requires a migration note + updated registry; breaking changes bump schema version

---
Owned files live in this directory. Nothing outside this directory may be edited
by this phase; cross-phase changes go through `14_INTEGRATION_ENGINE`.
