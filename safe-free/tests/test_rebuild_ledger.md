# Test: Wire Rebuild to Ledger

## Objective
Verify that running `record_provenance.py` correctly creates a provenance JSON file and appends a `REBUILD` entry to the `DELETE_LEDGER.jsonl` containing the rebuild command and hashes.

## Setup
1. Ensure `DELETE_LEDGER.jsonl` exists in `/home/hatch/workspace/organelle/factory/shared-target/`.
2. Create a dummy output file to act as the artifact.

## Test Steps
1. Run the provenance recorder:
   ```bash
   python3 safe-free/provenance/record_provenance.py \
     "/home/hatch/workspace/organelle/factory/shared-target/dummy_artifact.json" \
     "commit-12345" \
     "gcc-11" \
     "in-hash-abc" \
     "out-hash-xyz" \
     "make all"
   ```
2. Verify the provenance JSON file exists and contains the correct data.
3. Verify the ledger entry:
   ```bash
   grep "REBUILD" /home/hatch/workspace/organelle/factory/shared-target/DELETE_LEDGER.jsonl | tail -n 1
   ```
4. Verify ledger integrity:
   ```bash
   python3 safe-free/ledger/verify_ledger.py /home/hatch/workspace/organelle/factory/shared-target/DELETE_LEDGER.jsonl
   ```

## Expected Result
- `dummy_artifact.json` is created.
- A new line in `DELETE_LEDGER.jsonl` starts with `REBUILD` and includes `make all`, `out-hash-xyz`, and `in-hash-abc` in the reason field.
- `verify_ledger.py` returns `OK`.

## Test output (driver-appended)
