# 10_UI_UX_STUDIO — UI/UX Studio

**Responsibility.** Menus, HUD, health/stamina bars, touch controls, settings. Owns fight_hud.gd and main menu.

## 1. Input Contract
- Screen flow spec, input map, safe-area for Android

## 2. Output Contract
- HUD scene/script, touch joystick + buttons, menu navigation, settings persistence

## 3. Dependencies
- 01, 07, 09

## 4. Quality Gate
- [ ] HUD reads state without mutating combat; all touch targets >= 44dp; layout holds on 16:9 and 20:9

## 5. Integration Contract
- Exposes HUD signals (punch_pressed, guard_changed, dodge_pressed) consumed by the fight loop

## 6. Revision System
- UI never owns game state; display-only reads via signals or exported references

---
Owned files live in this directory. Nothing outside this directory may be edited
by this phase; cross-phase changes go through `14_INTEGRATION_ENGINE`.
