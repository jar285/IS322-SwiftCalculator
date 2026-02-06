# Unit Test Specification — Calculator

## Scope
Pure logic validation for:
- Calculator engine math operations.
- View model state transitions (without UI).

## Test Strategy (TDD)
- Write the smallest failing test for a single rule.
- Implement logic to pass.
- Refactor while preserving behavior.

## Positive Tests
### Engine
- `apply_add_returns_sum` (e.g., 2 + 3 = 5)
- `apply_subtract_returns_difference` (e.g., 10 − 4 = 6)
- `apply_multiply_returns_product` (e.g., 7 × 8 = 56)
- `apply_divide_returns_quotient` (e.g., 12 ÷ 4 = 3)

### View Model Input
- `digit_entry_builds_number` (e.g., 1,2,3 -> 123)
- `decimal_entry_allows_single_decimal` (e.g., 1 . 5 -> 1.5)
- `clear_resets_state` (display = 0, no pending operator)
- `backspace_removes_last_digit` (e.g., 123 -> 12)
- `toggle_sign_negates_value` (e.g., 9 -> -9)
- `percent_converts_to_fraction` (e.g., 50 -> 0.5)

## Negative Tests
### Engine
- `apply_divide_by_zero_returns_error`

### View Model Input
- `decimal_entry_ignores_second_decimal`
- `backspace_on_zero_is_noop` (display remains 0)
- `toggle_sign_on_zero_is_noop`
- `equals_without_operator_is_noop` (display unchanged)

## Acceptance Criteria
- All math operations produce correct values.
- Division by zero yields error state.
- Input logic prevents invalid formatting.
