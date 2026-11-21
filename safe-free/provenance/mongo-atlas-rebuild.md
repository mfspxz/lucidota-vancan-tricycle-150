# Mongo-Atlas Rebuild (Task 118)

## rebuild_cmd
`rebuild_cmd: UNKNOWN_NEEDS_USER`

No exact rebuild command exists in any build script, Makefile,
or README for the Atlas ping binary. This is the searched
verdict, not a default — see the search evidence below.

## The source (verified present)
`~/workspace/mongo-atlas/` — Rust crate, package `mongo-atlas`
v0.1.0, edition 2021, deps `mongodb = "3"` + `tokio full`,
single `src/main.rs`: the Atlas connectivity probe (reads
`MONGODB_URI`, pings the admin database, reports the client IP
Atlas sees). Binary name `mongo-atlas` (package name + the
usage line in main.rs: `./mongo-atlas`). NOT a git repo.
Task 119 verifies the source intact in full.

## Search evidence (what was checked, what it showed)
- **Source dir root:** `Cargo.toml`, `Cargo.lock`,
  `FREE-TIER-LIMITS.md`, `job2/`, `sections/`, `src/`. NO
  README, NO Makefile, NO build script (`.sh`), NO build log.
- **`job2/BUILD-REPORT.md`:** about `job2/receipts-mirror`
  (a DIFFERENT crate — the receipts-index mirror), NOT the
  ping binary. It states explicitly: "`cargo` was never run
  in `~/workspace/mongo-atlas/` itself." Its commands
  (`cargo check --offline -j1`, `cargo test --offline -j1`)
  are receipts-mirror's, not the ping binary's.
- **`job2/TOOLING-NOTES.md`:** its cargo commands are the
  bson driver probe (`cargo check --offline -j1 -p bson`)
  and receipts-mirror. It notes a full `cargo build` was
  "NOT yet measured" in that context.
- **`sections/`:** capacity/restriction/auth docs (01-02,
  03-05, 06-practical) — no build commands.
- **Main ledger grep:** no ping-binary build record found.
  The one "31 min" hit is a DUCKDB build (85 crates in
  31 min) — unrelated.
- **The spare list itself** already flags this: "FLAG: exact
  rebuild command unknown - needs the build script or Zack."

## What is unknown (so it can be resolved, not guessed)
- Release (`--release`) or debug build? The deleted output
  dir gives no answer.
- Flags: `--offline`? `-j1`? (The job2 lane used `--offline
  -j1` for OOM safety — a precedent, not the ping command.)
- Target mechanism: was `shared-target/mongo-atlas` a
  `CARGO_TARGET_DIR`, or a copy of an in-place build? The
  output dir's absence leaves no trace.
- A generic `cargo build --release` is the OBVIOUS default
  but it is NOT the exact command — stating it as the
  rebuild_cmd would be inventing, which task 118 forbids.

## The 31-minute figure: asserted, not measured
The work order (task 120) and the spare list both say the
rebuild takes 31 minutes, but no measurement record was
found anywhere searched. Treat 31 min as UNPROVEN until
task 120 runs the rebuild with a real timer (start timer,
end timer, record actual minutes).

## Executor note
The 118 executor reached the same UNKNOWN verdict but its
doc was two lines with no literal `rebuild_cmd` key (the
check failed) and no search evidence. This document is the
orchestrator's searched version.
