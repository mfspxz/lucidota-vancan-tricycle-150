# Test: Wire Snapshot to Ledger

## Objective
Verify that running `snapshot.sh` creates a snapshot and appends a `SNAPSHOT` entry to the `DELETE_LEDGER.jsonl`.

## Setup
1. Ensure `shared-target` exists.
2. Ensure `DELETE_LEDGER.jsonl` is initialized.

## Execution
```bash
# Create a dummy file to be snapshotted
touch ~/workspace/organelle/factory/shared-target/snapshot_test_file

# Run snapshot
bash safe-free/snapshot/snapshot.sh --window-id "test-snap-001"

# Verify ledger entry
grep "SNAPSHOT" ~/workspace/organelle/factory/shared-target/DELETE_LEDGER.jsonl | grep "test-snap-001"
```

## Expected Result
- `snapshot.sh` exits 0.
- A directory `~/workspace/snapshots/test-snap-001` is created.
- `DELETE_LEDGER.jsonl` contains an entry with `ACTION: "SNAPSHOT"` and the path to the snapshot.

## Test output (driver-appended)
