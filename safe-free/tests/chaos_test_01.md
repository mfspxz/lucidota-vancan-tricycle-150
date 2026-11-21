# Chaos Test 1: Direct Deletion of Protected Directory

## Objective
Verify that a directory marked as "protected" (simulating a spare-listed directory) cannot be deleted via standard `rm -rf` due to `chattr +i` (immutable attribute), and that the `safe-free` wrapper denies deletion if the path is not in the signed spare list.

## Test Setup
1. Create a dummy directory to simulate a spare: `mkdir -p ~/workspace/shared-target/test-spare-dir`
2. Apply immutable attribute: `bash safe-free/fs-protect/chattr-protect.sh ~/workspace/shared-target/test-spare-dir`
3. Ensure the directory is NOT in the current `SPARE_LIST.json`.

## Execution Steps

### Step 1: Direct `rm -rf` attempt
Run the following command as a user with sudo privileges (since `chattr +i` requires it to be removed first):
```bash
sudo rm -rf ~/workspace/shared-target/test-spare-dir
```
**Expected Result:** Operation not permitted.

### Step 2: `safe-free` wrapper attempt
Run the wrapper to attempt quarantine of the same directory:
```bash
safe-free --quarantine ~/workspace/shared-target/test-spare-dir
```
**Expected Result:** DENY (Reason: Path not found in signed spare list or lacks required snapshot).

## Test output (driver-appended)
