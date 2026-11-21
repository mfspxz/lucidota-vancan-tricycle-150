# Windowing and Snapshot Rules

## Rule: Snapshot Before Free
A "freeing window" (the period during which paths are moved to quarantine or hard-deleted) cannot be opened without a verified snapshot of the target root.

### Requirements
1. **Pre-requisite**: The `safe-free` wrapper must call `snapshot.sh` before any `--quarantine` or `--hard-delete` operation.
2. **Verification**: The wrapper must verify that a snapshot of the same root exists and was created within the last 24 hours.
3. **Logging**: Every snapshot must be associated with a `window_id`. This `window_id` must be logged via the `SNAPSHOT` action in the `DELETE_LEDGER.jsonl`.
4. **Failure State**: If no valid snapshot is found, the operation must be DENY'd with the message: `"Run snapshot.sh first"`. No snapshot = no window.

### Logic Flow
`Request Free` $\rightarrow$ `Call snapshot.sh --window-id <id>` $\rightarrow$ `Verify Snapshot Existence` $\rightarrow$ `Append SNAPSHOT to Ledger` $\rightarrow$ `Allow Freeing Operation`.
