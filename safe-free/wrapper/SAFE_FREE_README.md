# safe-free Wrapper Usage

The `safe-free` tool is the ONLY authorized interface for removing files from the shared-target. Direct use of `rm`, `unlink`, or `find -delete` is strictly prohibited and monitored by auditd.

## The Safe-Free Workflow

All deletions must follow this three-step sequence to ensure provenance and recoverability.

### 1. Verify (Spare List Check)
Before attempting to remove a path, verify it is not listed as a protected spare.
```bash
safe-free --verify /path/to/target
```
*   **Action:** Checks the signed `SPARE_LIST.json`.
*   **Requirement:** Must return `ALLOW` before proceeding.

### 2. Dry-Run (Impact Analysis)
Perform a dry-run to see what will be moved to quarantine and ensure a recent snapshot exists.
```bash
safe-free --dry-run /path/to/target
```
*   **Action:** Validates the path, checks for a snapshot from the last 24 hours, and simulates the move.
*   **Requirement:** Must confirm "Snapshot found" and "Path valid".

### 3. Quarantine (Atomic Move)
Move the target to the quarantine directory.
```bash
safe-free --quarantine /path/to/target
```
*   **Action:** Atomically moves the target to `~/workspace/quarantine/` and appends a `QUARANTINE` entry to the `DELETE_LEDGER.jsonl`.
*   **Note:** This is NOT a hard delete. Files remain in quarantine until the TTL expires and a final re-check is performed by the phase 2 driver.

## Critical Constraints
- **No Hard Deletes:** The `--hard-delete` flag is reserved for the phase 2 driver and cannot be used by general users.
- **Snapshot Required:** The wrapper will `DENY` any quarantine request if no snapshot of the root has been taken within the last 24 hours.
- **Ledgering:** Every action is hash-chained in the ledger. Any manual modification of the ledger will cause `resume-driver.sh` to fail.
