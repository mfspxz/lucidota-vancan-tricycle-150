#!/bin/bash
# run-tasks.sh [start] [end] — run Safe-free tasks START..END in order,
# ACCEPT-gated by driver/checks.sh, one commit/task.
# Executor: Hy4 via opencode when Zen serves it (2s pre-flight per task),
# else NVIDIA NIM (gemma-4-31b-it) codegen + deterministic apply.
# No args: resume from the highest task number in git log, run to 150.
# Resumable across VM restarts: state is the git log. Halts on first FAIL.
#
# SAFE-FREE DIFFERENCES from the VanCan driver:
# - Task file SAFE-FREE-TASKS-150.md (checkbox lines: - [ ] **NNN** ...).
# - Commit prefix "safe-free: task NNN".
# - Extra NIM root = shared-target root (SPARE_LIST.json + DELETE_LEDGER
#   live there, outside the repo). Quarantine dir is NOT a NIM root:
#   files reach it only via mv in tests, never via NIM output.
# - Test tasks: the DRIVER runs the real test commands (driver/run-test.sh)
#   and appends real output. Executors NEVER paste test output themselves.
# - After checks pass, the driver re-signs SPARE_LIST.json if its sha is
#   stale (pl wsign; key outside repo). Unsigned spare list = HALT.
# - NO freeing logic anywhere in this driver. Never add any.
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT" || exit 1
export PATH="$HOME/.opencode/bin:$HOME/.cargo/bin:$PATH"
mkdir -p driver/logs
LOG="driver/logs/driver.log"
NIM=~/workspace/custom-connectors/custom.legacy-nvidia-nim/bin/nvidia-nim
SHARED=~/workspace/organelle/factory/shared-target
PL=~/workspace/proof-ledger/pl
TASKS="SAFE-FREE-TASKS-150.md"

say() { echo "$(date -u +%FT%TZ) $*" | tee -a "$LOG"; }

# Opencode key (if wired): wreck/.env. Never print it.
if [ -f ~/workspace/wreck/.env ]; then set -a; . ~/workspace/wreck/.env 2>/dev/null; set +a; fi

zen_up() { bash driver/zen-check.sh >/dev/null 2>&1; }

last_done() {
  git log --oneline --grep="safe-free: task" 2>/dev/null \
    | grep -oE "task [0-9]+" | awk '{print $2}' | sort -n | tail -1
}
START="${1:-}"
END="${2:-150}"
if [ -z "$START" ]; then
  L=$(last_done)
  if [ -n "$L" ]; then START=$((10#$L + 1)); else START=1; fi
fi
START=$((10#$START)); END=$((10#$END))
say "driver start: tasks $START..$END (resume from git log)"

# Fail-closed: refuse to run on a dirty programme tree (uncommitted work
# would get swept into a task commit).
if [ -n "$(git status --porcelain)" ]; then
  say "HALT: programme repo dirty — commit or inspect first:"
  git status --porcelain | head -20 | tee -a "$LOG"
  exit 2
fi

task_text() { grep "^\- \[ \] \*\*$(printf "%03d" "$1")\*\*" "$TASKS" | head -1 | sed 's/^\- \[ \] \*\*[0-9]*\*\* //'; }

task_note() {
  case "$1" in
    019|116|118|122) echo "NEVER INVENT a rebuild command. Read the existing build script / Makefile / README. If no exact command exists, set rebuild_cmd to UNKNOWN_NEEDS_USER and flag it. An invented command fails the task.";;
    120) echo "PREP ONLY. Do NOT run the mongo-atlas rebuild in this task. Write the prep (command, timer plan, provenance template) only.";;
    035|088|130) echo "The DRIVER re-signs SPARE_LIST.json after your change (sha + ed25519 sig). You write the JSON content only; do not fabricate a .sig or .sha256 sidecar.";;
    014|015|025|026|027|028|029|033|052|053|054|055|056|057|058|059|060|061|062|063|070|075|076|078|080|081|086|087|088|089|090|092|094|099|100|102|104|109|112|114|126|127|129|130|133|134|135|136|139|142|143|145|146|147|148|149) echo "TEST TASK: do NOT paste test output yourself — you cannot run commands and invented output fails the task. Write the test scaffolding / doc with a '## Test output (driver-appended)' section header. The driver runs the real commands and appends real output.";;
    072|073) echo "Write the scripts; do NOT run auditd install on this VM in this task (install needs a snapshot + a decision at the phase gate). The driver records the environment result.";;
  esac
}

# Extra context files for the NIM path (beyond filenames in the task text).
nim_context_files() {
  case "$1" in
    018|019|020|021) echo "safe-free/spare/SPARE_LIST.example.json";;
    023|024) echo "safe-free/spare/verify_spare_list.py";;
    030|031) echo "safe-free/spare/SPARE_LIST_README.md";;
    041|042|043|044|045|046|047|048|049|050) echo "safe-free/wrapper/safe-free";;
    064|065) echo "safe-free/wrapper/SAFE_FREE_README.md";;
    078|079) echo "safe-free/ledger/append_ledger.py";;
    080) echo "safe-free/ledger/verify_ledger.py";;
    087|088|089|090) echo "safe-free/wrapper/safe-free";;
    096|097) echo "safe-free/snapshot/snapshot.sh";;
    106|107|108) echo "safe-free/fs-protect/chattr-protect.sh";;
    114|115) echo "safe-free/provenance/record_provenance.py";;
    124|125) echo "safe-free/provenance/REBUILD_COSTS.md";;
    133|134) echo "safe-free/dirty-tree/fetch-spare.sh";;
    139) echo "safe-free/dirty-tree/resume-driver.sh";;
  esac
}

# Resolve a bare filename to an existing repo-relative path (for context).
resolve_file() {
  local b="$1"
  [ -f "$b" ] && { echo "$b"; return; }
  find . -path ./.git -prune -o -path ./driver -prune -o -type f -name "$(basename "$b")" -print 2>/dev/null | head -1 | sed 's|^\./||'
}

hy4_run() {
  # $1 = N padded, $2 = prompt
  timeout 600 opencode run --model opencode/hy4-flash-free --dir "$ROOT" --auto --title "safe-free-task-$1" "$2" > "driver/logs/task-$1.log" 2>&1
}

nim_run() {
  # $1 = N padded, $2 = n int, $3 = task text, $4 = retry note (may be empty),
  # $5 = attempt number
  local N="$1" n="$2" TEXT="$3" RETRY="$4" A="$5"
  local CTX="" f resolved
  # Target files named in the task text + per-task context files.
  local NAMES
  NAMES=$(echo "$TEXT" | grep -oE "[A-Za-z0-9_./-]+\.(md|json|sql|rs|html|geojson|py|toml|sh|rules)" | sort -u)
  for f in $NAMES $(nim_context_files "$n"); do
    resolved=$(resolve_file "$f")
    if [ -n "$resolved" ] && [ -f "$resolved" ]; then
      CTX="$CTX
--- CURRENT CONTENT: $resolved ---
$(head -c 4000 "$resolved")"
    fi
  done
  local PROMPT="$(cat driver/PROMPT-HEADER-NIM.md)
$TEXT
$(task_note "$n")
$RETRY
$CTX"
  "$NIM" chat --model google/gemma-4-31b-it --max-tokens 4000 --timeout 300 \
    --purpose "safe-free-150 task $N" --task-class CODEGEN --estimated-value 0.8 \
    --artifact "$ROOT/driver/logs/nim-$N-a$A.txt" \
    "$PROMPT" > "$ROOT/driver/logs/nim-$N-a$A.txt" 2> "$ROOT/driver/logs/nim-$N-a$A.err" || return 1
  python3 driver/nim-apply.py "driver/logs/nim-$N-a$A.txt" "$ROOT" "$SHARED" >> "driver/logs/nim-$N-a$A.err" 2>&1 || return 1
  return 0
}

commit_if_dirty() {
  # $1 = repo dir, $2 = message
  if [ -n "$(git -C "$1" status --porcelain)" ]; then
    git -C "$1" add -A && git -C "$1" commit -q -m "$2" || { say "COMMIT FAILED in $1"; return 1; }
    say "committed in $1: $2"
  fi
  return 0
}

# Re-sign SPARE_LIST.json if its sha sidecar is stale or missing.
# Fail-closed: an unsigned spare list must not be left behind.
sign_spare_list() {
  local S="$SHARED/SPARE_LIST.json"
  [ -f "$S" ] || return 0
  if [ -f "$S.sha256" ] && (cd "$SHARED" && sha256sum -c SPARE_LIST.json.sha256 >/dev/null 2>&1) \
     && "$PL" wsign op=verify file="$S" >/dev/null 2>&1; then
    return 0
  fi
  say "SPARE_LIST.json sha/sig stale — regenerating + re-signing"
  (cd "$SHARED" && sha256sum SPARE_LIST.json > SPARE_LIST.json.sha256) || { say "HALT: sha256 regen failed"; return 1; }
  "$PL" wsign op=sign file="$S" desc="safe-free SPARE_LIST.json v2" || { say "HALT: spare-list signing failed — do not proceed unsigned"; return 1; }
  (cd "$SHARED" && sha256sum -c SPARE_LIST.json.sha256 >/dev/null 2>&1) || { say "HALT: sha verify failed after regen"; return 1; }
  "$PL" wsign op=verify file="$S" >/dev/null 2>&1 || { say "HALT: sig verify failed after signing"; return 1; }
  say "SPARE_LIST.json re-signed + verified"
  return 0
}

# Commit spare-list files in the factory repo ONLY if no other files there
# are dirty (never sweep another lane's work into a task commit). If the
# factory repo is dirty with other work, leave the signed files on disk —
# the spec's integrity is sha+sig+ledger, not git.
commit_spare_list() {
  local MSG="$1"
  local TOP
  TOP=$(git -C "$SHARED" rev-parse --show-toplevel 2>/dev/null) || return 0
  local DIRTY
  DIRTY=$(git -C "$TOP" status --porcelain -- shared-target/SPARE_LIST.json shared-target/SPARE_LIST.json.sha256 shared-target/SPARE_LIST.json.sig shared-target/DELETE_LEDGER.jsonl 2>/dev/null)
  [ -n "$DIRTY" ] || return 0
  local OTHER
  OTHER=$(git -C "$TOP" status --porcelain 2>/dev/null | grep -v "shared-target/SPARE_LIST.json\|shared-target/DELETE_LEDGER.jsonl" || true)
  if [ -n "$OTHER" ]; then
    say "factory repo dirty with other work — spare-list files left signed on disk, not committed"
    return 0
  fi
  git -C "$TOP" add shared-target/SPARE_LIST.json shared-target/SPARE_LIST.json.sha256 shared-target/SPARE_LIST.json.sig shared-target/DELETE_LEDGER.jsonl 2>/dev/null
  git -C "$TOP" commit -q -m "$MSG" || { say "COMMIT FAILED in factory repo"; return 1; }
  say "committed spare-list files in factory repo: $MSG"
  return 0
}

for n in $(seq "$START" "$END"); do
  N=$(printf "%03d" "$n")
  TEXT=$(task_text "$n")
  [ -n "$TEXT" ] || { say "HALT: task $N not found in $TASKS"; exit 1; }
  SHORT=$(echo "$TEXT" | tr -cs 'A-Za-z0-9 -' ' ' | cut -c1-60 | sed 's/  */ /g; s/^ //; s/ $//')
  MSG="safe-free: task $N - $SHORT"
  say "=== task $N: $SHORT ==="

  MODE=nim
  if zen_up; then MODE=hy4; say "Zen UP — Hy4 for task $N"; else say "Zen DOWN — NIM fallback for task $N"; fi
  ATTEMPTS=1; [ "$MODE" = nim ] && ATTEMPTS=2
  RETRY=""
  PASSED=0
  for attempt in $(seq 1 "$ATTEMPTS"); do
    if [ "$MODE" = hy4 ]; then
      PROMPT="$(cat driver/PROMPT-HEADER.md)
$TEXT
$(task_note "$n")"
      if ! hy4_run "$N" "$PROMPT"; then
        say "HALT: opencode run failed/timed out on task $N (see driver/logs/task-$N.log)"
        exit 1
      fi
      grep -q "ACCEPT: PASS" "driver/logs/task-$N.log" || { say "HALT: task $N executor did not report ACCEPT: PASS"; exit 1; }
    else
      if ! nim_run "$N" "$n" "$TEXT" "$RETRY" "$attempt"; then
        if [ "$attempt" -lt "$ATTEMPTS" ]; then
          # Transient write failures (overlay upper full) kill the CLI's
          # output even when the API call succeeded: back off, probe
          # writability, and only then spend another NIM call.
          say "NIM call/apply failed task $N (attempt $attempt) — backing off 60s, probing writability"
          sleep 60
          if ! (echo test > driver/logs/.writetest 2>/dev/null && rm -f driver/logs/.writetest); then
            say "HALT: writes to driver/logs failing (overlay upper full?) — free space, then re-run to resume"
            exit 1
          fi
          RETRY="PREVIOUS ATTEMPT FAILED: your output had no parsable file block. Emit one fenced block per file in EXACTLY this form: \`\`\`<lang> filename=<path> then complete file contents, then \`\`\`. Do not use \`\`\`<lang>=<path>."
          continue
        fi
        say "HALT: NIM call/apply failed on task $N (see driver/logs/nim-$N-a$attempt.err)"
        exit 1
      fi
      if ! grep -q "ACCEPT: PASS" "driver/logs/nim-$N-a$attempt.txt"; then
        if [ "$attempt" -lt "$ATTEMPTS" ]; then
          say "NIM output lacks ACCEPT: PASS task $N (attempt $attempt) — one retry"
          RETRY="PREVIOUS ATTEMPT FAILED: you did not end with exactly ACCEPT: PASS. Do the task and end your output with exactly ACCEPT: PASS on its own line."
          continue
        fi
        say "HALT: task $N NIM output lacks ACCEPT: PASS"
        exit 1
      fi
    fi
    # Driver-executed real tests (test tasks only; no-op otherwise).
    if ! bash driver/run-test.sh "$N" > "driver/logs/runtest-$N-a$attempt.log" 2>&1; then
      say "HALT: driver test run failed on task $N (see driver/logs/runtest-$N-a$attempt.log)"
      cat "driver/logs/runtest-$N-a$attempt.log" | tee -a "$LOG"
      exit 1
    fi
    if bash driver/checks.sh "$N" > "driver/logs/check-$N-a$attempt.log" 2>&1; then
      say "checks PASS task $N (mode=$MODE attempt=$attempt)"
      PASSED=1
      break
    fi
    if [ "$attempt" -lt "$ATTEMPTS" ]; then
      say "checks failed task $N (attempt $attempt) — one NIM retry with failure note"
      RETRY="PREVIOUS ATTEMPT FAILED. The deterministic checker said:
$(cat "driver/logs/check-$N-a$attempt.log")
Fix ONLY the failure. Output complete file contents again."
      continue
    fi
    say "HALT: checks failed on task $N:"
    cat "driver/logs/check-$N-a$attempt.log" | tee -a "$LOG"
    say "working tree left dirty for inspection; fix and re-run to resume."
    exit 1
  done
  [ "$PASSED" = "1" ] || exit 1

  # REGRESSION GUARD (ported from VanCan driver v2.3, A1 gate Nov 20):
  # NIM full-file edits overwrite earlier tasks' content in the same file
  # while per-task checks pass at the time. After each task passes, re-run
  # EVERY completed task's check (all greps, cheap). Halt on any regression.
  for r in $(seq 1 "$n"); do
    R=$(printf "%03d" "$r")
    if ! bash driver/checks.sh "$R" > driver/logs/regress-tmp.log 2>&1; then
      say "HALT: REGRESSION — task $R check now fails after task $N:"
      cat driver/logs/regress-tmp.log | tee -a "$LOG"
      exit 1
    fi
  done

  sign_spare_list || exit 1
  commit_if_dirty "$ROOT" "$MSG" || exit 1
  commit_spare_list "$MSG" || exit 1

  sleep 15
done
say "driver done: tasks $START..$END complete"
