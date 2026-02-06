# Integration Test Specification — Calculator

## Scope
Validate behavior across engine + view model, including chained operations and formatting.

## Test Strategy (TDD)
- Start from minimal interaction scenarios.
- Add chaining and formatting tests after baseline passes.

## Positive Tests
- `chained_operations_resolve_left_to_right` (e.g., 2 + 3 × 4 -> 20 with current left-to-right model)
- `operator_after_number_sets_pending_operator`
- `equals_applies_pending_operator` (e.g., 8 ÷ 2 = 4)
- `percent_after_value_updates_display`
- `format_limits_fraction_digits` (max 10)

## Negative Tests
- `operator_without_number_does_not_crash` (e.g., tap + first)
- `multiple_operators_only_keep_last_pending` (ensure no crash)
- `division_by_zero_sets_error_state`
- `error_state_blocks_further_input_until_clear`

## Acceptance Criteria
- View model and engine produce consistent results for chained operations.
- Error state behavior is stable and recoverable via Clear.
