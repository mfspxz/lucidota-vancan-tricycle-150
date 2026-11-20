# Safe-Free Incident Report

**Status:** Open
**Incident ID:** SF-INC-001
**Deleter:** UNKNOWN
**Losses:** 3 files/directories
**Ledger Status:** No ledger entry names any actor.

## Description
An unauthorized deletion event occurred where three assets were removed from the shared-target root without corresponding entries in the `DELETE_LEDGER.jsonl`. 

## Evidence
- Ledger gap detected: No `QUARANTINE` or `HARD_DELETE` entries match the missing assets.
- Filesystem audit shows missing paths but no associated `safe-free` wrapper logs.
- Loss 1: Remediator build directory is missing; not found in freed sets or ledger.

## Impact
- 3 losses identified.
- Provenance chain broken for affected assets.

## Recovery Action
- Attempt restore from the most recent snapshot in `~/workspace/snapshots/`.
- Review `auditd` logs via `ausearch` to identify the process/user responsible for the `unlink` or `rmdir` syscalls.
