# SAFE-FREE PERFECT STATE DEFINITION

This document defines the "PERFECT" operational state for the `safe-free` system. A state is considered PERFECT if and only if all the following criteria are met without exception.

## 1. Zero Unrecorded Deletions
Every single file or directory removal from the `shared-target` root must have a corresponding entry in the `DELETE_LEDGER.jsonl`. 
- 0 unrecorded deletions.
- No "silent" deletions.
- No manual `rm` calls outside the `safe-free` wrapper.
- Any discrepancy between the filesystem state and the ledger is a failure of perfection.

## 2. Zero Direct Hard-Deletes
No path may be hard-deleted without first passing through the quarantine phase.
- All deletions must follow the path: `shared-target` $\rightarrow$ `~/workspace/quarantine/` $\rightarrow$ `HARD_DELETE`.
- Hard-deletion is permitted ONLY from the quarantine directory after the TTL has expired and a re-check has passed.
- Direct deletion from `shared-target` is a critical violation.

## 3. Zero Spare-List Bypasses
The signed spare list (`SPARE-LIST.json`) is the absolute source of truth for protected paths.
- No path listed in the signed spare list may ever be quarantined or deleted.
- No bypasses of the `verify_spare_list.py` check are permitted.
- Any deletion of a spare-listed path without a signed list upgrade and ledger entry is a failure.

## 4. Zero Undeclared Ledger Gaps
The `DELETE_LEDGER.jsonl` must maintain a continuous hash chain.
- Every entry must reference the hash of the previous entry.
- Any break in the sequence (a "gap") must be explicitly recorded using the `GAP_DECLARED` action in the ledger.
- An undetected or undeclared gap is a failure of integrity.

## 5. 100% Safe-Free Adoption
All deletion activities within the workspace must be routed through the `safe-free` executable.
- 0% of deletions performed via shell aliases, scripts, or manual commands that bypass the `safe-free` wrapper logic.
- 100% adherence to the snapshot requirement (a snapshot must exist from the last 24h before any quarantine or hard-delete operation).

## 6. Incident Closure Rigor
Incident reports for unrecorded deletions must be closed only with verifiable evidence.
- If the deleter remains unknown, the incident stays OPEN.
- No "probably freeing window" or speculative closures are permitted.

## Summary Metric
| Metric | Perfect Target |
| :--- | :--- |
| Unrecorded Deletions | 0 |
| Hard-deletes without Quarantine | 0 |
| Spare-list Bypasses | 0 |
| Undeclared Ledger Gaps | 0 |
| Deletions via `safe-free` | 100% |
