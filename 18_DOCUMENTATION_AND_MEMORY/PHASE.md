# 18_DOCUMENTATION_AND_MEMORY — Documentation & Memory

**Responsibility.** Technical docs, API docs, asset catalog, phase reports, bug history, changelog.

## 1. Input Contract
- All phase outputs and decisions

## 2. Output Contract
- Updated docs, asset catalog, phase reports, changelog entries, knowledge base

## 3. Dependencies
- All phases

## 4. Quality Gate
- [ ] Docs match code (paths and class names verified); changelog has an entry per merged phase

## 5. Integration Contract
- Publishes PROJECT_STATUS.md and the knowledge base index

## 6. Revision System
- Doc drift is a bug: any path rename must update docs in the same commit

---
Owned files live in this directory. Nothing outside this directory may be edited
by this phase; cross-phase changes go through `14_INTEGRATION_ENGINE`.
