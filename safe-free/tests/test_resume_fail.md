# Test: Resume Driver Failure and Recovery

This test verifies that `resume-driver.sh` correctly detects a corrupted spare-list signature/hash and prevents the driver from resuming, and that restoring the valid files allows the driver to proceed.

## Test Procedure

1. **Setup**: Ensure the environment is in a clean state with a valid `SPARE_LIST.json`, `.sha256`, and `.sig`.
2. **Tamper**: Intentionally corrupt the `SPARE_LIST.json.sha256` file (e.g., by appending a character).
3. **Execute Fail**: Run `bash safe-free/dirty-tree/resume-driver.sh`.
   - **Expected**: `spare-list: FAIL` and `RESULT: FAIL - Integrity check failed. HALTING rebuild.`
   - **Expected**: Exit code 1.
4. **Restore**: Restore the original `SPARE_LIST.json.sha256` from a backup or by re-generating it.
5. **Execute Pass**: Run `bash safe-free/dirty-tree/resume-driver.sh`.
   - **Expected**: All checks `PASS` and `RESULT: PASS - Environment safe for rebuild.`
   - **Expected**: Exit code 0.

## Test output (driver-appended)
