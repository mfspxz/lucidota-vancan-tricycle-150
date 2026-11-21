# Test: Remediator Provenance Recording

## Scenario
Verify that `record_provenance.py` correctly handles existing build outputs vs lost outputs (GAP_DECLARED).

## Test Steps
1. Create a dummy build output file.
2. Run `record_provenance.py` with the path to the file; verify `output_hash` is a SHA-256 string.
3. Delete the dummy build output file.
4. Run `record_provenance.py` with the path to the missing file; verify `output_hash` is `LOST`.
5. Verify `DELETE_LEDGER.jsonl` contains the `REBUILD` entry.

## Test output (driver-appended)
