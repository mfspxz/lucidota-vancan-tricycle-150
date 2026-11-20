# Ledger Retention and Storage Policy

## 1. Storage Location
The `DELETE_LEDGER.jsonl` must reside on a separate physical or logical volume from the protected build artifacts (`shared-target`). This prevents a single volume failure or catastrophic filesystem corruption from erasing both the build assets and the audit trail of their deletion/quarantine.

**Primary Path:** `/home/hatch/workspace/organelle/factory/shared-target/DELETE_LEDGER.jsonl`
*(Note: While logically under the shared-target root for driver access, the underlying mount point must be a distinct separate volume/partition from the build directories to satisfy the isolation requirement.)*

## 2. Backup Policy
To ensure the ledger's integrity and availability, the following backup regime is enforced:
- **Frequency:** Daily.
- **Mechanism:** Handled by `bash safe-free/ledger/backup-ledger.sh`.
- **Backup Destination:** `~/workspace/ledger-backup/`
- **Verification:** Every backup operation must perform a hash verification to ensure the copied ledger is not corrupted.

## 3. Retention Rules
- **Immutability:** The ledger is append-only. No entry may be edited or deleted.
- **Persistence:** Ledger entries must persist for the lifetime of the project.
- **Auditability:** The hash-chain (seq, prev_hash, entry_hash) ensures that any gap or modification is detectable via `python3 safe-free/ledger/verify_ledger.py`.
- **Filesystem Protection:** Where supported by the filesystem (e.g., ext4, xfs), the ledger file must be marked with the append-only attribute using `chattr +a`. This prevents truncation or modification of existing entries even by the root user, without explicitly removing the attribute first.

## 4. Isolation Requirements
- **No Co-location:** The ledger must never be stored in the same directory as the build outputs it tracks.
- **No Shared Fate:** The backup destination must be on a different storage medium or remote mount from the primary ledger to prevent simultaneous loss.

## 5. Verification of Append-Only Attribute
To verify the `chattr +a` protection:
1. Apply attribute: `sudo chattr +a /home/hatch/workspace/organelle/factory/shared-target/DELETE_LEDGER.jsonl`
2. Test append (Should succeed): `echo '{"test": "append"}' >> /home/hatch/workspace/organelle/factory/shared-target/DELETE_LEDGER.jsonl`
3. Test truncate (Should fail): `> /home/hatch/workspace/organelle/factory/shared-target/DELETE_LEDGER.jsonl`

## Test output (driver-appended)
