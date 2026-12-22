# 05_ANIMATION_STUDIO — Animation Studio

**Responsibility.** Owns idle, locomotion, punch, defense, reaction and knockout animation plus blending.

## 1. Input Contract
- Rig from 04, punch timing table from 07, mocap/UAL clips from 02

## 2. Output Contract
- AnimationPlayer libraries or code-driven poses, transition table, blend timings matched to frame data

## 3. Dependencies
- 04, 07

## 4. Quality Gate
- [ ] Every combat state has a matching animation; no T-pose on any transition; impact frame aligns with active window

## 5. Integration Contract
- Exposes play(state_name, blend) and a signal animation_finished(state_name)

## 6. Revision System
- Animation timing changes must be re-validated against punch startup/active/recovery numbers

---
Owned files live in this directory. Nothing outside this directory may be edited
by this phase; cross-phase changes go through `14_INTEGRATION_ENGINE`.
