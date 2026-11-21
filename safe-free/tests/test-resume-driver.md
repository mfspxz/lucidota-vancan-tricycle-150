# Test: Resume Driver Integrity Check

This test verifies that `safe-free/dirty-tree/resume-driver.sh` correctly validates the environment (git status, auditd, spare list, and ledger) before allowing a rebuild to proceed.

## Test Scenario: Write Window Open (Clean State)
1. Ensure the git tree is clean.
2. Ensure `auditd` is running with `50-safe-free.rules` loaded.
3. Ensure `SPARE_LIST.json` and its signatures are valid.
4. Ensure `DELETE_LEDGER.jsonl` is a valid hash-chain.
5. Run `bash safe-free/dirty-tree/resume-driver.sh`.

## Expected Result
All four checks (dirty-tree, auditd, spare-list, ledger) must print `PASS` and the final result must be `RESULT: PASS - Environment safe for rebuild.` with exit code 0.

## Test output (driver-appended)
