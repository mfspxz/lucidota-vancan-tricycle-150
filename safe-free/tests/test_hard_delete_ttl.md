# Test: Hard Delete TTL Verification (task 047)

## Objective
Verify that `--hard-delete --from-quarantine <id>` enforces TTL
(7 days default, 30 days HIGH, NEVER) and DENYs when TTL is not met.
Task 047 performs NO delete — a TTL-met id stops at a placeholder
(the guarded rm is task 049, the HARD_DELETE ledger entry task 050).

## How the TTL is decided (real implementation)
- Age comes from the quarantine timestamp embedded in the id
  (`<YYYYMMDD_HHMMSS>_<name>_<short-sha>`, local time).
- Cost class comes from the spare list via the ledger entry's
  original path: the wrapper looks up the QUARANTINE entry for the
  id in DELETE_LEDGER.jsonl, takes its `path`, and reads that path's
  `rebuild_cost_class` from SPARE_LIST.json. NEVER -> DENY always;
  HIGH -> 30 days; anything else (including unlisted) -> 7 days.
- No ledger entry for the id -> DENY (fail-closed). The spare list
  is verified first — an unverified list would make every class read
  UNKNOWN and fail the TTL open to 7 days.

## Fixtures
Old quarantine dirs are created directly under ~/workspace/quarantine/
with backdated id timestamps, plus matching QUARANTINE ledger entries
in the canonical Spec D format (chained after the real entry). There
are no "meta files" and no "priority" field — the class lives in the
spare list, the age in the id, the path in the ledger.

## Test cases
1. **Fresh (real quarantine, age 0d)** -> EXPECT DENY (TTL not met).
2. **Old UNKNOWN (Nov 10, 10d, unlisted path)** -> EXPECT TTL met.
3. **HIGH 10d (mongo-atlas path, Nov 10)** -> EXPECT DENY (needs 30d).
4. **HIGH 41d (mongo-atlas path, Oct 10)** -> EXPECT TTL met.
5. **NEVER 41d (remediator-build path, Oct 10)** -> EXPECT DENY always.
6. **No ledger entry (dir exists, Oct 10)** -> EXPECT DENY.
7. **Nonexistent id** -> EXPECT DENY.
8. **Malformed id (`../foo`)** -> EXPECT DENY (invalid format).

## Test output (driver-appended)
