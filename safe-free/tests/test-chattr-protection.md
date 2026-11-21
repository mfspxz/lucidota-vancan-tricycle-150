# Test: chattr +i Protection and safe-free Integration

This test verifies that the `+i` (immutable) attribute prevents accidental deletion or movement of build directories, and that the `safe-free` workflow (via `chattr-unprotect.sh`) allows for controlled quarantine.

## Prerequisites
- Root privileges (required for `chattr`).
- A dummy directory in the shared-target root.
- `safe-free/fs-protect/chattr-protect.sh` and `chattr-unprotect.sh` available.

## Test Steps

1. **Setup Dummy Directory**:
   ```bash
   mkdir -p /home/hatch/workspace/organelle/factory/shared-target/test-protected-dir
   touch /home/hatch/workspace/organelle/factory/shared-target/test-protected-dir/file.txt
   ```

2. **Apply Protection**:
   ```bash
   sudo bash safe-free/fs-protect/chattr-protect.sh /home/hatch/workspace/organelle/factory/shared-target/test-protected-dir
   ```

3. **Verify Deletion Failure**:
   ```bash
   # This must fail
   rm -rf /home/hatch/workspace/organelle/factory/shared-target/test-protected-dir
   ```

4. **Verify Move Failure**:
   ```bash
   # This must fail
   mv /home/hatch/workspace/organelle/factory/shared-target/test-protected-dir /home/hatch/workspace/quarantine/
   ```

5. **Unprotect and Quarantine**:
   ```bash
   # Remove immutable flag
   sudo bash safe-free/fs-protect/chattr-unprotect.sh /home/hatch/workspace/organelle/factory/shared-target/test-protected-dir
   
   # Now run safe-free quarantine (assuming snapshot exists per wrapper rules)
   # Note: Driver must ensure snapshot.sh was run first.
   bash safe-free --quarantine /home/hatch/workspace/organelle/factory/shared-target/test-protected-dir
   ```

6. **Verification**:
   - Check that `/home/hatch/workspace/quarantine/test-protected-dir` exists.
   - Check that `DELETE_LEDGER.jsonl` contains the `QUARANTINE` action.

## Test output (driver-appended)
