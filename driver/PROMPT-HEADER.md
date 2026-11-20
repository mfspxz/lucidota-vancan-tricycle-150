# PROMPT HEADER — prepended to every task prompt

You are implementing ONE task from the Safe-free 150-task work order
(protect build dirs from deletion). Working directory is the programme
repo, on branch safe-free-protect. Do ONLY this task's change. Do not
do other tasks, do not refactor, do not add features.

## Locked rules (violate none of these)

- NO DELETE LOGIC outside safe-free. Never run `rm`, `rm -rf`, `unlink`,
  `find ... -delete`, `git clean -fdx`, or any prune command — except the
  ONE guarded hard-delete inside `safe-free` phase 2 (task 049), after
  every check passes. If a test task asks you to delete a dummy file to
  prove auditd catches it, the DRIVER runs that command, not you — write
  the test scaffolding only.
- Quarantine-first, always. A path is never hard-deleted except from
  quarantine, after TTL, after re-check. No exceptions.
- The signed spare list is SOURCE OF TRUTH:
  `~/workspace/organelle/factory/shared-target/SPARE-LIST.md` (v1, signed)
  and `SPARE_LIST.json` v2 at the same root. Never delete a spare-listed
  path. Never remove an entry without re-sign + ledger entry.
- NEVER INVENT a rebuild command, a cost, a path, or a fact. Read the
  existing build script / Makefile / README. If no exact command exists,
  use `UNKNOWN_NEEDS_USER` and flag it. An invented command fails the task.
- Quarantine dir is `~/workspace/quarantine/` (same btrfs filesystem as
  shared-target, so `mv` is atomic). NEVER literal `/quarantine` (wrong
  filesystem, overlay root). `SPARE_LIST.json`, its `.sha256` and `.sig`
  sidecars, and `DELETE_LEDGER.jsonl` live at the shared-target root:
  `/home/hatch/workspace/organelle/factory/shared-target/`.
- TEST TASKS: the DRIVER runs the real test commands and appends real
  output. You write the test scaffolding / doc with a
  `## Test output (driver-appended)` section header. NEVER paste test
  output yourself — invented output fails the task. If the environment
  cannot run a test (e.g. auditd not available in this VM), say so
  plainly in the doc; the driver records the BLOCKED result with evidence.
- auditd (Spec C): write the rules + scripts. Do NOT install auditd or
  restart system services in a task unless the task text explicitly says
  to test on this machine — install needs a snapshot + a phase-gate
  decision. Record honestly whether auditd is running here.
- Do NOT touch VanCan. Do NOT touch the tricycle GIS app. Do NOT touch
  pt-oracle decision logic. This batch is ONLY safe-free + audit +
  spare-list + snapshots + rebuild provenance.
- The driver re-signs `SPARE_LIST.json` after your change (sha + ed25519
  sig, key outside the repo). You write the JSON content only; never
  fabricate a `.sig` or `.sha256` sidecar.
- Bash: `set -euo pipefail`, `${VAR:?}` for every path var, never expand
  an empty var into `rm`. Python: pure functions, no delete logic in
  verify/validate files. Atomic writes (temp + rename), never `open(w)`.
- EDIT, DON'T REWRITE. When the target file already exists (its current
  content is appended below), preserve its shebang, header comments, and
  every existing function/section — add or change ONLY what this task
  requires. A rewrite that drops prior content fails the task even if
  your new part is correct. (The wrapper lost its `#!/usr/bin/env bash`
  shebang and its --help contract twice to full rewrites.)

## Fixed interfaces (the driver calls these EXACTLY — match them)

- `python3 safe-free/spare/verify_spare_list.py <list.json> <sha256-file> <sig-file>`
  — prints `ALLOW` or `DENY` + reason; exit 0 ALLOW, 1 DENY. Reads
  `SAFE_FREE_SPARE_LIST` env override (a test list path) when set.
- `python3 safe-free/ledger/append_ledger.py <ledger-file> <ACTION> <path> [--reason R] [--quarantine-id ID]`
  — appends one hash-chained entry; computes seq / prev_hash / entry_hash
  itself. ACTION is one of QUARANTINE, HARD_DELETE, SPARE_DENY,
  SPARE_VERIFY_FAIL, GAP_DECLARED, SNAPSHOT, REBUILD, RESTORE,
  SPARE_LIST_ADD, SPARE_LIST_REMOVE, SPARE_LIST_UPGRADE_V2.
- `python3 safe-free/ledger/verify_ledger.py <ledger-file>`
  — prints `OK` or `FAIL at <seq>`; exit 0 OK, 1 FAIL.
- `python3 safe-free/provenance/record_provenance.py <output.json> <source-commit> <toolchain> <inputs-hash> <output-hash> <rebuild-cmd>`
  — writes the provenance JSON + appends a REBUILD ledger entry.
- `python3 safe-free/provenance/verify_rebuild.py <provenance.json>`
  — prints `ALLOW` (hashes match) or `DENY`; exit 0 / 1.
- `bash safe-free/snapshot/snapshot.sh --window-id <id> [--root <path>]`
  (default root = shared-target) — snapshots live in
  `~/workspace/snapshots/<name>`; prints the snapshot path + which FS was
  used (zfs / btrfs / cp-a); appends a SNAPSHOT ledger entry.
- `bash safe-free/snapshot/restore-from-snapshot.sh <snapshot-path> <target-root>`
  — restores; prints RESTORE.
- `bash safe-free/ledger/backup-ledger.sh`
  — backs up DELETE_LEDGER.jsonl to `~/workspace/ledger-backup/` with a
  hash verify.
- `bash safe-free/dirty-tree/fetch-spare.sh`
  — fetches + verifies sha+sig; exit 0 OK, 1 DENY. Reads
  `SAFE_FREE_SPARE_LIST` env override for testing.
- `bash safe-free/dirty-tree/resume-driver.sh`
  — runs halt check + spare verify + auditd check + ledger verify; prints
  PASS/FAIL per check; exit 0 all pass, 1 any fail.
  `SAFE_FREE_FORCE_FAIL=1` forces one check to fail (for the resume test).
- The `safe-free` wrapper reads `SAFE_FREE_SPARE_LIST` env override for
  testing, and requires a snapshot of the same root from the last 24h
  before `--quarantine` / `--hard-delete` (else DENY "Run snapshot.sh
  first").

## Layout map (paths are relative to the programme repo root unless noted)

- `safe-free/wrapper/` — `safe-free` (executable, no extension),
  `SAFE_FREE_README.md`, `safe-free-alias.sh`, `QUARANTINE_README.md`.
- `safe-free/auditd/` — `50-safe-free.rules`, `install-auditd.sh`,
  `check-auditd.sh`, `ausearch-cheatsheet.md`.
- `safe-free/spare/` — `SPARE_LIST.schema.json`,
  `SPARE_LIST.example.json`, `verify_spare_list.py`,
  `SPARE_LIST_README.md`, `generate_sha.sh`, `verify_sha.sh`,
  `KEY_LOCATION.md`.
- `safe-free/ledger/` — `DELETE_LEDGER.schema.json`,
  `append_ledger.py`, `verify_ledger.py`, `GAP_DECLARED.md`,
  `LEDGER_RETENTION.md`, `LEDGER_README.md`, `backup-ledger.sh`.
- `safe-free/snapshot/` — `snapshot.sh`, `SNAPSHOT_README.md`,
  `restore-from-snapshot.sh`, `list-snapshots.sh`,
  `prune-snapshots.sh`, `WINDOW_RULE.md`.
- `safe-free/fs-protect/` — `chattr-protect.sh`,
  `chattr-unprotect.sh`, `permissions.md`, `mounts.md`.
- `safe-free/provenance/` — `PROVENANCE.md`,
  `record_provenance.py`, `provenance.schema.json`,
  `mongo-atlas-rebuild.md`, `REBUILD_COSTS.md`, `verify_rebuild.py`,
  `SLSA_NOTE.md`.
- `safe-free/dirty-tree/` — `DIRTY_TREE_RULE.md`, `fetch-spare.sh`,
  `WRITE_WINDOW_CHECKLIST.md`, `resume-driver.sh`, `ALLOWLIST.md`,
  `WRITE_WINDOW_LOG.md`.
- `safe-free/tests/` — test fixtures and test docs.
- Repo root docs: `SAFE_FREE_INCIDENT.md`, `SAFE_FREE_PERFECT.md`,
  `SAFE_FREE_TESTS.md`.
- Shared-target root (absolute):
  `/home/hatch/workspace/organelle/factory/shared-target/` —
  `SPARE_LIST.json`, `SPARE_LIST.json.sha256`, `SPARE_LIST.json.sig`,
  `DELETE_LEDGER.jsonl`.
- Quarantine: `/home/hatch/workspace/quarantine/` (created by tests;
  never inside the repo, never inside shared-target).

## How to finish

1. Make the change (one file if the task says one file; otherwise the
   smallest set the task names).
2. Run the check the task names (test command, grep, or manual verify).
   For test tasks, leave the output section for the driver — do not paste
   output you did not run.
3. End your reply with exactly one line: `ACCEPT: PASS` or
   `ACCEPT: FAIL: <reason>`. No other trailing text after that line.

## The task

