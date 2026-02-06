# Sprint 01 — Core Calculator + Tests

**Status: ✅ COMPLETED**

## Goal
Deliver a stable core calculator (digits, decimal, operators, equals, clear) with baseline unit/integration/E2E tests.

## Scope
- Engine math correctness.
- View model input handling.
- UI flow validation.

## TDD Checklist
- [x] Engine: add/subtract/multiply/divide + division-by-zero error.
- [x] View model: digits, decimal, clear, operator, equals.
- [x] E2E: one flow per core operation.

## Positive Tests
- [x] Unit: basic ops succeed.
- [x] Integration: operator → equals shows correct result.
- [x] E2E: 1 + 2 = → 3.

## Negative Tests
- [x] Unit: divide by zero error.
- [x] Integration: operator without number is no-op.
- [x] E2E: divide by zero shows Error.

## Done When
- [x] All tests in sprint pass.
- [x] Display formatting is stable for common inputs.
