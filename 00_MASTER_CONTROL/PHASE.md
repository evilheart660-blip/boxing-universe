# 00_MASTER_CONTROL — Master Control

**Responsibility.** Controls phases, dependencies, quality and integration. Owns the roadmap and never edits gameplay code directly.

## 1. Input Contract
- Project brief, phase reports, QA results, build artifacts

## 2. Output Contract
- Phase plan, task assignments, dependency graph, go/no-go decisions, integrated build manifest

## 3. Dependencies
- All phases (consumer of reports, producer of work orders)

## 4. Quality Gate
- [ ] Every phase has a signed-off phase report; no phase starts before its dependencies are green

## 5. Integration Contract
- Exposes phase_manager API: get_phase(id), set_status(id, status), block_on(id, reason)

## 6. Revision System
- Decision log entry per change of scope; rollback tag before each integration merge

---
Owned files live in this directory. Nothing outside this directory may be edited
by this phase; cross-phase changes go through `14_INTEGRATION_ENGINE`.
