# Safe-Free Incident Report

**Status:** Open
**Incident ID:** SF-INC-001
**Deleter:** UNKNOWN
**Losses:** 2 losses
**Ledger Status:** No ledger entry names anyone.

## Description
An unauthorized deletion event occurred where assets were removed from the shared-target root without corresponding entries in the `DELETE_LEDGER.jsonl`. 

## Evidence
- Ledger gap detected: No `QUARANTINE` or `HARD_DELETE` entries match the missing assets.
- Filesystem audit shows missing paths but no associated `safe-free` wrapper logs.
- Loss 1: Remediator build dir, gone, not in either freed set, no ledger entry.
- Loss 2: mongo-atlas build output, gone, UNRECORDED, source intact, ping binary = 31 min rebuild.

## Driver Analysis
The driver has ZERO freeing logic implemented. This is verified by the following check:
`grep -R "rm -rf\|free" driver/` = 0 freeing calls.

## Impact
- 2 losses identified.
- Provenance chain broken for affected assets.

## Recovery Action
- Attempt restore from the most recent snapshot in `~/workspace/snapshots/`.
- Review `auditd` logs via `ausearch` to identify the process/user responsible for the `unlink` or `rmdir` syscalls.

## Suspect Analysis
Prime suspect = freeing window, but record may be incomplete. OBSERVABILITY GAP, not convicted.

## Protection Status
Signed spare list at shared-target root protects live bench + remediator + mongo-atlas + OQ-1. SHA + signature verified.

## Driver Repo Mirroring Note
Spare-list mirror into driver repo WAITS on write window deliberately — uncommitted file would trip dirty-tree halt. Do NOT break halt.

## Ledger Gap Declarations
The following entries are required to be appended to `DELETE_LEDGER.jsonl` to acknowledge the gaps:

`python3 safe-free/ledger/append_ledger.py /home/hatch/workspace/organelle/factory/shared-target/DELETE_LEDGER.jsonl GAP_DECLARED "/home/hatch/workspace/organelle/factory/shared-target/remediator-build-dir" --reason "Unauthorized deletion; no quarantine record found"`

`python3 safe-free/ledger/append_ledger.py /home/hatch/workspace/organelle/factory/shared-target/DELETE_LEDGER.jsonl GAP_DECLARED "/home/hatch/workspace/organelle/factory/shared-target/mongo-atlas-build-output" --reason "Unauthorized deletion; no quarantine record found"`
