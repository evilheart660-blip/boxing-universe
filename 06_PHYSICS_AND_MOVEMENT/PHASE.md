# 06_PHYSICS_AND_MOVEMENT — Physics & Movement

**Responsibility.** Jolt physics config, collision layers, hitbox/hurtbox geometry, movement and balance.

## 1. Input Contract
- Target tick rate, arena collider set, fighter capsule dims

## 2. Output Contract
- Physics settings in project.godot, collision layer map, hitbox/hurtbox shapes, movement controller, ragdoll hooks

## 3. Dependencies
- 01, 03, 04

## 4. Quality Gate
- [ ] No tunneling at max dash speed; collision layer map documented; 60 tick stable; knockdown lands on canvas

## 5. Integration Contract
- Exposes layer constants and a Hitbox/Hurtbox contract consumed by 07

## 6. Revision System
- Layer map is append-only; renumbering requires a migration in 14

---
Owned files live in this directory. Nothing outside this directory may be edited
by this phase; cross-phase changes go through `14_INTEGRATION_ENGINE`.
