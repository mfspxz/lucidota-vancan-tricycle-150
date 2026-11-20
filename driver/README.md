# Safe-free driver — STAGING

Built Nov 20, 2026 while the VanCan A1 batch runs. Lives OUTSIDE the repo
until install, so it cannot pollute the VanCan driver's working tree.

## Files

- `run-tasks.sh` — sequential driver, adapted from the VanCan driver v2.2.
  Zen pre-flight + Hy4, else NIM fallback + `nim-apply.py`. Extra NIM root
  = shared-target root (SPARE_LIST.json + DELETE_LEDGER.jsonl live there).
  After checks pass, re-signs SPARE_LIST.json if sha/sig is stale
  (fail-closed). Commits spare-list files in the factory repo ONLY when
  no other files there are dirty. NO freeing logic anywhere.
- `checks.sh` — deterministic ACCEPT checks, 150 explicit cases + generic
  fallback. Test tasks verify the DRIVER-appended output in
  SAFE_FREE_TESTS.md (header + verdict), never executor-pasted output.
  Tasks whose verdict depends on auditd accept PASS or BLOCKED-with-evidence
  (075, 076, 086, 092, 109, 112, 142, 149) — the phase gate reviews those.
- `run-test.sh` — runs the REAL test commands for test tasks and appends
  real output to SAFE_FREE_TESTS.md. This is the honest-test machinery:
  the NIM executor cannot run commands, so without this, test output
  would be invented. Contains raw `rm -rf` ONLY in the spec's own chaos
  tests (146, 149) against /tmp dummies — the ban-list check exempts this
  file explicitly (documented in its header).
- `PROMPT-HEADER.md`, `PROMPT-HEADER-NIM.md` — locked rules, fixed CLI
  interfaces the driver calls exactly, layout map, output format.
- `nim-apply.py`, `zen-check.sh` — verbatim copies from the VanCan driver.

## Install (after the VanCan A1 batch completes — NOT before)

1. `cd ~/workspace/vancan-tricycle-150 && git checkout -b safe-free-protect`
2. `cp ~/workspace/user/files/safe-free-150-tasks_8_8qp2.md SAFE-FREE-TASKS-150.md`
3. `cp ~/workspace/safe-free-driver-staging/* driver/` (replaces the
   VanCan driver files ON THIS BRANCH ONLY — main keeps the VanCan driver)
4. `chmod +x driver/*.sh driver/*.py`
5. Sign the work order + driver files (`pl wsign`), verify sidecars.
6. `git add -A && git commit -m "safe-free: branch + driver + work order"`
7. `bash driver/run-tasks.sh 1 150` (or per-section batches with phase gates)

## Design decisions (recorded, not re-litigated)

- Quarantine = `~/workspace/quarantine/` (same btrfs fs as shared-target).
  Literal `/quarantine` is the wrong filesystem (overlay root).
- Snapshots live in `~/workspace/snapshots/`; ledger backups in
  `~/workspace/ledger-backup/`.
- SPARE_LIST.json signing uses `pl wsign` (ed25519, key outside repo).
  The driver re-signs after every task that touches it.
- Test tasks: executor writes scaffolding + section header; driver runs
  the real commands and appends real output. No executor-pasted output
  is ever accepted as test evidence.
- auditd almost certainly cannot run in this VM. Those tests record
  BLOCKED with evidence and the phase gate reviews them. Never fake a
  live auditd.
- Task 120 (mongo-atlas rebuild) is PREP ONLY. The real 31-min rebuild
  happens in the write window (checklist step 6), not inside a task.
- Task 121 accepts "rebuild pending" until the window rebuild runs.
