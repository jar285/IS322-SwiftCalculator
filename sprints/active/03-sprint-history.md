# Sprint 03 — History (In-Memory)

**Status: ✅ COMPLETED**

## Goal
Add in-memory calculation history and UI display, then test it.

## Scope
- Track expression and result after each equals.
- Display history list in UI (no persistence yet).

## TDD Checklist
- [x] Unit tests for history storage logic.
- [x] Integration tests for history updates on equals.
- [x] E2E tests for history visibility.

## Positive Tests
- [x] History entry appended after equals.
- [x] History renders in UI.

## Negative Tests
- [x] No history entry when equals without pending operation.
- [x] Error results are not stored.

## Done When
- [x] History feature works and tests pass.

---

## Implementation Summary

### Files Created
| File | Purpose |
|------|---------|
| `HistoryEntry.swift` | Data model for calculation history (expression, result, timestamp) |
| `HistoryView.swift` | SwiftUI component displaying scrollable history list |

### Files Modified
| File | Changes |
|------|---------|
| `CalculatorViewModel.swift` | Added `history` array, `clearHistory()`, `loadFromHistory()`, expression tracking |
| `ContentView.swift` | Added history toggle button and history panel (sidebar on macOS, sheet on iOS) |
| `CalculatorViewModelSwiftTests.swift` | Added 8 history-related unit tests |
| `CalculatorE2ETests.swift` | Added 3 history E2E tests |

### Unit Tests Added (Swift Testing)
1. `history_appendsOnValidEquals()` - Verifies history records after calculation
2. `history_doesNotAppendOnErrorResult()` - Error results not stored
3. `history_doesNotAppendWithoutPendingOperation()` - No history without operator
4. `clearHistory_removesAllEntries()` - Clear functionality works
5. `loadFromHistory_setsDisplay()` - Tapping history entry loads result
6. `history_tracksMultipleCalculations()` - Multiple entries tracked correctly
7. `history_showsCorrectOperatorSymbols()` - Operators display correctly (÷, ×, −, +)

### E2E Tests Added
1. `test_e2e_history_toggleButton_exists()` - History button accessible
2. `test_e2e_history_showsAfterCalculation()` - History view appears after toggle
3. `test_e2e_history_clearButton_removesEntries()` - Clear button works

### UI Features
- **macOS**: History panel as sidebar with toggle button in top bar
- **iOS**: History as sheet modal with clock icon in navigation bar
- Tap history entry to load result into calculator
- Clear button to remove all history entries
