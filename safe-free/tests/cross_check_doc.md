# Cross-Check Validation Test

This test verifies the tripartite link between the Auditd log, the Safe-Free Ledger, and the physical Quarantine directory.

## Test Logic
1. Create a dummy build directory in `shared-target`.
2. Trigger the `--quarantine` action via the `safe-free` wrapper.
3. Retrieve the `quarantine_id`, `path`, and `timestamp` from `DELETE_LEDGER.jsonl`.
4. Query `ausearch -k protected_build` to find the corresponding kernel event.
5. Verify that:
    - The path in the ledger matches the path in the audit log.
    - The `quarantine_id` in the ledger corresponds to a directory in `~/workspace/quarantine/`.
    - The timestamps of the ledger entry and the audit event/quarantine folder creation are within 60 seconds of each other.

## Execution
Run the test script:
`bash safe-free/tests/test_cross_check.sh`

## Test output (driver-appended)
