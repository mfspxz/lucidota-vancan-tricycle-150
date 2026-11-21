# Chaos Test 4: Raw `rm` Bypass Detection

## Objective
Verify that a hard-delete bypassing the `safe-free` wrapper is detectable via `auditd` and that the discrepancy is recorded as a `GAP_DECLARED` entry in the ledger.

## Setup
1. Ensure `auditd` is running with rules from `safe-free/auditd/50-safe-free.rules` active.
2. Create a dummy file in the shared-target root.
3. Ensure the ledger is currently in a consistent state.

## Execution Steps
1. **The Bypass**: Execute a raw `rm` command on the dummy file:
   `rm /home/hatch/workspace/organelle/factory/shared-target/chaos_dummy_file`
2. **Audit Detection**: Use `ausearch` to find the `unlink` system call for that path.
3. **Gap Declaration**: Since the file was deleted without a `QUARANTINE` or `HARD_DELETE` ledger entry, trigger a gap declaration:
   `python3 safe-free/ledger/append_ledger.py /home/hatch/workspace/organelle/factory/shared-target/DELETE_LEDGER.jsonl GAP_DECLARED /home/hatch/workspace/organelle/factory/shared-target/chaos_dummy_file --reason "Detected raw rm bypass via auditd"`

## Expected Results
- `ausearch` must return a record showing the `unlink` event by the current user.
- `DELETE_LEDGER.jsonl` must contain a new entry with `ACTION: GAP_DECLARED` and the path to the deleted file.

## Test output (driver-appended)
