# Safe-Free Delete Ledger

The `DELETE_LEDGER.jsonl` is the immutable record of all lifecycle events for files targeted for deletion. It provides a cryptographically chained audit trail to prove that no file was hard-deleted without passing through the safe-free pipeline.

## Ledger Structure
The ledger is a JSON-Lines (`.jsonl`) file where each line is a standalone JSON object. 
Each entry contains:
- `seq`: Monotonically increasing sequence number.
- `prev_hash`: The `entry_hash` of the preceding record (64 zeros for `seq: 1`).
- `entry_hash`: SHA-256 hash of the current entry (excluding the hash field itself).
- `ACTION`: The event type (e.g., `QUARANTINE`, `HARD_DELETE`, `SPARE_VERIFY_FAIL`).
- `path`: The absolute path of the affected object.
- `quarantine_id`: The unique ID used to track the object in `~/workspace/quarantine/`.
- `reason`: Context for the action.

## How to Read and Monitor the Ledger

### 1. Real-time Monitoring
To watch the ledger as actions occur:
```bash
tail -f /home/hatch/workspace/organelle/factory/shared-target/DELETE_LEDGER.jsonl
```

### 2. Integrity Verification
To verify that the ledger has not been tampered with (no deleted lines, no modified entries, no sequence gaps), use the verification script:
```bash
python3 safe-free/ledger/verify_ledger.py /home/hatch/workspace/organelle/factory/shared-target/DELETE_LEDGER.jsonl
```
- **Output `OK`**: The chain is intact.
- **Output `FAIL at <seq>`**: The ledger is corrupted or tampered with at the specified sequence.

### 3. Cross-Checking with auditd
The ledger records *intent* and *safe-free logic*. The Linux Audit Daemon (`auditd`) records the *actual system call*. To prove a deletion was authorized:
1. Find the `HARD_DELETE` entry in the ledger for the path.
2. Note the timestamp and the `quarantine_id`.
3. Use `ausearch` to find the corresponding `unlink` or `rmdir` syscall:
   ```bash
   ausearch -f /home/hatch/workspace/quarantine/<quarantine_id>
   ```
4. Match the audit event timestamp with the ledger entry timestamp.

## Proving a Safe-Free Deletion
To prove a file was deleted according to protocol, you must present three pieces of evidence:
1. **Ledger Entry**: A `QUARANTINE` entry followed eventually by a `HARD_DELETE` entry for the same `quarantine_id`.
2. **Chain Integrity**: A successful run of `verify_ledger.py` proving the `HARD_DELETE` entry is part of a valid hash chain.
3. **Kernel Evidence**: An `ausearch` log showing the file was deleted from the quarantine directory, not from the `shared-target` root.
