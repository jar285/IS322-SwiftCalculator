# Sprint 02 — Edge Cases + UX Consistency

**Status: COMPLETED** (February 5, 2026)

## Goal
Harden behavior for invalid sequences and improve UX feedback consistency.

## Scope
- Backspace rules, repeated operators, decimal edge cases.
- Formatting rules for long numbers.

## TDD Checklist
- [x] Prevent multiple decimals.
- [x] Backspace behavior when display becomes empty or "-".
- [x] Operator pressed repeatedly without input.

## Positive Tests
- [x] Backspace reduces number predictably.
- [x] Decimal only appears once.

## Negative Tests
- [x] Multiple decimals are ignored.
- [x] Error state clears on new digit or clear.

## Additional Improvements
- [x] Extracted Layout constants from ContentView (code audit recommendation)
- [x] Migrated ViewModel tests to Swift Testing framework
- [x] Added comprehensive E2E test coverage

## Tests Added
### Unit Tests (Swift Testing)
- `multipleDecimals_onlyFirstAccepted()`
- `backspace_toEmpty_showsZero()`
- `backspace_toNegativeSign_showsZero()`
- `repeatedOperator_updatesOperator()`
- `errorState_clearsOnNewDigitOrClear()`
- `decimal_atStart_createsZeroPoint()`
- `operator_afterEquals_usesResult()`
- `largeNumber_displaysCorrectly()`

### E2E Tests (XCUITest)
- `test_e2e_repeatedOperator_usesLast()`
- `test_e2e_multipleDecimals_onlyFirstAccepted()`
- `test_e2e_backspace_reducesNumber()`
- `test_e2e_subtraction_flow()`
- `test_e2e_multiplication_flow()`
- `test_e2e_percent_converts()`
- `test_e2e_chainedOperations()`

## Done When
- [x] Edge-case tests pass across unit/integration/E2E.
