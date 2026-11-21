# Test: list-snapshots.sh

## Description
Verify that `list-snapshots.sh` correctly identifies snapshots in the snapshot root, sorts them by date (newest first), and displays their size.

## Setup
1. Ensure `~/workspace/snapshots` exists.
2. Create three dummy snapshot directories with different timestamps.

## Test Steps
1. Create dummy snapshots:
   - `mkdir -p ~/workspace/snapshots/snap-old`
   - `touch -d "2023-01-01" ~/workspace/snapshots/snap-old`
   - `mkdir -p ~/workspace/snapshots/snap-new`
   - `touch -d "2024-01-01" ~/workspace/snapshots/snap-new`
   - `mkdir -p ~/workspace/snapshots/snap-mid`
   - `touch -d "2023-06-01" ~/workspace/snapshots/snap-mid`
2. Run `bash safe-free/snapshot/list-snapshots.sh`.
3. Verify that `snap-new` appears first, followed by `snap-mid`, then `snap-old`.
4. Verify size and date columns are populated.

## Test output (driver-appended)
