# Test: Dirty-Tree Halt Check

This test verifies that the `resume-driver.sh` script correctly detects uncommitted changes (a "dirty tree") in the programme repository and triggers a HALT state to prevent unsafe operations.

## Test Procedure

1. **Setup**: Ensure the repository is in a clean state (`git status` shows no changes).
2. **Verify Clean Pass**: Run `bash safe-free/dirty-tree/resume-driver.sh`. It should print `PASS` for the dirty-tree check and exit 0.
3. **Create Dirty State**: Create a dummy file in the repository root: `touch .dirty_tree_test_file`.
4. **Verify Halt**: Run `bash safe-free/dirty-tree/resume-driver.sh`. It should detect the untracked file, print `FAIL` for the dirty-tree check, and exit 1.
5. **Cleanup**: Remove the dummy file: `rm .dirty_tree_test_file`.
6. **Verify Recovery**: Run `bash safe-free/dirty-tree/resume-driver.sh` again. It should return to `PASS`.

## Test output (driver-appended)
