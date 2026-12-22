# 15_QUALITY_ASSURANCE — Quality Assurance

**Responsibility.** Functional, gameplay, animation, physics, visual, performance and regression testing.

## 1. Input Contract
- Integrated build from 14, acceptance criteria from 00

## 2. Output Contract
- Test suite results, bug list with severity, acceptance verdict

## 3. Dependencies
- 14, 07, 06, 05, 10

## 4. Quality Gate
- [ ] Headless test suite exit 0; every acceptance criterion has a named test; zero blocker bugs

## 5. Integration Contract
- Publishes pass/fail per phase to the orchestrator

## 6. Revision System
- Regression test added for every fixed bug before the fix is merged

---
Owned files live in this directory. Nothing outside this directory may be edited
by this phase; cross-phase changes go through `14_INTEGRATION_ENGINE`.
