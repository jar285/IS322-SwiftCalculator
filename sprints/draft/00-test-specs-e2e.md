# E2E Test Specification — Calculator

## Scope
End-to-end UI flows for the calculator using accessibility identifiers defined in the SwiftUI UI layer.

This spec targets the current UI contract:
- Display identifier: `display`
- Button identifier: `button_<title>` where `<title>` is the exact visible label (including symbols like `÷`, `×`, `−`, `⌫`).

## Test Strategy (TDD)
1. Pick a single user flow.
2. Write a failing UI test that uses only accessibility identifiers (no coordinate taps).
3. Implement the smallest UI/logic change to make the test pass.
4. Refactor (keep identifiers stable).

## Conventions
### UI Queries
- Use `app.staticTexts["display"]` for the display.
- Use `app.buttons["button_1"]`, `app.buttons["button_+"]`, `app.buttons["button_÷"]`, etc.

### Assertion Style
- Prefer exact string comparisons for integers (e.g., `"3"`).
- For decimals, prefer exact match when formatting is deterministic (e.g., `"4.14"`).
- For long decimals, assert prefix or use rounding rules only if formatting changes are expected.

### Platform Notes
- Run on iOS simulator first. On macOS (if running as a macOS app), UI test queries still work, but timing/first responder behavior may differ.
- Avoid relying on `typeText` into the display; always tap buttons.

## Preconditions (All Tests)
- App launches to the calculator screen.
- Display starts at `0`.

## Positive E2E Tests

### 1) Addition
**Name**: `e2e_addition_flow`

**Steps**
1. Tap `button_1`
2. Tap `button_+`
3. Tap `button_2`
4. Tap `button_=`

**Expected**
- `display` becomes `3`

### 2) Decimal input + addition
**Name**: `e2e_decimal_flow`

**Steps**
1. Tap `button_3`
2. Tap `button_.`
3. Tap `button_1`
4. Tap `button_4`
5. Tap `button_+`
6. Tap `button_1`
7. Tap `button_=`

**Expected**
- `display` becomes `4.14`

### 3) Backspace
**Name**: `e2e_backspace_flow`

**Steps**
1. Tap `button_9`
2. Tap `button_9`
3. Tap `button_⌫`

**Expected**
- `display` becomes `9`

### 4) Percent
**Name**: `e2e_percent_flow`

**Steps**
1. Tap `button_5`
2. Tap `button_0`
3. Tap `button_%`

**Expected**
- `display` becomes `0.5`

### 5) Sign toggle
**Name**: `e2e_toggle_sign_flow`

**Steps**
1. Tap `button_9`
2. Tap `button_+/-`

**Expected**
- `display` becomes `-9`

### 6) Operator chaining (current left-to-right behavior)
**Name**: `e2e_chaining_left_to_right`

**Steps**
1. Tap `button_2`
2. Tap `button_+`
3. Tap `button_3`
4. Tap `button_×`
5. Tap `button_4`
6. Tap `button_=`

**Expected**
- With the current model (compute pending op when a new operator is pressed), the result is `(2 + 3) × 4 = 20`.
- `display` becomes `20`

## Negative E2E Tests

### 1) Divide by zero shows error
**Name**: `e2e_divide_by_zero_shows_error`

**Steps**
1. Tap `button_9`
2. Tap `button_÷`
3. Tap `button_0`
4. Tap `button_=`

**Expected**
- `display` becomes `Error`

### 2) Clear after error resets
**Name**: `e2e_clear_after_error_resets`

**Steps**
1. Trigger error (use divide-by-zero flow)
2. Tap `button_C`

**Expected**
- `display` becomes `0`

### 3) Second decimal is ignored
**Name**: `e2e_second_decimal_ignored`

**Steps**
1. Tap `button_1`
2. Tap `button_.`
3. Tap `button_2`
4. Tap `button_.`
5. Tap `button_3`

**Expected**
- `display` becomes `1.23` (not `1.2.3`)

### 4) Toggle sign on zero is a no-op
**Name**: `e2e_toggle_sign_on_zero_noop`

**Steps**
1. Ensure display is `0` (tap `button_C`)
2. Tap `button_+/-`

**Expected**
- `display` remains `0`

## Acceptance Criteria
- All listed flows pass using only accessibility identifiers.
- No test relies on screen coordinates.
- Error flows always show `Error` and recover with `C`.
