# Write Window Log

This log tracks the opening and closing of "Write Windows" during which the `shared-target` directory is unlocked for modification. 

## Window Rules
1. A window must be opened via a recorded entry here before any changes are made.
2. Every window must start with a snapshot.
3. Every window must end with a ledger verification and a snapshot.
4. Hard deletes are strictly forbidden inside the window; they must be queued via `safe-free --quarantine`.

## Log Entries

| window_id | Opened At | Closed At | Snapshot Name | Spare List SHA | Ledger Seq (Start -> End) | Rebuilds Done | Deletes Done (Must be 0) |
|------------|-----------|-----------|----------------|----------------|---------------------------|----------------|--------------------------|
| WW-001     |           |           |                |                |                           |                |                          |
| WW-002     |           |           |                |                |                           |                |                          |
| WW-003     |           |           |                |                |                           |                |                          |
| WW-004     |           |           |                |                |                           |                |                          |
| WW-005     |           |           |                |                |                           |                |                          |

## Test output (driver-appended)
