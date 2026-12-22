# 14_INTEGRATION_ENGINE — Integration Engine

**Responsibility.** Merges modules, resolves dependencies, detects conflicts, produces the integrated build.

## 1. Input Contract
- Signed-off modules from 00-13

## 2. Output Contract
- Integrated project, dependency resolution report, conflict list, build manifest

## 3. Dependencies
- All production phases

## 4. Quality Gate
- [ ] Full project boots, all tests green, no orphan resources, no duplicate class_name

## 5. Integration Contract
- Produces the canonical build used by 15 and 17

## 6. Revision System
- Every integration is a tagged commit; a failed integration reverts to the last green tag

---
Owned files live in this directory. Nothing outside this directory may be edited
by this phase; cross-phase changes go through `14_INTEGRATION_ENGINE`.
