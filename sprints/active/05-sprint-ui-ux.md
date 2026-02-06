# Sprint 05 — UI/UX Improvements

**Status: ✅ COMPLETED** (February 5, 2026)

## Goal
Improve the calculator's usability and visual polish without breaking the accessibility contract used by E2E tests.

## Scope
- [x] Visual hierarchy: clearer display, consistent spacing, improved button contrast.
- [x] Interaction feedback: pressed states, subtle animations, reduced accidental taps.
- [x] Accessibility: readable dynamic type behavior, VoiceOver labels, stable identifiers.
- [x] Layout: better resizing behavior across iPhone/iPad/macOS window sizes.

## Non-Goals
- Changing calculator math rules.
- Breaking or renaming existing accessibility identifiers.

## TDD Checklist
### UX correctness
- [x] Display text never truncates important digits unexpectedly (use scaling rules).
- [x] Buttons remain tappable at small window sizes.

### Accessibility
- [x] VoiceOver reads operators meaningfully (e.g., "divide", "multiply").
- [x] `display` is announced as the current value.

### E2E Stability
- [x] All E2E specs still pass after UI changes.

## Done When
- [x] UI is visibly improved on iOS + macOS.
- [x] E2E suite remains green.
- [x] Accessibility checks pass (VoiceOver labels + identifiers).

---

## Implementation Summary

### Files Modified
| File | Changes |
|------|---------|
| `ContentView.swift` | Display pill background, button shadows, pressed state animation, VoiceOver labels |

### Visual Improvements
- **Display pill**: Rounded background with subtle shadow for contrast
- **Button shadows**: Soft elevation on all buttons
- **Memory indicator**: Now orange for visibility

### Interaction Improvements
- **Pressed state**: 0.95x scale-down with spring animation
- **Spring animation**: Response 0.2s, dampingFraction 0.6

### Accessibility Labels
| Button | VoiceOver Label |
|--------|-----------------|
| ÷ | "divide" |
| × | "multiply" |
| − | "minus" |
| + | "plus" |
| = | "equals" |
| ⌫ | "delete" |
| +/- | "toggle sign" |
| MC/MR/M+/M− | "memory clear/recall/add/subtract" |
