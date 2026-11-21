# Dirty Tree Rule

## Policy
The `safe-free` driver enforces a strict **Zero-Dirty-Tree** policy. If the repository root contains any uncommitted changes, the driver must HALT immediately.

## Rule Definition
A "Dirty Tree" is defined as any non-empty output from:
`git status --porcelain`

This includes:
- Modified tracked files.
- Untracked files (unless explicitly ignored by `.gitignore`).
- Staged changes (index).
- Deleted files.

## Driver Halt Logic
The `resume-driver.sh` script and the `safe-free` wrapper must perform this check before any operation.

**Logic:**
1. Run `git status --porcelain`.
2. If the output is not empty:
   - Print `FAIL: Dirty tree detected. Commit or stash changes before proceeding.`
   - Exit with code `1`.
3. If output is empty:
   - Proceed to subsequent checks (Spare List, Auditd, Ledger).

## Special Case: Spare-List Mirror
The `SPARE_LIST.json` and `SPARE-LIST.md` files are located in `~/workspace/organelle/factory/shared-target/` (outside the programme repo). However, any local mirrors, temporary copies, or configuration files within the repo root that are not ignored will trip this halt. 

Users must ensure the working directory is pristine.

## Enforcement
This is a hard-stop safety check to ensure that the state of the tools being used to manage deletions is exactly what is recorded in the version control system, preventing "ghost" logic or accidental configuration drifts from affecting the quarantine/delete pipeline.
