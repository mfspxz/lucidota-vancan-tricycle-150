# Test: Provenance Schema Cost Constraints

## Objective
Verify that `rebuild_cost_class` only accepts ["LOW", "HIGH", "NEVER"] and that if "NEVER" is selected, `rebuild_cost_min` must be exactly 9999.

## Test Cases

### Case 1: Valid LOW cost
- `rebuild_cost_class`: "LOW"
- `rebuild_cost_min`: 10
- Expected: PASS

### Case 2: Valid HIGH cost
- `rebuild_cost_class`: "HIGH"
- `rebuild_cost_min`: 100
- Expected: PASS

### Case 3: Valid NEVER cost
- `rebuild_cost_class`: "NEVER"
- `rebuild_cost_min`: 9999
- Expected: PASS

### Case 4: Invalid NEVER cost (Wrong Value)
- `rebuild_cost_class`: "NEVER"
- `rebuild_cost_min`: 0
- Expected: FAIL (Must be 9999)

### Case 5: Invalid Class Enum
- `rebuild_cost_class`: "MEDIUM"
- `rebuild_cost_min`: 50
- Expected: FAIL (Not in enum)

### Case 6: Negative Cost
- `rebuild_cost_class`: "LOW"
- `rebuild_cost_min`: -1
- Expected: FAIL (Minimum 0)

## Test output (driver-appended)
