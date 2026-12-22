# 08_AI_DEPARTMENT — AI Department

**Responsibility.** Opponent brains: difficulty, archetypes, reactions, tactics. Owns boxer_ai.gd.

## 1. Input Contract
- Difficulty table, archetype table, fighter public API from 07

## 2. Output Contract
- AI decision loop driving the same public API as the player; per-difficulty reaction/aggression tuning

## 3. Dependencies
- 07, 06

## 4. Quality Gate
- [ ] AI never calls private fighter internals; each difficulty produces a measurable win-rate band vs a scripted dummy

## 5. Integration Contract
- Exposes BxAI with owner_fighter, target, difficulty, archetype exports

## 6. Revision System
- Difficulty is data-only; new behaviour needs a new archetype entry, not a fork of the loop

---
Owned files live in this directory. Nothing outside this directory may be edited
by this phase; cross-phase changes go through `14_INTEGRATION_ENGINE`.
