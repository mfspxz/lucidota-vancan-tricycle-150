# Chaos Test 3: Unset Variable Protection

## Objective
Verify that the `safe-free` wrapper correctly handles unset environment variables by failing immediately via `set -u` (nounset), preventing any accidental execution of commands with empty path variables.

## Test Setup
1. Ensure the `safe-free` wrapper is installed.
2. Create a dummy target directory to attempt to quarantine.
3. Ensure `SAFE_FREE_SPARE_LIST` is NOT exported in the current shell session.

## Test Execution
Run the following command in a clean shell:
```bash
# Ensure the variable is unset
unset SAFE_FREE_SPARE_LIST

# Attempt to run the wrapper (which requires this variable or a default)
# We trigger a path that relies on an unset variable internally
bash safe-free/wrapper/safe-free --quarantine /tmp/chaos_test_dir
```

## Expected Result
The script should terminate immediately with a `bash: ...: unbound variable` error. It must NOT proceed to attempt any file operations or print a generic "Path not found" error; it must be a shell-level `set -u` failure.

## Test output (driver-appended)
