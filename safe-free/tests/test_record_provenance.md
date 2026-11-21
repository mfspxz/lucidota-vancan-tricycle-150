# Test: record_provenance.py

This test verifies that `record_provenance.py` correctly creates a provenance JSON file and appends a `REBUILD` entry to the ledger.

## Setup
1. Create dummy build output: `echo "dummy build" > /tmp/dummy_output.bin`
2. Compute dummy hashes:
   - `inputs_hash`: `echo "source_tree_v1" | sha256sum`
   - `output_hash`: `sha256sum /tmp/dummy_output.bin`

## Execution
Run the script with dummy data:
```bash
python3 safe-free/provenance/record_provenance.py \
  /tmp/dummy.provenance.json \
  "commit-12345" \
  "gcc-11.2" \
  "abc123hash" \
  "def456hash" \
  "make all"
```

## Verification
1. Check that `/tmp/dummy.provenance.json` exists and contains the correct fields.
2. Check `/home/hatch/workspace/organelle/factory/shared-target/DELETE_LEDGER.jsonl` for a new entry with `ACTION: REBUILD` and the provided reason.

## Test output (driver-appended)
