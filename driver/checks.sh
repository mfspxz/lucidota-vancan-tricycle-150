#!/bin/bash
# checks.sh — deterministic ACCEPT checks for the safe-free 150-task work order.
# Usage: bash driver/checks.sh NNN   (run from the programme repo root,
# on branch safe-free-protect)
# Exit 0 = ACCEPT PASS, 1 = FAIL (reason on stdout).
# Rule: a task is NOT done unless this passes. No LLM self-grading counts.
# Test tasks: the driver (run-test.sh) runs the REAL commands and appends
# real output to SAFE_FREE_TESTS.md under "## Task NNN" headers. Checks
# for test tasks verify the driver's marker + verdict are present. An
# executor-pasted "output" without the driver marker FAILS.
set -u
N="$1"
TASKS="SAFE-FREE-TASKS-150.md"
SHARED=~/workspace/organelle/factory/shared-target
QUAR=~/workspace/quarantine
INC=SAFE_FREE_INCIDENT.md
PERF=SAFE_FREE_PERFECT.md
TESTS=SAFE_FREE_TESTS.md

fail() { echo "FAIL task $N: $1"; exit 1; }
need_file() { [ -f "$1" ] || fail "missing file: $1"; }
need_dir() { [ -d "$1" ] || fail "missing dir: $1"; }
need_grep() { grep -qi -- "$2" "$1" 2>/dev/null || fail "missing '$2' in $1"; }
need_grep_cs() { grep -q -- "$2" "$1" 2>/dev/null || fail "missing '$2' in $1"; }
zero_grep() { local c; c=$(grep -ri -- "$2" "$1" 2>/dev/null | wc -l); [ "$c" = "0" ] || fail "$c forbidden hits for '$2' in $1"; }
need_count() { local c; c=$(grep -c -- "$2" "$1" 2>/dev/null); [ "$c" -ge "$3" ] || fail "only $c hits for '$2' in $1 (need >= $3)"; }
valid_json() { python3 -m json.tool "$1" >/dev/null 2>&1 || fail "invalid JSON: $1"; }
task_text() { grep "^\- \[ \] \*\*$N\*\*" "$TASKS" | head -1; }
# need_test <task> <verdict>: driver-appended real output for a test task.
need_test() { # $1=task $2=verdict — RESULT must sit inside the DRIVER's own
  # section (## Task NNN — ... or ## Task NNN (retry) — ...), never in
  # executor prose. Task 025's executor pasted a fake RESULT: ALLOW while
  # the driver's real test FAILED — the old unscoped grep passed it.
  grep -q "^## Task $1\( (retry)\)\? —" "$TESTS" || fail "missing driver section for task $1"
  awk -v n="$1" -v v="$2" '
    /^## Task / { in_section = ($0 ~ "^## Task " n "( \\(retry\\))? —") }
    in_section && $0 == "RESULT: " v { found = 1 }
    END { exit(found ? 0 : 1) }' "$TESTS" || fail "missing RESULT: $2 in driver section for task $1"
}
need_exec() { [ -x "$1" ] || fail "not executable: $1"; }

case "$N" in
  001) [ "$(git branch --show-current)" = "safe-free-protect" ] || fail "not on branch safe-free-protect"; need_file "$TASKS";;
  002) need_file "$INC"; need_grep "$INC" "Deleter"; need_grep "$INC" "UNKNOWN";;
  003) need_grep "$INC" "remediator"; need_grep "$INC" "no ledger entry";;
  004) need_grep "$INC" "mongo-atlas"; need_grep "$INC" "31"; need_grep "$INC" "UNRECORDED";;
  005) need_grep "$INC" "ZERO freeing logic"; need_grep "$INC" "grep";;
  006) need_grep "$INC" "OBSERVABILITY GAP"; need_grep "$INC" "not convicted";;
  007) need_grep "$INC" "spare list"; need_grep "$INC" "verified";;
  008) need_grep "$INC" "write window"; need_grep "$INC" "dirty-tree";;
  009) need_count "$INC" "GAP_DECLARED" 2;;
  010) need_file "$PERF"; need_grep "$PERF" "0 unrecorded deletions"; need_grep "$PERF" "100%";;
  011) need_grep "$PERF" "OPEN"; need_grep "$PERF" "probably freeing window";;
  012) for d in wrapper auditd spare ledger snapshot tests; do need_dir "safe-free/$d"; done; need_file safe-free/README.md;;
  013) need_file safe-free/spare/SPARE_LIST.schema.json; valid_json safe-free/spare/SPARE_LIST.schema.json; need_grep safe-free/spare/SPARE_LIST.schema.json "schema_version"; need_grep safe-free/spare/SPARE_LIST.schema.json "rebuild_cost_min"; need_grep safe-free/spare/SPARE_LIST.schema.json "rebuild_cmd";;
  014) need_grep safe-free/spare/SPARE_LIST.schema.json "NEVER_FREE"; need_grep safe-free/spare/SPARE_LIST.schema.json "QUARANTINE_ONLY"; need_test 014 "DENY";;
  015) need_grep safe-free/spare/SPARE_LIST.schema.json '"LOW"'; need_grep safe-free/spare/SPARE_LIST.schema.json '"HIGH"'; need_grep safe-free/spare/SPARE_LIST.schema.json '"NEVER"'; need_test 015 "DENY";;
  016) need_grep safe-free/spare/SPARE_LIST.schema.json "build_output"; need_grep safe-free/spare/SPARE_LIST.schema.json "live_bench"; need_grep safe-free/spare/SPARE_LIST.schema.json "rebuild_path";;
  017) need_file safe-free/spare/SPARE_LIST.example.json; valid_json safe-free/spare/SPARE_LIST.example.json; need_grep safe-free/spare/SPARE_LIST.example.json "organelle/factory/shared-target";;
  018) need_grep safe-free/spare/SPARE_LIST.example.json "remediator"; need_grep safe-free/spare/SPARE_LIST.example.json "9999";;
  019) need_grep safe-free/spare/SPARE_LIST.example.json "mongo-atlas"; need_grep safe-free/spare/SPARE_LIST.example.json "31"; need_grep safe-free/spare/SPARE_LIST.example.json "rebuild_cmd"; zero_grep safe-free/spare/SPARE_LIST.example.json "rebuild it";;
  020) need_grep safe-free/spare/SPARE_LIST.example.json "OQ-1"; need_grep safe-free/spare/SPARE_LIST.example.json "9999";;
  021) for b in fed-tools losttech-w2-j1-bench losttech-w4-j2 losttech-w6-bench; do need_grep safe-free/spare/SPARE_LIST.example.json "$b"; done;;
  022) need_file safe-free/spare/verify_spare_list.py; need_grep safe-free/spare/verify_spare_list.py "ALLOW"; need_grep safe-free/spare/verify_spare_list.py "DENY"; zero_grep safe-free/spare/verify_spare_list.py "os.remove\|os.unlink\|shutil.rmtree\|rm -rf";;
  023) need_grep safe-free/spare/verify_spare_list.py "SPARE_VERIFY_FAIL";;
  024) need_grep safe-free/spare/verify_spare_list.py "rebuild_cost_min"; need_grep safe-free/spare/verify_spare_list.py "rebuild_cmd";;
  025) need_test 025 "ALLOW";;
  026) need_test 026 "DENY";;
  027) need_test 027 "DENY";;
  028) need_test 028 "DENY";;
  029) need_test 029 "DENY";;
  030) need_file safe-free/spare/SPARE_LIST_README.md; need_grep safe-free/spare/SPARE_LIST_README.md "re-sign"; need_grep safe-free/spare/SPARE_LIST_README.md "SPARE_LIST_ADD";;
  031) need_grep safe-free/spare/SPARE_LIST_README.md "SPARE_LIST_REMOVE"; need_grep safe-free/spare/SPARE_LIST_README.md "approver";;
  032) need_file safe-free/spare/generate_sha.sh; need_grep safe-free/spare/generate_sha.sh "sha256sum"; need_exec safe-free/spare/generate_sha.sh;;
  033) need_file safe-free/spare/verify_sha.sh; need_grep safe-free/spare/verify_sha.sh "sha256sum -c"; need_test 033 "DENY";;
  034) need_file safe-free/spare/KEY_LOCATION.md; need_grep safe-free/spare/KEY_LOCATION.md "OUTSIDE";;
  035) need_file "$SHARED/SPARE_LIST.json"; valid_json "$SHARED/SPARE_LIST.json"; need_grep "$SHARED/SPARE_LIST.json" '"schema_version": 2'; need_grep "$SHARED/SPARE_LIST.json" "rebuild_cost_min";;
  036) need_file safe-free/wrapper/safe-free; need_exec safe-free/wrapper/safe-free; need_grep_cs safe-free/wrapper/safe-free "#!/usr/bin/env bash"; need_grep safe-free/wrapper/safe-free "set -euo pipefail";;
  037) need_grep safe-free/wrapper/safe-free "\-\-help"; need_grep safe-free/wrapper/safe-free "verify-spare-list";;
  038) need_grep safe-free/wrapper/safe-free "verify_spare_list";;
  039) need_grep safe-free/wrapper/safe-free "dry-run"; need_grep safe-free/wrapper/safe-free "rebuild_cost";;
  040) need_grep safe-free/wrapper/safe-free "realpath"; need_grep_cs safe-free/wrapper/safe-free ":?}";;
  041) need_grep safe-free/wrapper/safe-free "SPARE_DENY";;
  042) need_grep safe-free/wrapper/safe-free "manual-approval"; need_grep safe-free/wrapper/safe-free "type YES"; zero_grep safe-free/wrapper/safe-free "\-\-force";;
  043) need_grep safe-free/wrapper/safe-free "confirm";;
  044) need_grep safe-free/wrapper/safe-free "workspace/quarantine"; zero_grep safe-free/wrapper/safe-free '"/quarantine';;
  045) need_grep safe-free/wrapper/safe-free "df";;
  046) need_grep safe-free/wrapper/safe-free "QUARANTINE";;
  047) need_grep safe-free/wrapper/safe-free "hard-delete"; need_grep safe-free/wrapper/safe-free "TTL";;
  048) need_grep safe-free/wrapper/safe-free "re-check";;
  049) need_grep_cs safe-free/wrapper/safe-free 'rm -rf -- '; need_grep safe-free/wrapper/safe-free "QUARANTINE_PATH";;
  050) need_grep safe-free/wrapper/safe-free "HARD_DELETE";;
  051) c=$(grep -r --include="*.sh" --include="*.py" -E "rm -rf|find .* -delete|git clean -fdx|docker system prune|docker builder prune" . --exclude-dir=.git 2>/dev/null | grep -v "safe-free/wrapper/safe-free" | grep -v "driver/run-test.sh" | grep -v "driver/checks.sh" | wc -l); [ "$c" = "0" ] || fail "$c banned delete calls outside safe-free wrapper (run-test.sh chaos harness exempt, documented)";;
  # 051/067 exclude driver/checks.sh itself: this file necessarily
  # contains the banned patterns as grep patterns / expected strings
  # (022 zero_grep, 065 README string, 068 pattern) — those are
  # mentions, not delete calls. Documented in
  # safe-free/tests/ban_list_audit.md.
  052) need_test 052 "DENY";;
  053) need_test 053 "DENY";;
  054) need_test 054 "DENY";;
  055) need_test 055 "DENY";;
  056) need_test 056 "DENY";;
  057) need_test 057 "PASS";;
  058) need_test 058 "DENY";;
  059) need_test 059 "DENY";;
  060) need_test 060 "DENY";;
  061) need_test 061 "DENY";;
  062) need_test 062 "DENY";;
  063) need_test 063 "PASS";;
  064) need_file safe-free/wrapper/SAFE_FREE_README.md; need_grep safe-free/wrapper/SAFE_FREE_README.md "verify"; need_grep safe-free/wrapper/SAFE_FREE_README.md "dry-run"; need_grep safe-free/wrapper/SAFE_FREE_README.md "quarantine";;
  065) need_grep_cs safe-free/wrapper/SAFE_FREE_README.md "NEVER use rm -rf directly";;
  066) need_file safe-free/wrapper/safe-free-alias.sh; need_grep safe-free/wrapper/safe-free-alias.sh "alias rm";;
  067) c=$(grep -r --include="*.sh" -E "rm -rf" driver/ 2>/dev/null | grep -v "driver/run-test.sh" | grep -v "driver/checks.sh" | wc -l); [ "$c" = "0" ] || fail "$c rm -rf hits in driver/ (run-test.sh chaos harness exempt)";;
  068) c=$(grep -r -E "rm -rf|git clean -fdx|docker system prune|docker builder prune" Makefile justfile .github cron.d 2>/dev/null | wc -l); [ "$c" = "0" ] || fail "$c banned delete calls in CI/cron/Makefile";;
  069) need_file safe-free/wrapper/QUARANTINE_README.md; need_grep safe-free/wrapper/QUARANTINE_README.md "7d"; need_grep safe-free/wrapper/QUARANTINE_README.md "30d"; need_grep safe-free/wrapper/QUARANTINE_README.md "RESTORE";;
  070) need_test 070 "PASS";;
  071) need_file safe-free/auditd/50-safe-free.rules; need_grep safe-free/auditd/50-safe-free.rules "protected_build"; need_grep safe-free/auditd/50-safe-free.rules "spare_list";;
  072) need_file safe-free/auditd/install-auditd.sh; need_grep safe-free/auditd/install-auditd.sh "auditctl -l";;
  073) need_file safe-free/auditd/check-auditd.sh; need_grep safe-free/auditd/check-auditd.sh "auditd";;
  074) need_file safe-free/auditd/ausearch-cheatsheet.md; need_grep safe-free/auditd/ausearch-cheatsheet.md "ausearch -k protected_build"; need_grep safe-free/auditd/ausearch-cheatsheet.md "ausearch -k delete";;
  075) awk '/## Task 075/{f=1} /## Task [0-9]/{if($0!~/## Task 075/)f=0} f' "$TESTS" | grep -q "RESULT: PASS\|RESULT: BLOCKED" || fail "task 075: no PASS/BLOCKED verdict in its test section (auditd may be unavailable — BLOCKED with evidence is acceptable)";;
  076) awk '/## Task 076/{f=1} /## Task [0-9]/{if($0!~/## Task 076/)f=0} f' "$TESTS" | grep -q "RESULT: PASS\|RESULT: BLOCKED" || fail "task 076: no PASS/BLOCKED verdict in its test section";;
  077) need_file safe-free/ledger/DELETE_LEDGER.schema.json; valid_json safe-free/ledger/DELETE_LEDGER.schema.json; need_grep safe-free/ledger/DELETE_LEDGER.schema.json "entry_hash"; need_grep safe-free/ledger/DELETE_LEDGER.schema.json "prev_hash";;
  078) need_file safe-free/ledger/append_ledger.py; need_grep safe-free/ledger/append_ledger.py "O_APPEND"; need_grep safe-free/ledger/append_ledger.py "entry_hash"; need_test 078 "PASS";;
  079) need_grep safe-free/ledger/append_ledger.py "LEDGER_CHAIN_BREAK";;
  080) need_file safe-free/ledger/verify_ledger.py; need_grep safe-free/ledger/verify_ledger.py "OK"; need_test 080 "PASS";;
  081) need_test 081 "FAIL";;
  082) need_file safe-free/ledger/GAP_DECLARED.md; need_grep safe-free/ledger/GAP_DECLARED.md "GAP_DECLARED"; need_grep safe-free/ledger/GAP_DECLARED.md "backfill";;
  083) need_file "$SHARED/DELETE_LEDGER.jsonl"; need_grep "$SHARED/DELETE_LEDGER.jsonl" "GAP_DECLARED"; need_grep "$SHARED/DELETE_LEDGER.jsonl" "remediator";;
  084) need_grep "$SHARED/DELETE_LEDGER.jsonl" "mongo-atlas"; need_count "$SHARED/DELETE_LEDGER.jsonl" "GAP_DECLARED" 2;;
  085) need_file safe-free/ledger/LEDGER_RETENTION.md; need_grep safe-free/ledger/LEDGER_RETENTION.md "separate volume";;
  086) need_grep safe-free/ledger/LEDGER_RETENTION.md "chattr +a"; awk '/## Task 086/{f=1} /## Task [0-9]/{if($0!~/## Task 086/)f=0} f' "$TESTS" | grep -q "RESULT: PASS\|RESULT: BLOCKED" || fail "task 086: no PASS/BLOCKED verdict in its test section";;
  087) need_grep safe-free/wrapper/safe-free "append_ledger"; need_test 087 "PASS";;
  088) need_grep safe-free/ledger/append_ledger.py "SPARE_LIST_ADD"; need_test 088 "PASS";;
  089) need_grep safe-free/snapshot/snapshot.sh "SNAPSHOT"; need_test 089 "PASS";;
  090) need_grep safe-free/provenance/record_provenance.py "REBUILD"; need_test 090 "PASS";;
  091) need_file safe-free/ledger/LEDGER_README.md; need_grep safe-free/ledger/LEDGER_README.md "verify_ledger";;
  092) awk '/## Task 092/{f=1} /## Task [0-9]/{if($0!~/## Task 092/)f=0} f' "$TESTS" | grep -q "RESULT: PASS\|RESULT: BLOCKED" || fail "task 092: no PASS/BLOCKED verdict in its test section";;
  093) need_grep safe-free/ledger/LEDGER_RETENTION.md "640";;
  094) need_file safe-free/ledger/backup-ledger.sh; need_grep safe-free/ledger/backup-ledger.sh "backup"; need_test 094 "PASS";;
  095) c=$(grep -r "DELETE_LEDGER" safe-free/ 2>/dev/null | wc -l); [ "$c" -gt 0 ] || fail "no DELETE_LEDGER references in safe-free/"; need_grep safe-free/ledger/append_ledger.py "DELETE_LEDGER";;
  096) need_file safe-free/snapshot/snapshot.sh; need_grep safe-free/snapshot/snapshot.sh "safe-free-"; need_grep safe-free/snapshot/snapshot.sh "window";;
  097) need_grep safe-free/snapshot/snapshot.sh "zfs snapshot"; need_grep safe-free/snapshot/snapshot.sh "btrfs subvolume snapshot"; need_grep safe-free/snapshot/snapshot.sh "cp -a";;
  098) need_file safe-free/snapshot/SNAPSHOT_README.md; need_grep safe-free/snapshot/SNAPSHOT_README.md "restore"; need_grep safe-free/snapshot/SNAPSHOT_README.md "rollback";;
  099) awk '/## Task 099/{f=1} /## Task [0-9]/{if($0!~/## Task 099/)f=0} f' "$TESTS" | grep -q "RESULT: PASS\|RESULT: BLOCKED" || fail "task 099: no PASS/BLOCKED verdict in its test section";;
  100) need_grep safe-free/wrapper/safe-free "snapshot"; need_test 100 "DENY";;
  101) need_file safe-free/snapshot/WINDOW_RULE.md; need_grep safe-free/snapshot/WINDOW_RULE.md "No snapshot";;
  102) need_file safe-free/snapshot/restore-from-snapshot.sh; need_grep safe-free/snapshot/restore-from-snapshot.sh "RESTORE"; need_test 102 "PASS";;
  103) need_file safe-free/snapshot/list-snapshots.sh; need_grep safe-free/snapshot/list-snapshots.sh "sort";;
  104) need_file safe-free/snapshot/prune-snapshots.sh; need_grep safe-free/snapshot/prune-snapshots.sh "7"; need_test 104 "PASS";;
  105) need_grep safe-free/snapshot/SNAPSHOT_README.md "7 snapshots"; need_grep safe-free/snapshot/SNAPSHOT_README.md "30 days";;
  106) need_file safe-free/fs-protect/chattr-protect.sh; need_grep safe-free/fs-protect/chattr-protect.sh "chattr +i"; need_grep safe-free/fs-protect/chattr-protect.sh "chattr +a";;
  107) need_grep safe-free/fs-protect/chattr-protect.sh "immutable";;
  108) need_file safe-free/fs-protect/chattr-unprotect.sh; need_grep safe-free/fs-protect/chattr-unprotect.sh "window_id"; need_grep safe-free/fs-protect/chattr-unprotect.sh "UNPROTECT";;
  109) awk '/## Task 109/{f=1} /## Task [0-9]/{if($0!~/## Task 109/)f=0} f' "$TESTS" | grep -q "RESULT: PASS\|RESULT: BLOCKED" || fail "task 109: no PASS/BLOCKED verdict in its test section";;
  110) need_file safe-free/fs-protect/permissions.md; need_grep safe-free/fs-protect/permissions.md "UID";;
  111) need_file safe-free/fs-protect/mounts.md; need_grep safe-free/fs-protect/mounts.md "bind";;
  112) awk '/## Task 112/{f=1} /## Task [0-9]/{if($0!~/## Task 112/)f=0} f' "$TESTS" | grep -q "RESULT: PASS\|RESULT: BLOCKED" || fail "task 112: no PASS/BLOCKED verdict in its test section";;
  113) need_file safe-free/provenance/PROVENANCE.md; need_grep safe-free/provenance/PROVENANCE.md "source commit"; need_grep safe-free/provenance/PROVENANCE.md "output_hash";;
  114) need_file safe-free/provenance/record_provenance.py; need_grep safe-free/provenance/record_provenance.py "inputs_hash"; need_grep safe-free/provenance/record_provenance.py "output_hash"; need_test 114 "PASS";;
  115) need_file safe-free/provenance/provenance.schema.json; valid_json safe-free/provenance/provenance.schema.json; need_grep safe-free/provenance/provenance.schema.json "source_commit"; need_grep safe-free/provenance/provenance.schema.json "toolchain";;
  116) need_file safe-free/provenance/remediator-rebuild.md; need_grep safe-free/provenance/remediator-rebuild.md "rebuild_cmd";;
  117) need_file safe-free/provenance/remediator.provenance.json; valid_json safe-free/provenance/remediator.provenance.json; need_grep safe-free/provenance/remediator.provenance.json "output_hash"; grep -Eq '"output_hash": "[a-f0-9]{64}"' safe-free/provenance/remediator.provenance.json || fail "task 117: output_hash is not a 64-hex hash — the build output EXISTS (445M, rebuilt Nov 20), so LOST is wrong; the old check forced LOST unconditionally (fixed at the 117 repair, see commit)";;
  # NOTE (117 repair): the original 117 check grepped for "LOST"
  # unconditionally, but the task text is conditional ("if build
  # output still exists, else LOST") and the output DOES exist —
  # the check forced a false LOST into the JSON. Fixed to require
  # a real 64-hex hash.
  118) need_file safe-free/provenance/mongo-atlas-rebuild.md; need_grep safe-free/provenance/mongo-atlas-rebuild.md "rebuild_cmd";;
  119) need_grep safe-free/provenance/mongo-atlas-rebuild.md "git log"; need_grep safe-free/provenance/mongo-atlas-rebuild.md "intact";;
  120) need_grep safe-free/provenance/mongo-atlas-rebuild.md "PREP"; need_grep safe-free/provenance/mongo-atlas-rebuild.md "timer";;
  121) need_grep safe-free/provenance/mongo-atlas-rebuild.md "rebuild"; grep -qi "baseline\|pending" safe-free/provenance/mongo-atlas-rebuild.md || fail "task 121: neither rebuild baseline nor pending status recorded";;
  122) need_file safe-free/provenance/oq1-rebuild.md; need_grep safe-free/provenance/oq1-rebuild.md "rebuild_cmd";;
  123) need_file safe-free/provenance/live-bench.md; need_grep safe-free/provenance/live-bench.md "bench"; grep -qi "NEVER\|rebuild" safe-free/provenance/live-bench.md || fail "task 123: no rebuild class recorded";;
  124) need_file safe-free/provenance/REBUILD_COSTS.md; need_grep safe-free/provenance/REBUILD_COSTS.md "remediator"; need_grep safe-free/provenance/REBUILD_COSTS.md "mongo-atlas"; need_grep safe-free/provenance/REBUILD_COSTS.md "31"; need_grep safe-free/provenance/REBUILD_COSTS.md "OQ-1";;
  125) need_grep safe-free/provenance/REBUILD_COSTS.md "MEASURED";;
  126) need_file safe-free/provenance/verify_rebuild.py; need_grep safe-free/provenance/verify_rebuild.py "inputs_hash"; need_test 126 "PASS";;
  127) need_test 127 "PASS";;
  128) need_file safe-free/provenance/SLSA_NOTE.md; need_grep safe-free/provenance/SLSA_NOTE.md "SLSA"; need_grep safe-free/provenance/SLSA_NOTE.md "provenance";;
  129) need_test 129 "PASS";;
  130) need_test 130 "PASS";;
  131) need_file safe-free/dirty-tree/DIRTY_TREE_RULE.md; need_grep safe-free/dirty-tree/DIRTY_TREE_RULE.md "HALT"; need_grep safe-free/dirty-tree/DIRTY_TREE_RULE.md "git status --porcelain";;
  132) need_grep safe-free/dirty-tree/DIRTY_TREE_RULE.md "worktree"; need_grep safe-free/dirty-tree/DIRTY_TREE_RULE.md "fetch";;
  133) need_file safe-free/dirty-tree/fetch-spare.sh; need_grep safe-free/dirty-tree/fetch-spare.sh "worktree"; need_test 133 "PASS";;
  134) need_grep safe-free/dirty-tree/fetch-spare.sh "verify"; need_test 134 "DENY";;
  135) need_test 135 "PASS";;
  136) need_test 136 "PASS";;
  137) need_file safe-free/dirty-tree/WRITE_WINDOW_CHECKLIST.md; need_grep safe-free/dirty-tree/WRITE_WINDOW_CHECKLIST.md "snapshot"; need_grep safe-free/dirty-tree/WRITE_WINDOW_CHECKLIST.md "mongo-atlas";;
  138) need_grep safe-free/dirty-tree/WRITE_WINDOW_CHECKLIST.md "HALT";;
  139) need_file safe-free/dirty-tree/resume-driver.sh; need_grep safe-free/dirty-tree/resume-driver.sh "PASS"; need_grep safe-free/dirty-tree/resume-driver.sh "FAIL"; need_test 139 "PASS";;
  140) need_grep_cs safe-free/dirty-tree/WRITE_WINDOW_CHECKLIST.md "DO NOT commit spare list into driver repo";;
  141) need_file safe-free/dirty-tree/ALLOWLIST.md; grep -qi "NO ALLOWLIST\|allowlist" safe-free/dirty-tree/ALLOWLIST.md || fail "task 141: allowlist decision not recorded";;
  142) awk '/## Task 142/{f=1} /## Task [0-9]/{if($0!~/## Task 142/)f=0} f' "$TESTS" | grep -q "RESULT: PASS\|RESULT: BLOCKED" || fail "task 142: no PASS/BLOCKED verdict in its test section (full resume is BLOCKED on this VM while auditd is unavailable)";;
  143) need_test 143 "PASS";;
  144) need_file safe-free/dirty-tree/WRITE_WINDOW_LOG.md; need_grep safe-free/dirty-tree/WRITE_WINDOW_LOG.md "window_id"; need_grep safe-free/dirty-tree/WRITE_WINDOW_LOG.md "snapshot";;
  145) need_file "$TESTS"; need_count "$TESTS" "## Task " 20; need_grep "$TESTS" "verify_spare_list"; need_grep "$TESTS" "verify_ledger";;
  146) need_test 146 "PASS";;
  147) need_test 147 "PASS";;
  148) need_test 148 "PASS";;
  149) awk '/## Task 149/{f=1} /## Task [0-9]/{if($0!~/## Task 149/)f=0} f' "$TESTS" | grep -q "RESULT: PASS\|RESULT: BLOCKED" || fail "task 149: no PASS/BLOCKED verdict in its test section";;
  150) need_grep "$INC" "OPEN"; need_grep "$INC" "mongo-atlas"; need_grep "$INC" "GAP"; need_grep "$INC" "only deleter";;
  *)
    # Generic fallback: every filename with an extension named in the task
    # text must exist somewhere in the repo (excluding .git and driver/).
    txt=$(task_text)
    [ -n "$txt" ] || fail "task $N not found in $TASKS"
    files=$(echo "$txt" | grep -oE "[A-Za-z0-9_./-]+\.(md|json|sql|rs|html|geojson|py|toml|sh|rules)" | sort -u)
    [ -n "$files" ] || fail "no checkable filename in task text (manual gate needed)"
    for f in $files; do
      b=$(basename "$f")
      [ -f "$f" ] && continue
      [ -f "$SHARED/$b" ] && continue
      find . -path ./.git -prune -o -path ./driver -prune -o -type f -name "$b" -print 2>/dev/null | grep -q . || fail "missing file: $f"
    done;;
esac
echo "ACCEPT PASS task $N"
exit 0
