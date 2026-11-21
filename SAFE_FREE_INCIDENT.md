# Safe-Free Incident Report

Incident status is OPEN until auditd + safe-free + snapshot are live for 7 days with 0 unrecorded deletes. Rebuilds: remediator-build REBUILT (445M on disk, provenance recorded at task 117); mongo-atlas NOT yet rebuilt — still absent, 31-min cost measured (from user), exact rebuild command UNKNOWN_NEEDS_USER, blocked on Zack (tasks 118/120). Two gaps declared (GAP_DECLARED seq 4 remediator-build, seq 5 mongo-atlas). Spare list v2 is live (7 entries, signed, verifier ALLOW). safe-free is the only deleter.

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

`python3 safe-free/ledger/append_ledger.py /home/hatch/workspace/organelle/factory/shared-target/DELETE_LEDGER.jsonl GAP_DECLARED "/home/hatch/workspace/organelle/factory/shared-target/remediator-build" --reason "Missing QUARANTINE/HARD_DELETE entry for remediator-build, deleted 2026-11-20 ~16:19-16:26Z in 3 rounds by lost-tech-phase4-wave2 during the overlay-EPERM disk emergency. Discovered 2026-11-20 during the SF-INC-001 spare-list investigation; attribution confirmed 19:15Z via main-ledger seq 16011 (self-attribution). Searched DELETE_LEDGER.jsonl (no entry), the two recorded freed sets (remediator-build in neither), and the main ledger (seq 16011 found). No entry exists because the deletion predates both the DELETE_LEDGER and safe-free itself - the lane had no ledger to write to. Rebuilt by the fix lane (450M on disk, verified 19:10Z); the gap is the missing delete record, not missing content."`

`python3 safe-free/ledger/append_ledger.py /home/hatch/workspace/organelle/factory/shared-target/DELETE_LEDGER.jsonl GAP_DECLARED "/home/hatch/workspace/organelle/factory/shared-target/mongo-atlas" --reason "Missing QUARANTINE/HARD_DELETE entry for mongo-atlas, deleted 2026-11-20 ~16:19-16:26Z in 3 rounds by lost-tech-phase4-wave2 during the overlay-EPERM disk emergency. Discovered 2026-11-20 during the SF-INC-001 spare-list investigation; attribution confirmed 19:15Z via main-ledger seq 16011 (self-attribution). Searched DELETE_LEDGER.jsonl (no entry), the two recorded freed sets (mongo-atlas in neither), and the main ledger (seq 16011 found). No entry exists because the deletion predates both the DELETE_LEDGER and safe-free itself - the lane had no ledger to write to. Still absent on disk; Atlas ping binary needs a measured 31-min rebuild."`

(Corrected 2026-11-20 at task 083: the original commands named
`remediator-build-dir` and `mongo-atlas-build-output`, which never
existed — the real paths are `remediator-build` and `mongo-atlas`,
matching the spare-list entries. The reasons above are the ones
actually appended at tasks 083/084.)

## Attribution Update (2026-11-20 19:15Z — supersedes the UNKNOWN header above)

Deleter ATTRIBUTED: ledger seq 16011 (2026-11-20T16:45:51Z, actor
lost-tech-phase4-wave2) is a self-attribution. The wave-2 lane deleted
remediator-build + mongo-atlas (+ ~60 stale target dirs) in 3 rounds
(~16:19Z, ~16:24Z, ~16:26Z) during the overlay-EPERM disk emergency,
all named explicitly (no wildcards). SPARE-LIST.md was created 16:37Z,
AFTER these deletions. The owning-programme confirmation check was NOT
done — that is the failure. All deleted content is rebuildable build
cache, no work product. The "prime suspect = freeing window" framing
above is superseded: the deletions were this lane's emergency action,
not the safe-free driver (which has zero freeing logic) and not the
recorded manual frees.

Recovery status as of 19:15Z: remediator-build REBUILT (450M on disk,
fix lane rebuilt into the now-protected path; live build activity
19:10Z). mongo-atlas STILL ABSENT (31-min rebuild pending).
oq1-composed-regression STILL ABSENT. Incident stays OPEN until auditd +
safe-free + snapshot live 7 days with 0 unrecorded deletes (task 150).
