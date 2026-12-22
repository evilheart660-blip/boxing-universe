# 07_COMBAT_ENGINE — Combat Engine

**Responsibility.** Punch system, combos, blocking, dodging, counters, stamina, damage, KO and referee. Owns fighter.gd, punch_library.gd, fight.gd.

## 1. Input Contract
- Punch data table, frame data, AI intents from 08, input from 10

## 2. Output Contract
- Deterministic state machine, damage resolution, round/KO logic, referee calls

## 3. Dependencies
- 01, 05, 06, 08, 10

## 4. Quality Gate
- [ ] All combat unit tests green (dodge, block, counter, stamina, KO); no double-hit in one active window; frame data sums match

## 5. Integration Contract
- Public API: start_punch, set_guard, set_dodge, receive_punch, reset_for_round; signals punch_started/punch_hit/knocked_down

## 6. Revision System
- Any frame-data change requires a test update in the same commit; balance changes are data-only, never code

---
Owned files live in this directory. Nothing outside this directory may be edited
by this phase; cross-phase changes go through `14_INTEGRATION_ENGINE`.
