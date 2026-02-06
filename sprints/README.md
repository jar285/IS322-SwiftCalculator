# JRcalculator Sprint Index

## Overview
This index tracks the full TDD roadmap for the calculator. Sprints are organized to build a reliable core first, then expand into UX polish, history, and memory features.

## Active Sprints
- Sprint 01: [sprints/active/01-sprint-core.md](active/01-sprint-core.md)
- Sprint 02: [sprints/active/02-sprint-edge-ux.md](active/02-sprint-edge-ux.md) - **COMPLETED**
- Sprint 03: [sprints/active/03-sprint-history.md](active/03-sprint-history.md) - **COMPLETED**

## Sprint Order
1. ✅ Sprint 01 — Core Calculator + Tests
2. ✅ Sprint 02 — Edge Cases + UX Consistency
3. ✅ Sprint 03 — History (In-Memory)
4. ⏳ Sprint 04 — Memory Functions + Persistence
5. ⏳ Sprint 05 — UI/UX Improvements

## Definitions
- **Unit tests**: Pure logic validation (engine + view model).
- **Integration tests**: Interactions between view model and engine, plus formatting/state transitions.
- **E2E tests**: UI flows using accessibility identifiers (buttons + display).

## Definition of Done (All Sprints)
- All specified unit, integration, and E2E tests pass.
- Negative/error paths validated (e.g., division by zero, invalid sequences).
- TDD cycle followed (red → green → refactor) with clear test names.
- No regressions in previous sprint coverage.

## Draft Sprint Specs
- Sprint 01: [sprints/draft/01-sprint-core.md](draft/01-sprint-core.md)
- Sprint 02: [sprints/draft/02-sprint-edge-ux.md](draft/02-sprint-edge-ux.md)
- Sprint 03: [sprints/draft/03-sprint-history.md](draft/03-sprint-history.md)
- Sprint 04: [sprints/draft/04-sprint-memory.md](draft/04-sprint-memory.md)
- Sprint 05: [sprints/draft/05-sprint-ui-ux.md](draft/05-sprint-ui-ux.md)

## Draft Test Specifications
- Unit tests: [sprints/draft/00-test-specs-unit.md](draft/00-test-specs-unit.md)
- Integration tests: [sprints/draft/00-test-specs-integration.md](draft/00-test-specs-integration.md)
- E2E tests: [sprints/draft/00-test-specs-e2e.md](draft/00-test-specs-e2e.md)
