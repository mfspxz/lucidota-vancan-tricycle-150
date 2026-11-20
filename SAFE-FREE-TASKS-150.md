# SAFE-FREE — Protect Build Dirs From Deletion — 150 Tiny Tasks
# For Muse — do in order, do not skip, do not merge with other work

## LOCKED FACTS — READ FIRST, DO NOT RE-LITIGATE
1. Deleter is STILL UNKNOWN. Main chat checked. No proof.
2. 150-task driver script has ZERO freeing logic. Do NOT add freeing logic to driver.
3. Neither recorded freed set includes remediator build dir. No ledger entry names anyone for remediator loss.
4. Second loss surfaced: mongo-atlas build output gone too, UNRECORDED. Source intact.
5. Atlas ping binary needs 31-minute rebuild once writes come back. That is a measured cost, not a guess.
6. Signed spare list NOW sits at shared-target root, protecting: live bench dirs + remediator + mongo-atlas + OQ-1 rebuild paths. SHA + signature verified. That file is SOURCE OF TRUTH.
7. Spare-list mirror into driver repo WAITS on write window, DELIBERATELY. Uncommitted file would trip driver's dirty-tree halt on resume. Do NOT break dirty-tree halt to "fix" this.
8. Prime suspect is still freeing window, but record may be incomplete. Treat as OBSERVABILITY GAP, not as convicted freeing window.
9. Do NOT touch VanCan. Do NOT touch tricycle GIS app. Do NOT touch pt-oracle decision logic. This batch is ONLY safe-free + audit + spare-list + snapshots + rebuild provenance.
10. No hard delete ever in this system again without quarantine first. No exceptions.

## HOW TO WORK
- One task = one commit. Message: `safe-free: task NNN - <short>`.
- No task done unless ACCEPT passes.
- No LLM decides delete / allow. Only safe-free wrapper + signed spare-list + pure checks.
- All deletes go through safe-free. If it did not go through safe-free, it is an incident.
- Fail-closed: if spare-list signature fails, if auditd not running, if snapshot fails, if quarantine not writable -> DENY / HALT. Never proceed on missing protection.

---

## SPEC A — SPARE-LIST SCHEMA v2 (with rebuild-cost field) — IMPLEMENT EXACTLY

File: `<shared-target-root>/SPARE_LIST.json` — signed, source of truth.
Sidecar: `<shared-target-root>/SPARE_LIST.json.sha256`
Sidecar: `<shared-target-root>/SPARE_LIST.json.sig` (ed25519, key lives outside repo, never in repo)

```json
{
  "schema_version": 2,
  "updated_at": "2026-11-20T00:00:00Z",
  "updated_by": "zach",
  "entries": [
    {
      "path": "/shared-target/remediator/build",
      "kind": "build_output",
      "protection": "NEVER_FREE",
      "rebuild_cost_min": 9999,
      "rebuild_cost_class": "NEVER",
      "rebuild_cmd": "<exact command to rebuild, or NEVER>",
      "rebuild_inputs_hash": "<sha256 of source + toolchain, or UNKNOWN>",
      "output_hash": "<sha256 of build output, or UNKNOWN>",
      "owner": "remediator",
      "notes": "Live bench dependency. Do not free."
    },
    {
      "path": "/shared-target/mongo-atlas/build",
      "kind": "build_output",
      "protection": "NEVER_FREE",
      "rebuild_cost_min": 31,
      "rebuild_cost_class": "HIGH",
      "rebuild_cmd": "<exact command to rebuild atlas ping binary>",
      "rebuild_inputs_hash": "<sha256>",
      "output_hash": "<sha256>",
      "owner": "mongo-atlas",
      "notes": "Ping binary = 31 min rebuild. Source intact. Second loss was here."
    },
    {
      "path": "/shared-target/OQ-1/rebuild",
      "kind": "rebuild_path",
      "protection": "NEVER_FREE",
      "rebuild_cost_min": 9999,
      "rebuild_cost_class": "NEVER",
      "rebuild_cmd": "NEVER",
      "rebuild_inputs_hash": "UNKNOWN",
      "output_hash": "UNKNOWN",
      "owner": "OQ-1",
      "notes": "OQ-1 rebuild path. Do not free."
    },
    {
      "path": "/shared-target/live-bench/<name>",
      "kind": "live_bench",
      "protection": "NEVER_FREE",
      "rebuild_cost_min": 9999,
      "rebuild_cost_class": "NEVER",
      "rebuild_cmd": "NEVER",
      "rebuild_inputs_hash": "UNKNOWN",
      "output_hash": "UNKNOWN",
      "owner": "bench",
      "notes": "Live bench dir. Do not free."
    }
  ]
}
```

Rules:
- `protection` = ONLY `NEVER_FREE` or `QUARANTINE_ONLY`. No `FREE` value allowed in v2. If you want something freeable, it does NOT go in spare list — it goes in a separate `FREEABLE.json` with its own proof.
- `rebuild_cost_min` = integer minutes, measured, or 9999 for NEVER. Must be present. Missing = DENY.
- `rebuild_cost_class`: `LOW` = 0-9 min, `HIGH` = 10+ min, `NEVER` = INF / 9999. `HIGH` or `NEVER` = manual approval only, never auto-free.
- `rebuild_cmd` = exact command, copy-paste runnable, or `NEVER`. No "rebuild it" prose.
- Verification: `sha256sum -c SPARE_LIST.json.sha256` MUST pass + signature verify MUST pass. If either fails -> treat list as EMPTY + DENY ALL deletes. Fail-closed.
- No entry may be deleted from list without new signature + new sha + ledger entry `SPARE_LIST_REMOVE` with reason + approver.

## SPEC B — SAFE-FREE WRAPPER — ONLY ALLOWED DELETER

CLI contract — implement exactly:
```
safe-free --dry-run --list <path>...
safe-free --quarantine <path>...
safe-free --hard-delete --from-quarantine <quarantine-id>   # phase 2 only, after TTL + re-check
safe-free --verify-spare-list
safe-free --snapshot-check
```

Behavior:
- Step 0: Verify spare-list sha + signature. Fail -> exit 1, DENY, log `SPARE_VERIFY_FAIL`.
- Step 1: Resolve every path to absolute, canonical (realpath, no symlinks, no `..`). If path is `/`, `/*`, empty, unset, or resolves outside allowed root -> DENY, exit 1. Must use `${VAR:?}` + `set -u` + `set -euo pipefail`. Empty var = DENY, never `rm -rf /*`.
- Step 2: Check spare list. If path == spare entry OR path is inside spare entry OR spare entry is inside path -> DENY. Log `SPARE_DENY`.
- Step 3: Check rebuild-cost. If `NEVER` -> DENY. If `HIGH` -> require `--manual-approval <ticket>` + human confirm. No `--force` flag exists. Never add one.
- Step 4: Dry-run always first. Print: path, size, rebuild_cost_min, rebuild_cmd, spare check result. Require explicit `--confirm` for quarantine.
- Step 5: Quarantine = `mv <path> /quarantine/<YYYYMMDD_HHMMSS>_<name>_<short-sha>/`. Never `rm`. Never `rm -rf`. Verify `mv` succeeded + source gone + quarantine exists + hash matches. Log ledger entry.
- Step 6: Hard-delete (phase 2 only): only from quarantine, only after TTL (7 days default, 30 days if rebuild_cost_class=HIGH, NEVER if NEVER), only after re-check spare list + re-check no bench job references it. Then and only then `rm -rf` on quarantine path, with same var guards.
- Step 7: Every action appends to ledger (Spec D). No action without ledger entry.
- `rm`, `rm -rf`, `unlink`, `find ... -delete`, `git clean -fdx`, `docker system prune --volumes`, `docker builder prune -a` are BANNED outside safe-free. Grep must find 0 direct calls in driver + safe-free code except inside safe-free hard-delete phase 2, guarded.

## SPEC C — AUDITD RULES — WHO DELETED IT

File: `/etc/audit/rules.d/50-safe-free.rules` (or repo copy `auditd/50-safe-free.rules` + install script)
```
-w /shared-target/remediator -p wa -k protected_build
-w /shared-target/mongo-atlas -p wa -k protected_build
-w /shared-target/OQ-1 -p wa -k protected_build
-w /shared-target/live-bench -p wa -k protected_build
-w /shared-target/SPARE_LIST.json -p wa -k spare_list
-a always,exit -F arch=b64 -S unlink -S unlinkat -S rename -S renameat -F auid>=1000 -F auid!=4294967295 -k delete
-a always,exit -F arch=b64 -S unlink -S unlinkat -S rename -S renameat -F auid=0 -k delete_root
```
Query: `ausearch -k protected_build -ts recent` / `ausearch -k delete -f <path>`
Retention: audit logs must NOT be in same dir as protected builds. Ship to separate volume / file. If auditd not running -> safe-free DENYs.

## SPEC D — LEDGER — APPEND-ONLY, GAP-DECLARING

File: `<shared-target-root>/DELETE_LEDGER.jsonl` — one JSON per line, append-only, hash-chained.
Each line:
```json
{"ts":"...","seq":123,"prev_hash":"...","entry_hash":"...","actor_uid":1000,"actor_pid":1234,"actor_ppid":1233,"actor_cmd":"safe-free --quarantine ...","action":"QUARANTINE|HARD_DELETE|SPARE_DENY|SPARE_VERIFY_FAIL|GAP_DECLARED|SNAPSHOT|REBUILD","path":"...","hash_before":"...","hash_after":"...","quarantine_id":"...","reason":"...","window_id":"...","spare_list_sha":"..."}
```
- `entry_hash` = sha256(canonical JSON without entry_hash + prev_hash). Verify chain on every read. Break = GAP.
- If a deletion is discovered with no ledger entry, append `GAP_DECLARED` entry, do NOT backfill a fake QUARANTINE entry.
- Ledger file is append-only: `chattr +a` where available, or O_APPEND only in code. No edit, no truncate, no rewrite.

## SPEC E — SNAPSHOT + FS PROTECTION
- Before ANY freeing window: read-only snapshot of shared-target root (ZFS `zfs snapshot` / Btrfs `btrfs subvolume snapshot -r` / LVM thin snapshot / `cp -a` to separate volume if no CoW FS — document which one you used). Snapshot name: `safe-free-<YYYYMMDD_HHMMSS>-<window_id>`. Verify snapshot exists + readable before window opens. No snapshot = no window.
- Live bench dirs: `chattr +i` when not building, `chattr -i` only inside signed build window, re-apply `+i` after. Log every `+i` / `-i` to ledger.
- Quarantine dir: `/quarantine` on same filesystem as shared-target (so `mv` is atomic), separate from protected builds, NOT inside driver repo, NOT inside shared-target root.

---

- [ ] **001** Create branch `safe-free-protect` from current main. Do not work on main. Do not touch VanCan / tricycle branches.
- [ ] **002** Create file `SAFE_FREE_INCIDENT.md`. Header: Deleter UNKNOWN, 2 losses, no ledger entry names anyone.
- [ ] **003** In `SAFE_FREE_INCIDENT.md`: Loss 1 — remediator build dir, gone, not in either freed set, no ledger entry.
- [ ] **004** In `SAFE_FREE_INCIDENT.md`: Loss 2 — mongo-atlas build output, gone, UNRECORDED, source intact, ping binary = 31 min rebuild.
- [ ] **005** In `SAFE_FREE_INCIDENT.md`: Driver has ZERO freeing logic — state this explicitly, with grep proof `grep -R "rm -rf\|free" driver/ = 0 freeing calls`.
- [ ] **006** In `SAFE_FREE_INCIDENT.md`: Prime suspect = freeing window, but record may be incomplete. Write: OBSERVABILITY GAP, not convicted.
- [ ] **007** In `SAFE_FREE_INCIDENT.md`: Signed spare list at shared-target root protects live bench + remediator + mongo-atlas + OQ-1. SHA + signature verified.
- [ ] **008** In `SAFE_FREE_INCIDENT.md`: Spare-list mirror into driver repo WAITS on write window deliberately — uncommitted file would trip dirty-tree halt. Do NOT break halt.
- [ ] **009** In `SAFE_FREE_INCIDENT.md`: Add GAP_DECLARED entries for both losses — do NOT backfill fake QUARANTINE entries. Paste gap entries.
- [ ] **010** Create file `SAFE_FREE_PERFECT.md`. Define PERFECT: 0 unrecorded deletions, 0 hard deletes without quarantine, 0 spare-list bypasses, 0 ledger gaps undeclared, 100% deletes via safe-free.
- [ ] **011** In `SAFE_FREE_PERFECT.md`: Add rule: If deleter unknown again, incident stays OPEN. No "probably freeing window" close.
- [ ] **012** Create folder `safe-free/` with subfolders: `wrapper/`, `auditd/`, `spare/`, `ledger/`, `snapshot/`, `tests/`. List in README. No VanCan / tricycle code here.

### SPARE-LIST SCHEMA v2 (013-035)
- [ ] **013** Create `spare/SPARE_LIST.schema.json` — JSON Schema for Spec A. Require: schema_version=2, entries array, each entry has path, kind, protection, rebuild_cost_min, rebuild_cost_class, rebuild_cmd, rebuild_inputs_hash, output_hash, owner, notes. No optional fields for those 10.
- [ ] **014** In schema: `protection` enum = ONLY `["NEVER_FREE","QUARANTINE_ONLY"]`. No `FREE` allowed. Test that `FREE` fails validation.
- [ ] **015** In schema: `rebuild_cost_class` enum = `["LOW","HIGH","NEVER"]`. `rebuild_cost_min` = integer >=0. If class=NEVER then cost must be 9999. Test this.
- [ ] **016** In schema: `kind` enum = `["build_output","rebuild_path","live_bench","bench","source"]`. No other kind.
- [ ] **017** Create `spare/SPARE_LIST.example.json` — copy Spec A example, with real paths for remediator / mongo-atlas / OQ-1 / live-bench. Use placeholder `<shared-target-root>` replaced with real root, document real root in one line.
- [ ] **018** In example: remediator entry — protection NEVER_FREE, cost 9999, class NEVER, rebuild_cmd NEVER or exact command if known. Do NOT invent a rebuild command.
- [ ] **019** In example: mongo-atlas entry — protection NEVER_FREE, cost 31, class HIGH, rebuild_cmd = exact command to rebuild atlas ping binary (ask user / read existing build script, do NOT invent). If unknown, set `rebuild_cmd: UNKNOWN_NEEDS_USER` + flag.
- [ ] **020** In example: OQ-1 entry — protection NEVER_FREE, cost 9999, class NEVER, rebuild_cmd NEVER.
- [ ] **021** In example: live-bench entries — one entry per live bench dir, protection NEVER_FREE, cost 9999, class NEVER. List every live bench dir found on disk, none missing.
- [ ] **022** Create `spare/verify_spare_list.py` — pure function: load JSON, validate against schema, verify sha256 file, verify .sig file. Returns ALLOW/DENY + reason. No delete logic in this file.
- [ ] **023** In `verify_spare_list.py`: If sha mismatch -> DENY + log `SPARE_VERIFY_FAIL`. If sig mismatch -> DENY + same. If schema fail -> DENY. Fail-closed, no fallback.
- [ ] **024** In `verify_spare_list.py`: If any entry missing rebuild_cost_min -> DENY. If any entry missing rebuild_cmd -> DENY. No defaults.
- [ ] **025** Test verify: valid list + valid sha + valid sig = ALLOW. Paste output.
- [ ] **026** Test verify: tampered list (change one path char) + old sha = DENY. Paste output.
- [ ] **027** Test verify: valid list + wrong sig = DENY. Paste output.
- [ ] **028** Test verify: list with `protection: FREE` = DENY (schema). Paste output.
- [ ] **029** Test verify: list with missing rebuild_cost_min = DENY. Paste output.
- [ ] **030** Create `spare/SPARE_LIST_README.md` — how to add entry: 1) edit JSON, 2) recompute sha256, 3) re-sign, 4) append ledger `SPARE_LIST_ADD`, 5) verify. 5 steps only.
- [ ] **031** In README: how to remove entry: same 5 steps + ledger `SPARE_LIST_REMOVE` + reason + approver. No silent remove.
- [ ] **032** Create `spare/generate_sha.sh` — `sha256sum SPARE_LIST.json > SPARE_LIST.json.sha256`. One command. Test it.
- [ ] **033** Create `spare/verify_sha.sh` — `sha256sum -c SPARE_LIST.json.sha256`. Exit non-zero on mismatch. Test with tampered file = fail.
- [ ] **034** Document signing key location: key lives OUTSIDE repo, path in `spare/KEY_LOCATION.md` (not the key itself, never commit key). If key was ever in repo, rotate it + log.
- [ ] **035** Verify: current signed spare list at shared-target root validates against new schema v2. If it fails (e.g. missing rebuild_cost), upgrade it to v2 + re-sign + log `SPARE_LIST_UPGRADE_V2`. Do NOT downgrade schema to fit old list.

### SAFE-FREE WRAPPER (036-070)
- [ ] **036** Create `wrapper/safe-free` — executable, `#!/usr/bin/env bash`, starts with `set -euo pipefail`. No other shebang.
- [ ] **037** In `safe-free`: Implement `--help` — prints Spec B CLI contract verbatim. No hidden flags.
- [ ] **038** In `safe-free`: Implement `--verify-spare-list` — calls `verify_spare_list.py`, exits 0 on ALLOW, 1 on DENY. No delete in this path.
- [ ] **039** In `safe-free`: Implement `--dry-run --list <paths>` — prints table: path, size, rebuild_cost_min, rebuild_cost_class, rebuild_cmd, spare_check. No delete, no mv. Must work with spare verify fail = DENY + no table.
- [ ] **040** In `safe-free`: Implement canonicalization — `realpath -m` + check for empty / unset / `/` / `/*` / `..` escape. Use `${VAR:?}` for every path var. Empty var = DENY, exit 1, log.
- [ ] **041** In `safe-free`: Implement spare check — path == spare entry OR path inside spare entry OR spare entry inside path = DENY + log `SPARE_DENY`. Test all 3 cases.
- [ ] **042** In `safe-free`: Implement rebuild-cost gate — NEVER = DENY, HIGH = require `--manual-approval <ticket>` + interactive `read -p "type YES to confirm"`. No `--force` flag anywhere. Grep `--force` = 0 hits.
- [ ] **043** In `safe-free`: Implement `--quarantine <path>` — requires `--confirm` + dry-run already shown. If no `--confirm`, DENY + print dry-run first.
- [ ] **044** In `safe-free`: Quarantine = `mv <path> /quarantine/<YYYYMMDD_HHMMSS>_<name>_<short-sha>/`. No `rm`. Verify mv succeeded + source gone + dest exists + hash matches. If any check fails, HALT + log.
- [ ] **045** In `safe-free`: Quarantine dir = `/quarantine` on same filesystem as shared-target. Check with `df` — if different filesystem, DENY (mv would not be atomic). Log.
- [ ] **046** In `safe-free`: After quarantine, append ledger entry `QUARANTINE` with path, hash_before, quarantine_id, reason, window_id, spare_list_sha. No quarantine without ledger.
- [ ] **047** In `safe-free`: Implement `--hard-delete --from-quarantine <id>` — phase 2 only. Check TTL: 7 days default, 30 days if HIGH, NEVER if NEVER. If TTL not met, DENY.
- [ ] **048** In `safe-free`: Hard-delete phase 2 re-checks spare list + re-checks no bench job references quarantine path. If either fails, DENY. Log re-check.
- [ ] **049** In `safe-free`: Hard-delete uses guarded `rm -rf -- "$QUARANTINE_PATH"` ONLY after all checks + var guards + `test -n "$QUARANTINE_PATH" && test "$QUARANTINE_PATH" != "/"`. No other `rm` in codebase.
- [ ] **050** In `safe-free`: After hard-delete, append ledger `HARD_DELETE` with quarantine_id, hash_before, reason, approver. No hard-delete without ledger.
- [ ] **051** In `safe-free`: Ban list — grep entire repo for `rm -rf`, `find .* -delete`, `git clean -fdx`, `docker system prune`, `docker builder prune` outside safe-free. Must be 0 hits outside safe-free. Document grep command.
- [ ] **052** In `safe-free`: Add `set -u` test — run with unset BUILD_DIR / unset TARGET var, must DENY, must NOT expand to `/*`. This is the HN empty-var bug. Paste test output.
- [ ] **053** Test: `--dry-run` on remediator build dir = DENY (SPARE_DENY). Paste output.
- [ ] **054** Test: `--dry-run` on mongo-atlas build dir = DENY (SPARE_DENY, HIGH cost). Paste output.
- [ ] **055** Test: `--dry-run` on OQ-1 rebuild path = DENY. Paste output.
- [ ] **056** Test: `--dry-run` on live bench dir = DENY. Paste output.
- [ ] **057** Test: `--quarantine` on dummy dir `/tmp/safe-free-test-001` (not spare) with `--confirm` = moves to quarantine, ledger entry exists, source gone. Paste output.
- [ ] **058** Test: `--quarantine` on dummy dir WITHOUT `--confirm` = DENY, dir still exists. Paste output.
- [ ] **059** Test: `--quarantine` on spare dir with `--confirm` = DENY, dir still exists. Paste output.
- [ ] **060** Test: `--hard-delete` before TTL = DENY, quarantine still exists. Paste output.
- [ ] **061** Test: `--hard-delete` with fake quarantine_id = DENY. Paste output.
- [ ] **062** Test: `--verify-spare-list` with tampered list = DENY. Paste output.
- [ ] **063** Test: Run `safe-free --dry-run` twice on same input = identical output (except timestamp). Deterministic.
- [ ] **064** Create `wrapper/SAFE_FREE_README.md` — how to use safe-free in 3 commands: verify, dry-run, quarantine. No other deleter allowed.
- [ ] **065** In README: Write in BOLD: `NEVER use rm -rf directly. ALWAYS use safe-free. If you used rm, file incident + GAP_DECLARED.`
- [ ] **066** Create `wrapper/safe-free-alias.sh` — shell alias: `alias rm='echo "Use safe-free, not rm" && false'` for interactive shells only, NOT for scripts. Document that scripts must call safe-free explicitly.
- [ ] **067** Verify: No `rm -rf` in driver script. Grep driver/ = 0. If found, replace with safe-free call + log.
- [ ] **068** Verify: No `rm -rf` in CI / cron / Makefile / justfile. Grep all = 0 outside safe-free hard-delete. Fix any found.
- [ ] **069** Create `wrapper/QUARANTINE_README.md` — quarantine layout, TTL table: LOW=7d, HIGH=30d, NEVER=never. How to restore from quarantine: `mv /quarantine/<id>/ <original-path>` + ledger `RESTORE`.
- [ ] **070** Test restore: quarantine dummy dir, restore it via documented command, verify hash matches, ledger has RESTORE entry. Paste output.

### AUDITD + LEDGER (071-095)
- [ ] **071** Create `auditd/50-safe-free.rules` — exact Spec C rules. One rule per line. No extra rules.
- [ ] **072** Create `auditd/install-auditd.sh` — installs auditd, copies rules to `/etc/audit/rules.d/`, restarts auditd, verifies `auditctl -l` shows rules. Test on dev machine, do NOT run on prod without snapshot.
- [ ] **073** Create `auditd/check-auditd.sh` — checks auditd running + rules loaded. Exit 1 if not. safe-free calls this before any delete. If auditd down, safe-free DENYs.
- [ ] **074** Create `auditd/ausearch-cheatsheet.md` — 3 commands: `ausearch -k protected_build -ts recent`, `ausearch -k delete -f <path>`, `ausearch -k spare_list`. Test each on dummy delete.
- [ ] **075** Test auditd: create dummy file in protected test dir, delete via safe-free, `ausearch` shows uid, pid, ppid, cmd. Paste ausearch output.
- [ ] **076** Test auditd: delete dummy file via raw `rm` (bypassing safe-free) — ausearch still shows it. This proves auditd catches bypass. Paste output. File incident for bypass test.
- [ ] **077** Create `ledger/DELETE_LEDGER.schema.json` — Spec D schema: ts, seq, prev_hash, entry_hash, actor_uid, actor_pid, actor_ppid, actor_cmd, action, path, hash_before, hash_after, quarantine_id, reason, window_id, spare_list_sha. All required except quarantine_id (only for quarantine/hard-delete).
- [ ] **078** Create `ledger/append_ledger.py` — append-only: reads last line, computes prev_hash, computes entry_hash = sha256(canonical JSON), appends with O_APPEND. No edit, no truncate. Test append 3x, verify chain.
- [ ] **079** In `append_ledger.py`: If chain broken on read, log `LEDGER_CHAIN_BREAK` + DENY further deletes until manual review. Fail-closed.
- [ ] **080** Create `ledger/verify_ledger.py` — verifies full chain from line 1 to N. Returns OK or first broken seq. Test on good ledger = OK.
- [ ] **081** Test ledger: tamper one line (change one char), verify = FAIL at that seq. Paste output. Restore from snapshot / backup, do NOT edit ledger to hide break.
- [ ] **082** Create `ledger/GAP_DECLARED.md` — how to declare gap: append GAP_DECLARED entry with what is missing, when discovered, what was searched, why no entry exists. Never backfill fake entry.
- [ ] **083** Append GAP_DECLARED for remediator loss (if not already in ledger) — path, discovered date, searched freed sets, no entry found. Paste entry.
- [ ] **084** Append GAP_DECLARED for mongo-atlas loss — same format. Paste entry.
- [ ] **085** Create `ledger/LEDGER_RETENTION.md` — ledger lives on separate volume from protected builds, backed up daily, never in same dir as builds. Document path.
- [ ] **086** In `ledger/LEDGER_RETENTION.md`: `chattr +a` on ledger file where available (append-only). Test `echo hi >> ledger` works, `> ledger` fails. Paste test.
- [ ] **087** Wire safe-free to ledger: every safe-free action calls `append_ledger.py`. No safe-free action without ledger. Test: quarantine dummy -> ledger line exists with correct quarantine_id.
- [ ] **088** Wire spare-list changes to ledger: every spare add/remove/upgrade appends `SPARE_LIST_ADD` / `SPARE_LIST_REMOVE` / `SPARE_LIST_UPGRADE_V2`. Test one add.
- [ ] **089** Wire snapshot to ledger: every snapshot appends `SNAPSHOT` with snapshot name + path. Test one snapshot.
- [ ] **090** Wire rebuild to ledger: every rebuild appends `REBUILD` with path, rebuild_cmd, output_hash, inputs_hash. Test with dummy rebuild.
- [ ] **091** Create `ledger/LEDGER_README.md` — how to read ledger: `tail -f`, `verify_ledger.py`, `ausearch` cross-check. How to prove a delete went through safe-free: ledger entry + quarantine_id + ausearch match.
- [ ] **092** Test cross-check: quarantine dummy, then `ausearch -k protected_build` + ledger line + quarantine dir all match on pid + path + ts (within 60s). Paste cross-check.
- [ ] **093** Set ledger file permissions: `chmod 640`, owner root / builder, no world-write. Document.
- [ ] **094** Create `ledger/backup-ledger.sh` — daily backup to separate volume, verify backup hash == live hash. Test backup + verify.
- [ ] **095** Verify: `grep -R "DELETE_LEDGER" safe-free/ | wc -l` > 0, and no other code writes to ledger except `append_ledger.py`. Grep proof.

### SNAPSHOTS + FS PROTECTION (096-112)
- [ ] **096** Create `snapshot/snapshot.sh` — takes `--window-id <id>`, creates read-only snapshot of shared-target root, names it `safe-free-<YYYYMMDD_HHMMSS>-<window_id>`, verifies snapshot exists + readable, appends ledger SNAPSHOT. No snapshot = exit 1.
- [ ] **097** In `snapshot.sh`: Detect FS — if ZFS, use `zfs snapshot`; if Btrfs, use `btrfs subvolume snapshot -r`; if neither, use `cp -a` to separate volume + document "NO CoW FS — using cp -a". No silent fallback.
- [ ] **098** Create `snapshot/SNAPSHOT_README.md` — how to snapshot, how to restore from snapshot (`zfs rollback` / `btrfs subvolume snapshot <snap> <restore>` / `cp -a`), how to list snapshots. 3 commands.
- [ ] **099** Test snapshot: run `snapshot.sh --window-id TEST-001` on dummy dir, verify snapshot exists, modify dummy, restore from snapshot, verify hash matches. Paste output.
- [ ] **100** Wire safe-free: `--quarantine` and `--hard-delete` require snapshot from last 24h for same root, else DENY. If no snapshot, print "Run snapshot.sh first". Test DENY.
- [ ] **101** Wire freeing window: window script must call `snapshot.sh` BEFORE any free, verify snapshot, log window_id. No snapshot = no window. Document in `snapshot/WINDOW_RULE.md`.
- [ ] **102** Create `snapshot/restore-from-snapshot.sh` — takes snapshot name + path, restores one path, verifies hash, appends ledger RESTORE. Test on dummy.
- [ ] **103** Create `snapshot/list-snapshots.sh` — lists snapshots sorted newest first, with size + date. Test.
- [ ] **104** Create `snapshot/prune-snapshots.sh` — keeps last 7 snapshots, deletes older ONLY via safe-free hard-delete path (quarantine first). No direct `zfs destroy` outside safe-free. Test dry-run.
- [ ] **105** Document snapshot retention: keep 7 snapshots minimum, 30 days for HIGH-cost paths. Add to SNAPSHOT_README.
- [ ] **106** Create `fs-protect/chattr-protect.sh` — `chattr +i` on live bench dirs + spare list + ledger (ledger uses +a, not +i — document difference). Log every +i / -i to ledger.
- [ ] **107** In `chattr-protect.sh`: `+i` means immutable — no modify, no rename, no delete, even by root without removing +i first. Document this.
- [ ] **108** Create `fs-protect/chattr-unprotect.sh` — `chattr -i` ONLY inside signed build window, requires window_id + ledger entry `UNPROTECT` + re-protect after. No unprotect without window_id.
- [ ] **109** Test chattr: `+i` on dummy dir, try `rm -rf` dummy (should fail), try `mv` dummy (should fail), `chattr -i`, then safe-free quarantine works. Paste output.
- [ ] **110** Create `fs-protect/permissions.md` — build dirs owned by builder UID, freeing user is different UID, freeing user cannot delete builder-owned files. Document UIDs, `ls -ld` proof.
- [ ] **111** Create `fs-protect/mounts.md` — live bench dirs: read-only bind mount during freeing windows (`mount --bind -o ro`). Document mount / unmount commands + ledger entries.
- [ ] **112** Verify: live bench dirs are `+i` right now (or documented why not — e.g. build in progress). Paste `lsattr` output.

### REBUILD PROVENANCE (113-130)
- [ ] **113** Create `provenance/PROVENANCE.md` — every build output needs: source commit, toolchain version, inputs hash, output hash, rebuild_cmd, provenance file. No provenance = treat as UNVERIFIED, do not trust rebuild time claim.
- [ ] **114** Create `provenance/record_provenance.py` — takes path + rebuild_cmd, computes inputs_hash (hash of source tree + toolchain), output_hash (hash of build output), writes `<path>.provenance.json`, appends ledger REBUILD. Test on dummy.
- [ ] **115** In provenance file: fields = source_commit, toolchain, inputs_hash, output_hash, rebuild_cmd, rebuilt_at, builder. All required. Schema in `provenance/provenance.schema.json`.
- [ ] **116** For remediator: find exact rebuild command from existing build script / Makefile / README. Do NOT invent. If not found, set `rebuild_cmd: UNKNOWN_NEEDS_USER` + open TODO in provenance file.
- [ ] **117** For remediator: record inputs_hash + output_hash if build output still exists, else mark `output_hash: LOST` + GAP_DECLARED already exists. Do NOT fake hash.
- [ ] **118** For mongo-atlas: find exact rebuild command for atlas ping binary. Do NOT invent. If found, document it in `provenance/mongo-atlas-rebuild.md`.
- [ ] **119** For mongo-atlas: verify source intact — `git status` + `git log -1` + file list. Paste proof source intact.
- [ ] **120** For mongo-atlas: when writes come back, rebuild ping binary with provenance (31 min measured). Start timer, end timer, record actual minutes. Do NOT run rebuild until write window opens — this task is PREP ONLY, do not rebuild yet if writes are closed.
- [ ] **121** For mongo-atlas: after rebuild (when allowed), verify output_hash matches expected if known, else record new hash as new baseline + ledger REBUILD. Do NOT claim identical if hash differs.
- [ ] **122** For OQ-1: find rebuild path + rebuild command. If unknown, `UNKNOWN_NEEDS_USER`. Do NOT invent.
- [ ] **123** For live bench: document bench setup — how bench is built, what inputs, what outputs. If bench is not rebuildable, mark `rebuild_cost_class: NEVER` + `rebuild_cmd: NEVER`.
- [ ] **124** Create `provenance/REBUILD_COSTS.md` — table: path | cost_min | class | rebuild_cmd | provenance file. Must include remediator, mongo-atlas (31), OQ-1, live bench. No blank cost.
- [ ] **125** In REBUILD_COSTS: if cost is estimate, mark `ESTIMATE`. If measured, mark `MEASURED` + date + timer proof. mongo-atlas 31 = MEASURED (from user).
- [ ] **126** Create `provenance/verify_rebuild.py` — re-runs rebuild_cmd in dry-run / check mode, verifies inputs_hash still matches, verifies output_hash if present. Returns ALLOW/DENY. Test on dummy.
- [ ] **127** Test reproducible build: rebuild dummy twice, hashes must match (bit-for-bit) OR document why not reproducible (timestamps, etc.) + fix to make reproducible (SOURCE_DATE_EPOCH, etc.). Paste both hashes.
- [ ] **128** Create `provenance/SLSA_NOTE.md` — one paragraph: SLSA provenance = verifiable metadata of how artifact was built. Link to SLSA spec. No implementation beyond provenance JSON in this batch.
- [ ] **129** Verify: every spare-list entry has matching provenance file OR `UNKNOWN` flag + TODO. No entry without either.
- [ ] **130** Verify: spare-list rebuild_cost_min matches REBUILD_COSTS.md. If mismatch, fix spare list + re-sign + ledger SPARE_LIST_UPGRADE. No silent mismatch.

### DIRTY-TREE HALT + WRITE-WINDOW RESUME (131-144)
- [ ] **131** Create `dirty-tree/DIRTY_TREE_RULE.md` — driver halt: if `git status --porcelain` != empty, driver HALTS. No exceptions. Uncommitted spare-list mirror would trip halt. Document this.
- [ ] **132** In DIRTY_TREE_RULE: spare-list mirror must NOT be uncommitted file in driver repo. List 3 allowed ways: 1) separate repo, 2) git worktree, 3) read-only mount / fetch at runtime. Pick ONE, document which.
- [ ] **133** Implement chosen mirror: if worktree, create `git worktree add ../spare-list-mirror <branch>` + script `dirty-tree/fetch-spare.sh` that fetches + verifies signature, never leaves dirty file in driver repo. Test fetch.
- [ ] **134** In `fetch-spare.sh`: verify sha + sig after fetch, exit 1 on fail, do NOT copy unverified list into driver repo. Test tampered fetch = DENY.
- [ ] **135** Test dirty-tree halt: create dummy uncommitted file in driver repo, run driver halt check, confirm HALT. Remove dummy, confirm PASS. Paste both.
- [ ] **136** Test mirror: run `fetch-spare.sh`, confirm driver repo still clean (`git status --porcelain` = empty), confirm spare list available at fetched path, confirm signature valid. Paste.
- [ ] **137** Create `dirty-tree/WRITE_WINDOW_CHECKLIST.md` — when writes come back, in order: 1) snapshot, 2) auditd check, 3) spare verify, 4) ledger verify, 5) quarantine dir check, 6) rebuild mongo-atlas (31 min), 7) rebuild remediator, 8) verify all spare paths exist. Do NOT reorder.
- [ ] **138** In checklist: before any rebuild, verify spare list + ledger chain + auditd running. If any fails, HALT, do NOT rebuild. Fail-closed.
- [ ] **139** Create `dirty-tree/resume-driver.sh` — runs halt check + spare verify + auditd check + ledger verify, prints PASS/FAIL per check, exits 1 if any FAIL. Driver calls this on resume. Test with one check forced FAIL = exit 1.
- [ ] **140** Document write-window: mirror into driver repo WAITS on write window deliberately. Write in BOLD in WRITE_WINDOW_CHECKLIST: `DO NOT commit spare list into driver repo to "fix" halt. Use worktree / fetch.`
- [ ] **141** Create `dirty-tree/ALLOWLIST.md` — if driver halt has allowlist, list ONLY files that may be dirty without halt. Spare list is NOT on allowlist. Document allowlist file + reason per entry. If no allowlist, write `NO ALLOWLIST — halt on any dirty file`.
- [ ] **142** Test resume: simulate write window open — run `resume-driver.sh`, confirm all checks PASS, confirm driver can resume. Paste output.
- [ ] **143** Test resume fail: break one check (e.g. tamper spare sha), run `resume-driver.sh`, confirm HALT + no driver resume. Restore spare, confirm PASS again. Paste both.
- [ ] **144** Create `dirty-tree/WRITE_WINDOW_LOG.md` — template: window_id, opened_at, closed_at, snapshot name, spare_list_sha, ledger seq start/end, rebuilds done, deletes done (must be 0 unless via safe-free). Fill for next window when it opens.

### FINAL VERIFICATION + CHAOS + CLOSE (145-150)
- [ ] **145** Run all tests: `verify_spare_list.py` + `verify_ledger.py` + safe-free dry-run tests + auditd check + snapshot test. Paste all outputs into `SAFE_FREE_TESTS.md`. All must pass.
- [ ] **146** Chaos test 1: Try to `rm -rf` a spare dir directly (dummy copy, NOT real spare) — must FAIL if `+i` or DENY if via safe-free. Paste proof. Do NOT test on real spare dir.
- [ ] **147** Chaos test 2: Try to free with empty var `TARGET="" safe-free --quarantine "$TARGET"` — must DENY, must NOT expand to `/*`. Paste proof.
- [ ] **148** Chaos test 3: Try to free with unset var — must DENY via `set -u`. Paste proof.
- [ ] **149** Chaos test 4: Delete dummy file via raw `rm` bypassing safe-free — auditd must show it + ledger must have GAP_DECLARED after discovery. Paste ausearch + gap entry. This proves bypass is detectable.
- [ ] **150** Write final 1-paragraph summary at top of `SAFE_FREE_INCIDENT.md`: incident status (OPEN until auditd + safe-free + snapshot live for 7 days with 0 unrecorded deletes), rebuilds done (mongo-atlas 31 min + remediator), gaps declared (2), spare list v2 live, safe-free is ONLY deleter. Then stop. Do NOT touch VanCan. Do NOT touch tricycle GIS. Do NOT touch pt-oracle.

---

## DONE = ALL 150 CHECKED + 0 UNRECORDED DELETES + SAFE-FREE IS ONLY DELETER + SPARE LIST v2 VERIFIED + AUDITD LIVE + SNAPSHOT BEFORE ANY FREE + 2 GAPS DECLARED + DIRTY-TREE HALT INTACT
