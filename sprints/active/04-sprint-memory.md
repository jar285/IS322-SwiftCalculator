# Sprint 04 — Memory Functions + Persistence

**Status: ✅ COMPLETED** (February 5, 2026)

## Goal
Add memory buttons (MC, MR, M+, M−) and persist memory/history if desired.

## Scope
- Memory store/recall/clear behavior.
- Optional persistence using UserDefaults or lightweight storage.

## TDD Checklist
- [x] Unit tests for memory math.
- [x] Integration tests for memory interaction with operators.
- [x] E2E tests for memory flows.

## Positive Tests
- [x] MR returns stored value.
- [x] M+ and M− update memory correctly.

## Negative Tests
- [x] MR with empty memory returns 0.
- [x] Memory clear resets stored value.

## Done When
- [x] Memory actions are stable and persist when enabled.

---

## Implementation Summary

### Files Modified
| File | Changes |
|------|---------|
| `CalculatorViewModel.swift` | Added `memoryValue`, `hasMemory` properties; MC, MR, M+, M− functions |
| `ContentView.swift` | Added memory button row, memory indicator (M), teal button styling |
| `CalculatorViewModelSwiftTests.swift` | Added 8 memory unit tests |
| `CalculatorE2ETests.swift` | Added 3 memory E2E tests |

### Unit Tests Added (Swift Testing)
1. `memoryRecall_emptyMemory_returnsZero()` - MR with no memory shows 0
2. `memoryAdd_storesValue()` - M+ stores current display
3. `memoryAdd_accumulatesValues()` - M+ adds to existing memory
4. `memorySubtract_subtractsFromMemory()` - M− subtracts from memory
5. `memoryClear_resetsMemory()` - MC sets memory to 0
6. `memoryRecall_setsDisplay()` - MR loads memory into display
7. `hasMemory_trueAfterStore()` - Indicator flag set after M+
8. `hasMemory_falseAfterClear()` - Indicator flag cleared after MC

### E2E Tests Added
1. `test_e2e_memoryAdd_andRecall()` - Store and recall flow
2. `test_e2e_memoryClear_resetsMemory()` - MC clears memory
3. `test_e2e_memorySubtract_works()` - M− subtracts correctly

### UI Features
- **Memory buttons**: New row [MC, MR, M+, M−] with teal background
- **Memory indicator**: "M" appears in display area when memory is stored
