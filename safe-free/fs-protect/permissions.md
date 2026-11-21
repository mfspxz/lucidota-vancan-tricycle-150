# File System Protection Permissions

## chattr Attributes Used

### Immutable (+i)
Applied to:
- Live bench dirs — every `live_bench` entry in `SPARE_LIST.json`
  (currently fed-tools, losttech-w2-j1-bench, losttech-w4-j2,
  losttech-w6-bench; the scripts read the list, so the set stays
  current without edits).
- `SPARE_LIST.json` itself.

**Effect:** The file or directory cannot be modified, deleted, renamed, or linked to. Even root cannot modify it until the attribute is removed with `chattr -i`.

### Append-Only (+a)
Applied to:
- `DELETE_LEDGER.jsonl` — and ONLY the ledger.

**Effect:** The file can be opened for writing only in append mode. Existing data cannot be overwritten, truncated, or deleted. This is what makes the audit trail append-only at the filesystem level.

**Why the ledger is +a, never +i:** an immutable ledger could never take another entry — safe-free would be bricked the moment the attribute was set. +a is the only attribute that protects the history while allowing the future.

## Usage
- **Protect**: `sudo bash safe-free/fs-protect/chattr-protect.sh` (standard set) or `sudo bash safe-free/fs-protect/chattr-protect.sh /path/to/dir` (explicit paths).
- **Unprotect**: `sudo bash safe-free/fs-protect/chattr-unprotect.sh` (standard set) or with explicit paths.
- **Verify**: `lsattr -d /path/to/dir`.

## Safety Rules
1. **Quarantine first**: unprotect ONLY immediately before a safe-free operation that needs the path writable, and re-protect immediately after. An unprotected spare list or ledger is a window, not a state.
2. **Scope**: only the standard set (live benches + spare list + ledger). Never apply +i to a whole root — freezing every dir under shared-target would break active builds.
3. **Ledger integration**: every +i/+a is recorded in `DELETE_LEDGER.jsonl` with action `CHATTR_PROTECT`; every -i/-a with action `CHATTR_UNPROTECT`. (The 106 executor logged these as `SNAPSHOT` — wrong data, corrected: a chattr event is not a snapshot.)

## Status on this VM (2026-11-20, task 086)
chattr is UNSUPPORTED on this VM's filesystem: `chattr +a` on a test file fails with "Operation not permitted". Both scripts fail loudly at the first chattr call here (exit 1, no success message, no ledger entry for a protection that did not happen). The protection is therefore NOT live on this box — the spare list and ledger are protected by the wrapper's gates and the ledger's hash chain, not by filesystem attributes. Task 112 verifies the live bench dirs and documents this.
