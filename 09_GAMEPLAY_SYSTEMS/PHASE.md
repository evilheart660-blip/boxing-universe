# 09_GAMEPLAY_SYSTEMS — Gameplay Systems

**Responsibility.** Modes, career, tournament, progression, rewards, customization data. Owns roster.gd.

## 1. Input Contract
- Roster data, progression curve spec, save schema from 01

## 2. Output Contract
- Mode state machines, career/tournament brackets, unlock and reward tables, roster records

## 3. Dependencies
- 01, 07, 08

## 4. Quality Gate
- [ ] Save/load round-trips without data loss; career progression cannot soft-lock; roster parses all 56 entries

## 5. Integration Contract
- Exposes mode manager with start_mode(id) and a save-safe profile dictionary

## 6. Revision System
- Save schema is versioned; migration function required for any field change

---
Owned files live in this directory. Nothing outside this directory may be edited
by this phase; cross-phase changes go through `14_INTEGRATION_ENGINE`.
