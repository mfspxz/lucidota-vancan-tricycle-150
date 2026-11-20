#!/bin/bash
# run-tasks.sh [start] [end] — run VanCan/Tricycle tasks START..END in order
# through Hy4 (opencode), ACCEPT-gated by driver/checks.sh, one commit/task.
# No args: resume from the highest task number in git log, run to 150.
# Resumable across VM restarts: state is the git log. Halts on first FAIL.
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT" || exit 1
export PATH="$HOME/.opencode/bin:$HOME/.cargo/bin:$PATH"
mkdir -p driver/logs
LOG="driver/logs/driver.log"

say() { echo "$(date -u +%FT%TZ) $*" | tee -a "$LOG"; }

# Opencode auth: ~/.local/share/opencode/auth.json (main chat wires it) or
# OPENCODE_API_KEY from wreck/.env. Never print the key.
if [ -f ~/workspace/wreck/.env ]; then set -a; . ~/workspace/wreck/.env 2>/dev/null; set +a; fi
if ! opencode auth list 2>/dev/null | grep -q "opencode\|openai\|anthropic" && [ -z "${OPENCODE_API_KEY:-}" ]; then
  # auth list prints "0 credentials" when empty; grep for any provider line.
  if opencode auth list 2>/dev/null | grep -q "0 credentials"; then
    say "HALT: no opencode credentials and no OPENCODE_API_KEY — waiting on main-chat wiring."
    exit 2
  fi
fi

last_done() {
  git log --oneline --grep="vancan-tricycle: task" 2>/dev/null \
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

# Tricycle app dir (from task 076 inventory), for dual-repo commits.
tri_dir() {
  if [ -f TRICYCLE_GIS_INVENTORY.md ]; then
    grep -oE "/[^ \"']*tricycle[^ \"']*|/[^ \"']*gis[^ \"']*" TRICYCLE_GIS_INVENTORY.md 2>/dev/null | head -1
  fi
}

task_text() { grep "^$(printf "%03d" "$1") " TASKS-150-2026-11-20.md | head -1; }

task_note() {
  case "$1" in
    107) echo "LITERAL GREP WARNING: the checker runs grep -ri 'can|depot|payout|vancan' over tricycle_router/ and requires ZERO hits. The substring 'can' hides in 'cannot', 'scanner', 'candidate', 'application' — avoid ALL such words in code AND comments. Write 'unable to' not 'cannot', 'search' not 'scan'.";;
    130) echo "LITERAL GREP WARNING: the checker greps gis/ for cans|empties|depots|canners and requires ZERO hits. Avoid those words entirely in the GIS files.";;
    141) echo "The checker greps tricycle_router/ for TODO and requires ZERO hits. Fix or remove every TODO.";;
    142) echo "IMPORTANT: the pt-oracle crate's own tests are UNRUNNABLE (Nov 20 audit: crate unbuildable, 0 run evidence). Verify OUR new gate pure functions' tests pass and paste THAT output into TRICYCLE_TESTS.md. Never claim the crate's tests pass.";;
    073|074|138|139) echo "If the stop rule is already met, log that explicitly with evidence. Do not fabricate a run.";;
    034|110) echo "Verify the 3 commands work by running them in this repo as-is; the full clean-clone test happens at the phase gate.";;
  esac
}

commit_if_dirty() {
  # $1 = repo dir, $2 = message
  if [ -n "$(git -C "$1" status --porcelain)" ]; then
    git -C "$1" add -A && git -C "$1" commit -q -m "$2" || { say "COMMIT FAILED in $1"; return 1; }
    say "committed in $1: $2"
  fi
  return 0
}

for n in $(seq "$START" "$END"); do
  N=$(printf "%03d" "$n")
  TEXT=$(task_text "$n")
  [ -n "$TEXT" ] || { say "HALT: task $N not found in TASKS file"; exit 1; }
  SHORT=$(echo "$TEXT" | cut -c5- | tr -cs 'A-Za-z0-9 -' ' ' | cut -c1-60 | sed 's/  */ /g; s/^ //; s/ $//')
  MSG="vancan-tricycle: task $N - $SHORT"
  say "=== task $N: $SHORT ==="

  # Tricycle tasks: fail closed if the app repo is dirty before we start.
  TRI=""
  if [ "$n" -ge 76 ]; then
    TRI=$(tri_dir)
    if [ -n "$TRI" ] && [ -d "$TRI/.git" ] && [ -n "$(git -C "$TRI" status --porcelain)" ]; then
      say "HALT: tricycle app repo $TRI is dirty before task $N — inspect first."
      git -C "$TRI" status --porcelain | head -20 | tee -a "$LOG"
      exit 2
    fi
  fi

  PROMPT="$(cat driver/PROMPT-HEADER.md)
$TEXT
$(task_note "$n")"

  if ! timeout 600 opencode run --model opencode/hy4-flash-free --dir "$ROOT" --auto --title "task-$N" "$PROMPT" > "driver/logs/task-$N.log" 2>&1; then
    say "HALT: opencode run failed/timed out on task $N (see driver/logs/task-$N.log)"
    exit 1
  fi
  grep -q "ACCEPT: PASS" "driver/logs/task-$N.log" || { say "HALT: task $N executor did not report ACCEPT: PASS"; exit 1; }

  if ! bash driver/checks.sh "$N" > "driver/logs/check-$N.log" 2>&1; then
    say "HALT: checks failed on task $N:"
    cat "driver/logs/check-$N.log" | tee -a "$LOG"
    say "working tree left dirty for inspection; fix and re-run to resume."
    exit 1
  fi
  say "checks PASS task $N"

  commit_if_dirty "$ROOT" "$MSG" || exit 1
  if [ -n "$TRI" ] && [ -d "$TRI" ]; then
    if [ ! -d "$TRI/.git" ]; then
      say "tricycle app dir $TRI is not a git repo — initializing (local identity only)"
      git -C "$TRI" init -q -b main
      git -C "$TRI" config user.name "Lucidota"
      git -C "$TRI" config user.email "lucidota@lucidota.local"
      git -C "$TRI" config commit.gpgsign false
    fi
    commit_if_dirty "$TRI" "$MSG" || exit 1
  fi

  sleep 15
done
say "driver done: tasks $START..$END complete"
