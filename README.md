# VanCan + Tricycle GIS — 150 Tiny Tasks

Work order: `TASKS-150-2026-11-20.md` (sha256 `f63b181903c87990…`, wsign OK).
Dispatch: `DISPATCH-TO-PT-ORACLE-CHAT.md`.

- **App A — VanCan** (tasks 001–075): empties/canners, **simulation only today**, canner 69%.
  Lives in `vancan/`.
- **App B — Tricycle GIS** (tasks 076–150): routing, **NO cans ever**.
  Lives in the existing tricycle GIS app (found by task 076), NOT in `vancan/`.

Rules: separate apps, never merged. One task = one commit, ACCEPT-gated.
No LLM decides money or routing — pure functions + deterministic gates only.

Driver: `driver/run-tasks.sh [start] [end]` — runs tasks in order through
Hy4 (opencode), verifies ACCEPT deterministically, commits on pass.
State is the git log: resume = highest task number in `git log`.
See `driver/README.md`.

Audit constraint (2026-11-20 pt-oracle deep audit): the pt-oracle crate is
NOT a working truth gate (gate.rs orphaned, default gate proves any
non-empty claim, unbuildable, 0 run evidence). The task list's "oracle
ALLOW/DENY" gates are built as NEW deterministic pure functions in each
app. Never import or call the pt-oracle crate. Never cite it as working.
