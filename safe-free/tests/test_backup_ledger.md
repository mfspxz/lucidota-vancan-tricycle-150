# Test: backup-ledger.sh

## Description
Verify that `backup-ledger.sh` correctly copies the ledger to the backup volume and validates the SHA256 hash of the copy against the original.

## Test Steps
1. Create a dummy `DELETE_LEDGER.jsonl` in the shared-target root.
2. Run `bash safe-free/ledger/backup-ledger.sh`.
3. Verify that a file exists in `~/workspace/ledger-backup/`.
4. Verify that the script exits with 0 and prints the matching hash.
5. (Negative Test) Manually corrupt the backup file and run a manual `sha256sum` comparison to ensure detection is possible.

## Test output (driver-appended)
