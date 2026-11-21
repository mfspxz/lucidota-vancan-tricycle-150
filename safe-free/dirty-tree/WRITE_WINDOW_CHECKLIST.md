# Write Window Checklist

This checklist must be followed strictly and in the specified order when transitioning from a read-only state back to a write-enabled state.

## Sequence of Operations

1.  **Snapshot**: Execute `bash safe-free/snapshot/snapshot.sh --window-id <id>` to ensure a recovery point exists before any writes occur.
2.  **Auditd Check**: Run `bash safe-free/auditd/check-auditd.sh` to verify that system auditing is active and rules are loaded.
3.  **Spare Verify**: Run `bash safe-free/dirty-tree/fetch-spare.sh` to ensure the current spare list is authentic and signed.
4.  **Ledger Verify**: Run `python3 safe-free/ledger/verify_ledger.py <ledger-file>` to ensure the deletion history is intact and hash-chained.
5.  **Quarantine Dir Check**: Verify that `~/workspace/quarantine/` is accessible and on the correct btrfs filesystem for atomic moves.
6.  **Rebuild Mongo-Atlas**: Rebuild the Mongo-Atlas components. 
    - Estimated Cost: 31 minutes.
7.  **Rebuild Remediator**: Rebuild the Remediator components.
8.  **Verify Spare Paths**: Perform a final check to verify that all paths listed in the signed `SPARE_LIST.json` actually exist on disk.

## Verification
Completion of this checklist should be logged in `safe-free/dirty-tree/WRITE_WINDOW_LOG.md`.
